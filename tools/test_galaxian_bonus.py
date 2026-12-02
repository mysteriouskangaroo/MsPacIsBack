"""Exact-package checks of Galaxian bonuses,7650 awards and energizer risk/reward and rolling HUD history."""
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
    command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','300','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/galaxian-bonus.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=180);(runtime/'mame.log').write_text(run.stdout+run.stderr)
    assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
    check();r=json.loads(evidence.read_text());types=[(0,20,6),(1,15,7),(2,21,8),(3,7,9),(4,20,10),(5,21,11),(6,22,12),(56,9,13)]
    awards=[100,200,500,700,1000,2000,5000,7650];seen=set();masks=set()
    def bcd(h):return int(''.join(f'{b:02x}' for b in bytes.fromhex(h)[::-1]))
    history=[(0x90,20),(0x94,15),(0x98,21),(0x9c,7),(0xa0,20),(0xa4,23),(0xa8,22),(0xa8,22),(0x78,9)]
    cycle=[(0x7c,20),(0x7d,23),(0x7e,22),(0x7f,9)]
    for c in r['cases']:
        assert c['bank_reads']==0,c
        if c['kind'] in ('spawn','risk','pair'):
            remaining=c['mask'].bit_count() if c['kind']!='pair' else 0
            level=c['level'];index=(level if level<7 else level-1) if level<9 else (level-1)%4+remaining
            assert c['selected']==index and (c['sprite'],c['color'],c['score'])==types[index],c
            expected_flags='0101' if c['kind']=='pair' else '0100' if c['dots']==64 else '0001'
            assert c['flags']==expected_flags and c['inactive']=='5a'*46,c
            if c['kind']=='pair':assert c['first']==c['held']==(c['level']-1)%4+4,c
            if c['kind']=='risk':
                seen.add(c['level']);masks.add(c['mask'])
                assert c['saved']==bytes(0x14 if c['mask']&(1<<i) else 0x40 for i in range(4)).hex(),c
        elif c['kind']=='collect':
            fruit=c['fruit'];assert c['popup']==(62 if fruit==7 else fruit+8) and c['color']==1 and c['active']==0,c
            assert c['queue']==bytes((25,fruit+6)).hex(),c
            assert bcd(c['p1'] if c['player']==0 else c['p2'])==awards[fruit],c
            assert bcd(c['p2'] if c['player']==0 else c['p1'])==0,c
        elif c['kind']=='history':
            count=c['level']+1;pairs=[history[i] if i<9 else cycle[(i-9)%4] for i in range(max(0,count-5),count)];pairs+= [(0x40,0)]*(5-len(pairs))
            tiles=''.join((bytes(({0x7c:0xa0,0x7d:0xa4,0x7e:0xa8,0x7f:0x78}[code],code,{0x7c:0xa2,0x7d:0xa6,0x7e:0xaa,0x7f:0x7a}[code],{0x7c:0xa3,0x7d:0xa7,0x7e:0xab,0x7f:0x7b}[code])).hex() if 0x7c<=code<0x80 else bytes(range(code,code+4)).hex()) if code!=0x40 else '40404040' for code,color in pairs)
            colors=''.join((bytes((9,19,9,9)) if code==0x7f else bytes([color])*4).hex() for code,color in pairs)
            assert c['tiles']==tiles and c['colors']==colors,c
            assert c['lives']=='5a'*20,c
    assert seen==set(range(9,256)) and masks==set(range(16))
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
    # The tiny mark occupies six previously empty pixels; every fruit pixel
    # and its RGB color must remain identical to the original full-sized icon.
    mark={(0,0),(1,0),(2,0),(2,1),(1,2),(1,4)}
    for name,native in reference['native_history'].items():
        grid=reference['risk_history'][name]
        assert all(grid[y][x]==('W' if (x,y) in mark else native[y][x]) for y in range(16) for x in range(16))
        assert all(native[y][x]=='.' for x,y in mark)
    art=[];rendered={}

    for sample in r['samples']:
        if sample['name'].startswith('history-'):continue
        pixels=array.array('I');pixels.frombytes((runtime/(sample['name']+'.rgb')).read_bytes())
        actual={(sample['height']-1-y,x):pixels[y*sample['width']+x] for y in range(sample['height']) for x in range(sample['width']) if pixels[y*sample['width']+x]}
        grid=reference['risk_history'][sample['name'].removeprefix('icon-risk-')] if sample['name'].startswith('icon-risk-') else reference['native_history'][sample['name'].removeprefix('icon-native-')] if sample['name'].startswith('icon-native-') else reference['points' if sample['name']=='sprite-7650' else 'moving']
        colors={'.':0,'R':0xff0000,'B':0x2121ff,'Y':0xdedeff if sample['name']=='sprite-7650' else 0xffff00,'W':0xdedeff,'T':0xde9751,'G':0x00ff00,'C':0x47b8ae,'S':0x47b8ff}
        expected={(x,y):colors[p] for y,row in enumerate(grid) for x,p in enumerate(row) if p!='.'}
        def normalize(p):
            ox=min(x for x,y in p);oy=min(y for x,y in p);return {(x-ox,y-oy):v for (x,y),v in p.items()}
        assert normalize(actual)==normalize(expected),(sample['name'],len(actual),len(expected))
        rendered[sample['name']]=normalize(actual)
        art.append(sample['name'])
    for fruit in ('apple','pear','banana','galaxian'):
        actual=rendered['icon-risk-'+fruit]
        assert all(actual[x,y]==0xdedeff for x,y in mark)
        fruit_pixels={p:c for p,c in actual.items() if p not in mark}
        native=rendered['icon-galaxian' if fruit=='galaxian' else 'icon-native-'+fruit]
        assert normalize(fruit_pixels)==native,fruit
    live=runtime/'gameplay';live.mkdir(exist_ok=True)
    live_evidence=live/'galaxian-gameplay-result.json';live_evidence.unlink(missing_ok=True)
    live_command=command.copy();live_command[live_command.index(str(project.ROOT/'tests/galaxian-bonus.lua'))]=str(project.ROOT/'tests/galaxian-gameplay.lua')
    live_run=subprocess.run(live_command,cwd=live,capture_output=True,text=True,timeout=180)
    (live/'mame.log').write_text(live_run.stdout+live_run.stderr)
    assert live_run.returncode==0 and live_evidence.exists(),live_run.stdout+live_run.stderr
    live_result=json.loads(live_evidence.read_text());assert live_result['passed'] and len(live_result['cases'])==62
    check()
    report={'passed':True,'installed':args.installed,'source_sha256':v['source_sha256'],'archive_sha256':v['archive_sha256'],'archive':str(archive),'clone_overrides':overrides,'cases':len(r['cases']),'risk_levels':sorted(seen),'all_16_energizer_masks':True,'art_checked':art,'main_loop_cases':live_result['cases'],'limits':'Seeded source-code calls and physical-graphics pixels; not complete gameplay or physical-board timing validation.'}
    (out/('galaxian-installed-report.json' if args.installed else 'galaxian-report.json')).write_text(json.dumps(report,indent=2)+'\n')
    print(f"PASS Galaxian: {len(r['cases'])} source-code scenarios, all247 later boards, all16 energizer masks, both players'7650 award, rolling HUD and ten bitmap checks;62 main-loop bonus/high-score/extra-life/popup-timer cases")
    return 0
if __name__=='__main__':raise SystemExit(main())
