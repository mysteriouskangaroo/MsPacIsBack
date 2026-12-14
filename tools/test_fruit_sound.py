"""Exact-package pickup-tone regression and retained source-built reproduction."""
from pathlib import Path
import argparse,hashlib,json,os,subprocess,tempfile
import project
from test_fruit_collision import collision_changes
from test_ghost_collision import ghost_collision_changes
from continue_test_support import continue_offsets
from freeplay_test_support import freeplay_offsets

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--installed',action='store_true')
    parser.add_argument('--reproduce-only',action='store_true')
    args=parser.parse_args();out=project.ROOT/'src/mspac-is-back/build'
    baseline=out/'fruit-sound-baseline';base=json.loads((baseline/'verification.json').read_text())
    v=base if args.reproduce_only else json.loads((out/'verification.json').read_text())
    info=v['deployment']if args.installed and not args.reproduce_only else v
    archive=baseline/'merged-roms/mspacman.7z'if args.reproduce_only else Path(info['archive'])
    def verify():
        assert v['status']=='passed'and v['packaged']
        assert project.source_digest(baseline/'asm'if args.reproduce_only else project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for entry in project.runtime_overrides(info):
            path=archive.parent/'mspacmnf'/Path(entry['path']).name if args.reproduce_only else Path(entry['path'])
            assert hashlib.sha256(path.read_bytes()).hexdigest()==entry['sha256']
    verify()
    if not args.reproduce_only:
        # Keep the original reproduction immutable. Later maze/HUD/rules changes
        # are already present in the source-built pre-HSS predecessor; compare
        # current additions against that bounded baseline, not every later mod.
        comparison=out/'high-score-baseline' if json.loads((out.parent/'asm/manifest.json').read_text()).get('high_scores')else baseline
        for name,_,_ in project.CHIPS:
            old=(comparison/'chips'/name).read_bytes();new=(out/'chips'/name).read_bytes()
            allowed=set(range(0x4ea,0x4f2))|{0xffe,0xfff}if name=='pacman.6e'else{project.bitswap(a-0x8000,(8,7,5,9,10,6,3,4,2,1,0))for a in range(0x8784,0x8787)}if name=='u5'else set()
            allowed.update(continue_offsets(name)|freeplay_offsets(name))
            allowed.update(collision_changes(name)) # Independently bounded/tested in-place pickup fix.
            allowed.update(ghost_collision_changes(name)) # Independent8-byte post-player contact guard.
            assert len(old)==len(new)and all(a==b or i in allowed for i,(a,b)in enumerate(zip(old,new))),name
        for name,_ in project.ASSETS:assert(comparison/'assets'/name).read_bytes()==(out/'assets'/name).read_bytes(),name
    where=out/('fruit-sound-reproduction'if args.reproduce_only else'fruit-sound-installed'if args.installed else'fruit-sound')
    where.mkdir(exist_ok=True)
    for name in('fruit-popup-result.json','fruit-sound-trace.json'):(where/name).unlink(missing_ok=True)
    cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','3000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/fruit-sound.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    with tempfile.TemporaryDirectory(prefix='inputs-',dir=where)as settings:
        cmd[cmd.index('-cfg_directory')+1]=settings
        result=subprocess.run(cmd,cwd=where,env=dict(os.environ,MSPAC_FRUIT_CANONICAL='0'),capture_output=True,text=True,timeout=150)
    (where/'mame.log').write_text(result.stdout+result.stderr);assert result.returncode==0,result.stdout+result.stderr
    flow=json.loads((where/'fruit-popup-result.json').read_text());trace=json.loads((where/'fruit-sound-trace.json').read_text())
    assert flow['passed']and len(flow['cases'])==10,flow['failures']
    cases=[]
    for index,case in enumerate(flow['cases'],1):
        events=[e for e in trace['events']if e['case']==index]
        pickups=[e for e in events if e['address']==0x4ebc and e['pc']==0x19cd]
        starts=[e for e in events if e['address']==0x4ebe and e['value']==4]
        assert len(pickups)==(1 if case['action']=='none'else 2)
        ordinary=case['action']=='none'
        if args.reproduce_only:
            assert len(starts)==1 if ordinary else len(starts)>2,(index,len(starts))
        else:
            releases=[e for e in trace['releases']if e['case']==index]
            assert len(releases)==(1 if ordinary else 2)and all(e['requests']&4==0 for e in releases)
            assert len(starts)==1 if ordinary else len(starts)<=2,(index,len(starts))
            last=[e for e in starts if e['frame']>=pickups[-1]['frame']]
            assert len(last)==1,(index,'last pickup must play once',last)
            end=[e for e in events if e['address']==0x4ebc and e['frame']>last[0]['frame']and e['old']&4 and not(e['value']&4)]
            assert end and end[0]['frame']-last[0]['frame']==23,(index,'native24-tick pickup tone')
        cases.append(dict(level=case['level'],player=case['player'],same_irq=case['same_irq'],action=case['action'],pickups=len(pickups),tone_starts=len(starts)))
    verify();project.write(out/('fruit-sound-reproduction-report.json'if args.reproduce_only else'fruit-sound-installed-report.json'if args.installed else'fruit-sound-report.json'),dict(passed=True,reproduced=args.reproduce_only,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),cases=cases,trace=trace,limits='Seeded contacts/thresholds; native IRQ, collision, sound arbitration and output-register traces. Not human listening, physical-board timing or complete gameplay validation.'))
    print('PASS fruit sound: '+('reproduced old pickup restarting between replacement-fruit bounces'if args.reproduce_only else'old request retires at release; no repeated pickup starts; final pickup plays native24-tick tone; scores/popups intact; chip differences limited to release wrapper and separately checked collision fix'))

if __name__=='__main__':main()
