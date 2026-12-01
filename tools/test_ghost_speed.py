"""Local MAME tests of the exact source-built fast reference and variation ZIPs."""
from pathlib import Path
import hashlib
import json
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import project


def main():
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
        override=verification.get('clone_override')
        def check_override():
            if override:
                path=Path(override['path'])
                if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest()!=override['sha256']:
                    raise ValueError('Required clone U6 is missing or changed: '+tree)
        check_override()
        runtime=output/'ghost-speed'
        runtime.mkdir(parents=True,exist_ok=True)
        evidence=runtime/'ghost-speed-result.json'
        evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig',
                 '-rompath',str(archive.parent),'-window','-video','none','-sound','none',
                 '-nothrottle','-skip_gameinfo','-seconds_to_run','55','-autoboot_delay','0',
                 '-autoboot_script',str(ROOT/'tests/ghost-speed.lua'),'-cfg_directory','cfg',
                 '-nvram_directory','nvram','-state_directory','sta','-snapshot_directory','snap']
        run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=90)
        (runtime/'mame.log').write_text(run.stdout+run.stderr,encoding='utf-8')
        if run.returncode or not evidence.exists():
            raise ValueError(f'MAME measurement failed for {tree}: {run.stdout}{run.stderr}')
        if hashlib.sha256(archive.read_bytes()).hexdigest()!=digest:
            raise ValueError('Archive changed during MAME test: '+tree)
        check_override()
        reports[tree]={'clone_override':override,'archive_sha256':digest,'source_sha256':verification['source_sha256'],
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
            assert all(0x47<=i<0x53 or 0xf9a<=i<0x1000 for i in differences)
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
            assert all(0x94bd<=i<0x94df for i in changed),'Unexpected U6 change'
        else:
            assert not differences,'Unexpected change to '+name
        source_only_differences.append({'chip':name,'changed_bytes':len(differences)})
    report={'passed':all(c['passed'] for c in checks),'seeded':True,
            'checks':checks,'artifacts':reports,'source_build_differences':source_only_differences,
            'limits':'Controlled straight-segment RAM-seeded cases; not full gameplay, audio or hardware timing validation.'}
    (ROOT/'src/mspac-is-back/build/ghost-speed-report.json').write_text(json.dumps(report,indent=2)+'\n')
    for check in checks:
        print(('PASS' if check['passed'] else 'FAIL')+' '+check['mode']+' '+check.get('pattern','')+
              ': '+str(check.get('reference_pixels',check.get('reference')))+' -> '+str(check.get('modified_pixels',check.get('modified'))))
    return 0 if report['passed'] else 1


if __name__=='__main__':
    raise SystemExit(main())
