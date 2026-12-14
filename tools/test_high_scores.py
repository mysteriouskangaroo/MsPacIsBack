"""Local top-five initials, continue/handoff, finale and Dallas SRAM tests."""
import argparse, concurrent.futures, hashlib, json, os, subprocess, tempfile
from pathlib import Path
import project, high_scores
from test_hud_border import png
from continue_test_support import continue_offsets

def packed(n):
    out=[]
    for _ in range(4):v=n%100;n//=100;out.append((v//10)*16+v%10)
    return bytes(out)

def fixture(rows):
    data=b''.join(packed(n)+s.encode()for n,s in rows)
    assert len(data)==35
    return data+bytes([sum(data)&255,0,0x48,0x51])

ROWS=[(500000,'AAA'),(300000,'BBB'),(200000,'CCC'),(100000,'DDD'),(50000,'EEE')]

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');p.add_argument('--quick',action='store_true');p.add_argument('--scenario',help='Run only this action');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';asm=out.parent/'asm'
    v=json.loads((out/'verification.json').read_text());assert v['status']=='passed'and v['packaged']
    assert v['source_sha256']==project.source_digest(asm)
    archive=Path(v['deployment']['archive']if args.installed else v['archive'])
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
    values,_,_=high_scores.assemble(asm,out,project.resolve(project.config()['assembler']))
    offsets=high_scores.physical(values)
    for name,_,_ in project.CHIPS:
        old=(out/'high-score-baseline/chips'/name).read_bytes();new=(out/'chips'/name).read_bytes()
        allowed=set(offsets.get(name,{}))|continue_offsets(name)|({0xffe,0xfff}if name in ('pacman.6e','pacman.6f','pacman.6h')else set())
        assert len(old)==len(new)and all(a==b or i in allowed for i,(a,b)in enumerate(zip(old,new))),name
    for name in ('5e','5f','82s123.7f','82s126.4a','82s126.1m','82s126.3m'):
        high_scores.verify_graphics((out/'high-score-baseline/assets'/name).read_bytes(),(out/'assets'/name).read_bytes(),name)
    root=out/('high-scores-installed'if args.installed else'high-scores')
    def run(case,payload=None):
        action,player,score,model,kind=case
        where=root/f'{action}-p{player+1}-s{score}-hw{int(model)}-{kind}';where.mkdir(parents=True,exist_ok=True)
        initial=fixture(ROWS)if kind=='valid'else bytes([0xff])*39
        if kind=='corrupt':initial=fixture(ROWS)[:35]+bytes([0,0,0x48,0x51])
        if payload is not None:initial=payload
        (where/'nvram-input.bin').write_bytes(initial)
        final_score=score+(107500 if action=='win'else 0)
        qualify=final_score>50000 if model and kind=='valid'else final_score>0
        with tempfile.TemporaryDirectory(prefix='cfg-',dir=where)as cfg:
            cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','250','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/high-scores.lua'),'-cfg_directory',cfg,'-nvram_directory',str(where/'mame-nvram'),'-snapshot_directory','snap']
            env=dict(os.environ,MSPAC_HSS_ACTION=action,MSPAC_HSS_PLAYER=str(player),MSPAC_HSS_LEVEL='53'if action=='win'else'17'if player else'0',MSPAC_HSS_SCORE=str(score),MSPAC_HSS_MODEL='1'if model else'0',MSPAC_HSS_QUALIFY='1'if qualify else'0',MSPAC_HSS_NVRAM=str(where/'nvram-input.bin'))
            result=subprocess.run(cmd,cwd=where,capture_output=True,text=True,timeout=180,env=env)
        (where/'mame.log').write_text(result.stdout+result.stderr)
        evidence=where/'high-scores-result.json'
        assert result.returncode==0 and evidence.exists(),(case,result.stdout+result.stderr)
        r=json.loads(evidence.read_text());assert r['passed'],(case,r)
        valid=model and initial[37:]==b'HQ'and sum(initial[:35])&255==initial[35]
        expected_boot=initial[:35]if valid else bytes(35)
        assert bytes.fromhex(r['boot_table'])==expected_boot,(case,'boot table')
        if (action in ('decline','idle','win','cocktail','cancel','cancel-cocktail','cancel-no-credit','cancel-freeplay','timeout-edit','edit','edit-cocktail','blank-first','timeout-back','hold','hold-cocktail','hold-timeout','start1','start2','both-starts','order')or action.startswith('coins'))and qualify:
            current=score+107500 if action=='win'else score
            entries=ROWS[:]if model and kind=='valid'else[(0,'\0\0\0')]*5
            name={'idle':'AAA','timeout-edit':'BAA','edit':'C@B','edit-cocktail':'C@B','blank-first':'@B@','timeout-back':'B@A','hold':'GVB','hold-cocktail':'GVB','hold-timeout':'CAA'}.get(action,'BAZ')
            if action.startswith('coins'):name='BAA'
            if action=='order':name='AAB'
            i=next((i for i,(n,_)in enumerate(entries)if current>n),None)
            if i is not None:entries.insert(i,(current,name));entries=entries[:5]
            expected=fixture(entries)
            expected=expected[:36]+initial[36:37]+expected[37:]
            assert bytes.fromhex(r['table'])==expected[:35],(case,'sorting/initials',r['table'],expected.hex())
            if model:assert (where/'nvram-output.bin').read_bytes()==expected,(case,'SRAM save')
            if action in ('edit','edit-cocktail','timeout-back'):
                width,height,pixels=png(where/'snap/back-arrow.png')
                assert (width,height)==(224,288)
                colors=set()
                for y,row in enumerate(high_scores.ARROW_PIXELS):
                    for x,c in enumerate(row):
                        px,py=152+x,96+i*32+y
                        if action=='edit-cocktail':px,py=width-1-px,height-1-py
                        color=pixels[py][px]
                        assert any(color)==(c=='#'),(case,'inline arrow raster',x,y)
                        if c=='#':colors.add(color)
                assert len(colors)==1,(case,'arrow must use the row color')
        elif action=='accept'or action.startswith('continue-')or action=='two-player':
            entries=ROWS[:]if valid else[(0,'\0\0\0')]*5
            runs=[(score,'@@@')]
            if action.startswith('continue-'):
                if action=='continue-repeat':runs.append((350000,'@@@'))
                runs.append((700000 if action=='continue-higher'else 600000 if action=='continue-tie'else 10000 if action=='continue-lower-nonqual'else 310 if score==320 else 123450,'BAZ'))
            if action=='two-player':runs=[(123450,'BAZ'),(234560,'@@@'),(179000,'BAZ')]
            for current,name in runs:
                i=next((i for i,(n,_)in enumerate(entries)if current>n),None)
                if i is not None:entries.insert(i,(current,name));entries=entries[:5]
            expected=fixture(entries)
            expected=expected[:36]+initial[36:37]+expected[37:]
            assert bytes.fromhex(r['table'])==expected[:35],(case,'continued score sorting/blanks',r['table'],expected.hex())
            if model:
                assert (where/'nvram-output.bin').read_bytes()==(expected if r['writes']else initial),(case,'continued SRAM save')
        elif action in ('boot','attract','service')or not qualify:
            assert bytes.fromhex(r['table'])==expected_boot,(case,'unexpected table change')
            assert (where/'nvram-output.bin').read_bytes()==initial,(case,'unexpected SRAM write')
        print('PASS high scores:',case,flush=True)
        return case,r,where
    cases=[('boot',0,0,True,'valid'),('decline',0,123450,True,'valid'),('decline',1,123450,True,'valid'),('decline',0,123450,False,'blank'),('accept',0,123450,True,'valid'),('two-player',0,123450,True,'valid')]
    cases += [('edit',0,123450,True,'valid'),('edit',1,123450,True,'valid'),('edit-cocktail',1,123450,True,'valid'),('blank-first',0,123450,True,'valid'),('timeout-back',0,123450,True,'valid')]
    cases += [('hold',0,123450,True,'valid'),('hold',1,123450,True,'valid'),('hold-cocktail',1,123450,True,'valid'),('hold',0,123450,False,'blank'),('hold-timeout',0,123450,True,'valid')]
    cases += [(action,player,123450,True,'valid')for action in ('coins','coins-bcd','coins-ratio','start1','start2','both-starts')for player in (0,1)]
    cases += [('order',player,123450,True,'valid')for player in (0,1)]
    cases += [(action,player,600000,True,'valid')for action in ('continue-lower','continue-higher','continue-repeat','continue-tie','continue-lower-nonqual')for player in (0,1)]
    cases += [('accept',player,n,True,'valid')for player in (0,1)for n in (0,50000,75000)]
    cases += [('continue-lower',player,600000,False,'blank')for player in (0,1)]
    cases += [('continue-lower',player,320,model,'blank')for player in (0,1)for model in (False,True)]
    if not args.quick:
        cases += [('decline',0,n,True,'valid')for n in (99999990,12345670,1000000,999990,600000,350000,200000,75000,50000,0)]
        cases += [('decline',0,123450,True,'blank'),('boot',0,0,True,'blank'),('boot',0,0,True,'corrupt'),('service',0,0,True,'valid'),('attract',0,0,True,'valid'),('idle',1,123450,True,'valid'),('cocktail',1,123450,True,'valid'),('accept',1,123450,True,'valid'),('win',0,40000,True,'valid'),('win',1,40000,True,'valid'),('win',0,999990,True,'valid'),('win',1,9999990,True,'valid'),('accept',0,12345670,True,'valid'),('cancel',0,12345670,True,'valid'),('cancel',1,12345670,True,'valid'),('cancel-cocktail',1,12345670,True,'valid'),('cancel-no-credit',0,12345670,True,'valid'),('cancel-freeplay',1,12345670,True,'valid'),('timeout-edit',0,12345670,True,'valid')]
    if args.scenario:cases=[c for c in cases if c[0]==args.scenario];assert cases,'Unknown scenario'
    with concurrent.futures.ThreadPoolExecutor(max_workers=3)as pool:results=list(pool.map(run,cases))
    if not args.scenario:
        saved=next(where/'nvram-output.bin'for case,_,where in results if case==('decline',0,123450,True,'valid'))
        results.append(run(('boot',0,0,True,'power-cycle'),saved.read_bytes()))
        saved=next(where/'nvram-output.bin'for case,_,where in results if case==('edit',0,123450,True,'valid'))
        results.append(run(('boot',0,0,True,'blank-power-cycle'),saved.read_bytes()))
    if not args.scenario:
        saved=next(where/'nvram-output.bin'for case,_,where in results if case==('continue-lower',0,600000,True,'valid'))
        results.append(run(('boot',0,0,True,'continued-power-cycle'),saved.read_bytes()))
    project.write(root/(f'report-{args.scenario}.json'if args.scenario else'report.json'),dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),installed=args.installed,cases=[dict(case=c,result=r)for c,r,_ in results],limits='Exact shipped ROMs. Explicit SRAM test model for optional hardware; stock MAME session-only also tested. Scripted input/seeding, not interactive play or physical adapter/timing validation.'))
if __name__=='__main__':main()
