"""Local MAME tests of the exact source-built fast reference and variation ZIPs."""
from pathlib import Path
import argparse
import os
import hashlib
import json
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import project


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--inverted',action='store_true',help='Measure variation on inverted board 30')
    args=parser.parse_args()
    reports={}
    for tree in ('speedup-originals','mspac-is-back'):
        output=ROOT/'src'/tree/'build'
        verification=json.loads((output/'verification.json').read_text())
        archive=Path(verification['archive'])
        digest=hashlib.sha256(archive.read_bytes()).hexdigest()
        if verification['status']!='passed' or digest!=verification['archive_sha256']:
            raise ValueError('Build/package verification is stale: '+tree)
        if project.source_digest(ROOT/'src'/tree/'asm')!=verification['source_sha256']:
            raise ValueError('Source changed since build: '+tree)
        overrides=project.runtime_overrides(verification)
        def check_override():
            for override in overrides:
                path=Path(override['path'])
                if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest()!=override['sha256']:
                    raise ValueError('Required clone chip is missing or changed: '+tree)
        check_override()
        runtime=output/('ghost-speed-inverted' if args.inverted else 'ghost-speed')
        runtime.mkdir(parents=True,exist_ok=True)
        evidence=runtime/'ghost-speed-result.json'
        evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig',
                 '-rompath',str(archive.parent),'-window','-video','none','-sound','none',
                 '-nothrottle','-skip_gameinfo','-seconds_to_run','55','-autoboot_delay','0',
                 '-autoboot_script',str(ROOT/'tests/ghost-speed.lua'),'-cfg_directory','cfg',
                 '-nvram_directory','nvram','-state_directory','sta','-snapshot_directory','snap']
        env=dict(os.environ,MSPAC_TEST_LEVEL='29' if args.inverted and tree=='mspac-is-back' else '0')
        run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=90,env=env)
        (runtime/'mame.log').write_text(run.stdout+run.stderr,encoding='utf-8')
        if run.returncode or not evidence.exists():
            raise ValueError(f'MAME measurement failed for {tree}: {run.stdout}{run.stderr}')
        if hashlib.sha256(archive.read_bytes()).hexdigest()!=digest:
            raise ValueError('Archive changed during MAME test: '+tree)
        check_override()
        reports[tree]={'clone_overrides':overrides,'archive_sha256':digest,'source_sha256':verification['source_sha256'],
                       'results':json.loads(evidence.read_text())}
    baseline=reports['speedup-originals']['results']['scenarios']
    modified=reports['mspac-is-back']['results']['scenarios']
    checks=[]
    assert len(baseline)==len(modified)==26
    for before,after in zip(baseline,modified):
        assert (before['mode'],before['pattern'])==(after['mode'],after['pattern'])
        if before['mode'].startswith('collision_'):
            if before['mode']=='collision_normal':
                passed=before['dead']>0 and after['dead']>0
            else:
                passed=before['dead']==after['dead']==0 and before['ghost_chain']==after['ghost_chain']==1 and before['score']==after['score']
            passed=passed and before['pixels']==after['pixels']==[1]*4
            checks.append({'mode':before['mode'],'passed':passed,'reference':before,'modified':after})
            continue
        if before['mode'] in ('returning_eyes','house'):
            passed=before['pixels']==after['pixels'] and before['gate_updates']==after['gate_updates']==[0]*4
            checks.append({'mode':before['mode'],'reference_pixels':before['pixels'],
                           'modified_pixels':after['pixels'],'expected_ratio':'unchanged','passed':passed})
            continue
        population=before['pattern'].bit_count()
        if before['mode']=='blue_transition':
            expected_before=[128]*4
            expected_after=[160]*4 # 32 non-blue frames at 3 ticks + 32 blue at 2.
            before_slots=[0]*14
            after_slots=[0]*14
            for normal,blue in zip([0,3,6,9],[1,4,7,10]):
                before_slots[normal]=64; before_slots[blue]=64
                after_slots[normal]=96; after_slots[blue]=64
            after_ticks=[160]*4
            ratio='blue transitions: stock while blue, 3/2 otherwise'
        else:
            selected={'normal':[0,3,6,9],'frightened':[1,4,7,10],
                      'tunnel':[2,5,8,11],'frightened_tunnel':[2,5,8,11],
                      'elroy1':[13,3,6,9],'elroy2':[12,3,6,9],
                      'mixed':[1,3,7,9]}[before['mode']]
            blue_flags=([True]*4 if before['mode'] in ('frightened','frightened_tunnel')
                        else [True,False,True,False] if before['mode']=='mixed' else [False]*4)
            factors=[4 if blue else 6 for blue in blue_flags]
            expected_before=[population*4]*4
            expected_after=[population*factor for factor in factors]
            after_ticks=[32*factor for factor in factors]
            before_slots=[0]*14
            after_slots=[0]*14
            for ghost,slot in enumerate(selected):
                before_slots[slot]=128
                after_slots[slot]=after_ticks[ghost]
            ratio='stock blue / 3:2 non-blue'
        passed=(before['pixels']==expected_before and after['pixels']==expected_after
                and before['gate_updates']==[128]*4 and after['gate_updates']==after_ticks
                and before['slots']==before_slots and after['slots']==after_slots)
        checks.append({'mode':before['mode'],'pattern':hex(before['pattern']),
                       'reference_pixels':before['pixels'],'modified_pixels':after['pixels'],
                       'expected_ratio':ratio,'passed':passed})
    # This compares two source-built trees, never original CPU binaries. It
    # catches unintended changes to player movement, other rules, and daughterboard.
    source_only_differences=[]
    for name,_,_ in project.CHIPS:
        before=(ROOT/'src/speedup-originals/build/chips'/name).read_bytes()
        after=(ROOT/'src/mspac-is-back/build/chips'/name).read_bytes()
        differences=[i for i,(x,y) in enumerate(zip(before,after)) if x!=y]
        if name=='pacman.6f':
            assert all(any(a<=i<b for a,b in [(0x47,0x53),(0x257,0x25f),(0x2d7,0x2df),(0x41f,0x427),(0x490,0x498),(0x4fe,0x501),(0x510,0x513),(0x52e,0x531),(0x56f,0x572),(0x584,0x587),(0x599,0x59c),(0x5ae,0x5b1),(0x87d,0x880),(0x883,0x886),(0x8bf,0x8c2),(0x8c5,0x8c8),(0xf9a,0x1000)]) for i in differences)
            assert before[0x80b]==after[0x80b]==1
        elif name=='u6':
            # Only the decoded shared selector may differ; compare two builds
            # of source, never original CPU inputs or catalog hashes.
            def view(raw):
                fake={chip:bytes(size) for chip,_,size in project.CHIPS}
                fake['u6']=raw
                return project.decode(fake)[1]
            before_view,after_view=view(before),view(after)
            changed=[i for i,(x,y) in enumerate(zip(before_view,after_view)) if x!=y]
            assert all(any(a<=i<b for a,b in [(0x93dc,0x93f9),(0x94bd,0x94df),(0x94fb,0x94fe),(0x9513,0x9516),(0x9531,0x9537),(0x9542,0x9545),(0x9549,0x954c),(0x9550,0x9553),(0x97a9,0x97b0)]) for i in changed),'Unexpected U6 change'
        elif name=='u5':
            def view5(raw):
                fake={chip:bytes(size) for chip,_,size in project.CHIPS}
                fake['u5']=raw
                return project.decode(fake)[1]
            changed=[i for i,(x,y) in enumerate(zip(view5(before),view5(after))) if x!=y]
            assert all(any(a<=i<b for a,b in [(0x2419,0x241c),(0x2448,0x244b),(0x248a,0x248d),(0x8001,0x8004),(0x8058,0x805b),(0x8082,0x8085),(0x869c,0x869f),(0x86b1,0x86b4),(0x86c5,0x86c8),(0x86d9,0x86dc)]) for i in changed),'Unexpected U5 change'
        elif name=='pacman.6e':
            assert all(0x65<=i<0x68 or 0xf3c<=i<0x1000 for i in differences)
        elif name=='pacman.6h':
            assert all(any(a<=i<b for a,b in [(0x419,0x41c),(0x448,0x44b),(0x487,0x48a),(0x534,0x541),(0xc5e,0xc61),(0xfba,0x1000)]) for i in differences)
        elif name=='pacman.6j':
            assert all(0xe5c<=i<0xffa for i in differences)
        else:
            assert not differences,'Unexpected change to '+name
        source_only_differences.append({'chip':name,'changed_bytes':len(differences)})
    report={'passed':all(c['passed'] for c in checks),'seeded':True,'inverted':args.inverted,
            'checks':checks,'artifacts':reports,'source_build_differences':source_only_differences,
            'limits':'Controlled straight-segment RAM-seeded cases; not full gameplay, audio or hardware timing validation.'}
    (ROOT/'src/mspac-is-back/build'/('ghost-speed-inverted-report.json' if args.inverted else 'ghost-speed-report.json')).write_text(json.dumps(report,indent=2)+'\n')
    for check in checks:
        print(('PASS' if check['passed'] else 'FAIL')+' '+check['mode']+' '+check.get('pattern','')+
              ': '+str(check.get('reference_pixels',check.get('reference')))+' -> '+str(check.get('modified_pixels',check.get('modified'))))
    return 0 if report['passed'] else 1


if __name__=='__main__':
    raise SystemExit(main())
