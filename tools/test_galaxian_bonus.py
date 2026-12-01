"""Exact-package checks of Galaxian bonuses,7650 awards and rolling/random HUD history."""
from pathlib import Path
import argparse,array,hashlib,json,subprocess
import project

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--installed',action='store_true');args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text());info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    assert v['status']=='passed' and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    def check():
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
        for entry in overrides:assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest()==entry['sha256']
    check();runtime=out/('galaxian-installed' if args.installed else 'galaxian');runtime.mkdir(exist_ok=True)
    evidence=runtime/'galaxian-result.json';evidence.unlink(missing_ok=True)
    command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','120','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/galaxian-bonus.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=90);(runtime/'mame.log').write_text(run.stdout+run.stderr)
    assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
    check();r=json.loads(evidence.read_text());types=[(0,20,6),(1,15,7),(2,21,8),(3,7,9),(4,20,10),(5,21,11),(6,22,12),(56,9,13)]
    awards=[100,200,500,700,1000,2000,5000,7650];seen={}
    def bcd(h):return int(''.join(f'{b:02x}' for b in bytes.fromhex(h)[::-1]))
    history=[(0x90,20),(0x94,15),(0x98,21),(0x9c,7),(0xa0,20),(0xa4,23),(0xa8,22),(0x78,9)]+[(0x7c,9)]*7
    for c in r['cases']:
        assert c['bank_reads']==0,c
        if c['kind'] in ('spawn','random'):
            index=c['level'] if c['level']<8 else c['r']%8
            assert c['selected']==index and (c['sprite'],c['color'],c['score'])==types[index],c
            assert c['flags']==('0000' if c['kind']=='random' else '0100' if c['dots']==64 else '0001'),c
            if c['kind']=='random':seen.setdefault(c['level'],[]).append(c['r']&31)
        elif c['kind']=='collect':
            fruit=c['fruit'];assert c['popup']==(62 if fruit==7 else fruit+8) and c['color']==1 and c['active']==0,c
            assert c['queue']==bytes((25,fruit+6)).hex(),c
            assert bcd(c['p1'] if c['player']==0 else c['p2'])==awards[fruit],c
            assert bcd(c['p2'] if c['player']==0 else c['p1'])==0,c
        elif c['kind']=='history':
            count=min(c['level']+1,15);pairs=history[max(0,count-7):count];pairs+= [(0x40,0)]*(7-len(pairs))
            tiles=''.join(bytes(range(code,code+4)).hex() if code!=0x40 else '40404040' for code,color in pairs)
            colors=''.join((bytes([color])*4).hex() for code,color in pairs)
            assert c['tiles']==tiles and c['colors']==colors,c
            assert c['lives']=='5a'*20,c
    for level,values in seen.items():assert sorted(values)==list(range(32)),(level,values)
    reference=json.loads((project.ROOT/'src/mspac-is-back/asm/graphics/galaxian-pixels.json').read_text())
    # Guard the requested fruit footprint and stock5000 digit staggering independently
    # of physical byte encoding; the MAME raster comparisons below verify the chips.
    occupied=[(x,y) for y,row in enumerate(reference['moving']) for x,p in enumerate(row) if p!='.']
    assert (max(x for x,y in occupied)-min(x for x,y in occupied)+1,max(y for x,y in occupied)-min(y for x,y in occupied)+1)==(12,12)
    digits={'7':['YYY','..Y','.Y.','.Y.','.Y.'],'6':['YYY','Y..','YYY','Y.Y','YYY'],'5':['YYY','Y..','YYY','..Y','YYY'],'0':['YYY','Y.Y','Y.Y','Y.Y','YYY']}
    diagonal=[['.']*16 for _ in range(16)]
    for i,digit in enumerate('7650'):
        for y,row in enumerate(digits[digit]):
            for x,p in enumerate(row):diagonal[1+3*i+y][1+4*i+x]=p
    assert reference['points']==[''.join(row) for row in diagonal]
    art=[]
    for sample in r['samples']:
        if sample['name'].startswith('history-'):continue
        pixels=array.array('I');pixels.frombytes((runtime/(sample['name']+'.rgb')).read_bytes())
        actual={(sample['height']-1-y,x):pixels[y*sample['width']+x] for y in range(sample['height']) for x in range(sample['width']) if pixels[y*sample['width']+x]}
        grid=reference['points' if sample['name']=='sprite-7650' else 'random_history' if sample['name']=='icon-random' else 'moving']
        colors={'.':0,'R':0xff0000,'B':0x2121ff,'Y':0xdedeff if sample['name']=='sprite-7650' else 0xffff00}
        expected={(x,y):colors[p] for y,row in enumerate(grid) for x,p in enumerate(row) if p!='.'}
        def normalize(p):
            ox=min(x for x,y in p);oy=min(y for x,y in p);return {(x-ox,y-oy):v for (x,y),v in p.items()}
        assert normalize(actual)==normalize(expected),(sample['name'],len(actual),len(expected))
        art.append(sample['name'])
    live=runtime/'gameplay';live.mkdir(exist_ok=True)
    live_evidence=live/'galaxian-gameplay-result.json';live_evidence.unlink(missing_ok=True)
    live_command=command.copy();live_command[live_command.index(str(project.ROOT/'tests/galaxian-bonus.lua'))]=str(project.ROOT/'tests/galaxian-gameplay.lua')
    live_run=subprocess.run(live_command,cwd=live,capture_output=True,text=True,timeout=90)
    (live/'mame.log').write_text(live_run.stdout+live_run.stderr)
    assert live_run.returncode==0 and live_evidence.exists(),live_run.stdout+live_run.stderr
    live_result=json.loads(live_evidence.read_text());assert live_result['passed'] and len(live_result['cases'])==6
    check()
    report={'passed':True,'installed':args.installed,'source_sha256':v['source_sha256'],'archive_sha256':v['archive_sha256'],'archive':str(archive),'clone_overrides':overrides,'cases':len(r['cases']),'random_levels':sorted(seen),'all_32_refresh_values':True,'art_checked':art,'main_loop_cases':live_result['cases'],'limits':'Seeded source-code calls and physical-graphics pixels; not complete gameplay or physical-board timing validation.'}
    (out/('galaxian-installed-report.json' if args.installed else 'galaxian-report.json')).write_text(json.dumps(report,indent=2)+'\n')
    print(f"PASS Galaxian: {len(r['cases'])} source-code scenarios, all32 refresh values on six random stages, both players'7650 award, rolling HUD and four bitmap checks; six main-loop7650/high-score/extra-life/popup-timer cases")
    return 0
if __name__=='__main__':raise SystemExit(main())
