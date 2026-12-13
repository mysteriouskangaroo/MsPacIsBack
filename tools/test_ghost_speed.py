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
from stage_hud_test_support import stage_hud_offsets
from continue_test_support import continue_offsets
from freeplay_test_support import freeplay_offsets
from test_fruit_collision import collision_changes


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
                 '-nothrottle','-skip_gameinfo','-seconds_to_run','6000','-autoboot_delay','0',
                 '-autoboot_script',str(ROOT/'tests/ghost-speed.lua'),'-cfg_directory','cfg',
                 '-nvram_directory','nvram','-state_directory','sta','-snapshot_directory','snap']
        env=dict(os.environ,MSPAC_TEST_LEVELS='35' if args.inverted else '0,1,3,4,5,8,9,17,18,35,36,53,54,255',
                 MSPAC_TABLE_LEVELS='29,45,61' if args.inverted else '0,1,3,4,5,8,9,17,18,35,36,53,54,255')
        run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=240,env=env)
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
    assert len(baseline)==len(modified)==(41 if args.inverted else 434)
    reference=(ROOT/'src/speedup-originals/build/cpu-enabled.bin').read_bytes()
    selected={'normal':[0,3,6,9],'frightened':[1,4,7,10],
              'tunnel':[2,5,8,11],'frightened_tunnel':[2,5,8,11],
              'elroy1':[13,3,6,9],'elroy2':[12,3,6,9],'mixed':[1,3,7,9]}

    def expected(case,modified):
        level=case['level']
        # Requested speeds, expressed relative to stock board-1 ghosts.
        # Divide these targets by the stock normal-mask population, so stock
        # difficulty acceleration cannot compound the requested percentage.
        from fractions import Fraction
        target=Fraction(133,100) if level<5 else Fraction(3,2) if level<18 else Fraction(8,5) if level<36 else Fraction(17,10)
        difficulty=reference[0x68+min(level,20)]
        group=reference[0x796+6*difficulty]
        table=0x330f+42*group
        normal_population=sum(x.bit_count() for x in reference[table+16:table+20])
        multiplier=target*15/normal_population
        extra=multiplier-1 if modified else Fraction(0)
        slots=[0]*14
        for frame in range(case['frames']):
            mode=case['mode']
            if mode=='blue_transition':
                mode='frightened' if (frame//16)%2 else 'normal'
            chosen=selected[mode]
            blues=([True]*4 if mode in ('frightened','frightened_tunnel')
                   else [True,False,True,False] if mode=='mixed' else [False]*4)
            bonus=((2*(frame+1)*extra.numerator)//extra.denominator
                   -(2*frame*extra.numerator)//extra.denominator)
            for ghost,slot in enumerate(chosen):
                slots[slot]+=2+(bonus if not blues[ghost] else 0)
        pixels=[0]*4
        ticks=[0]*4
        for slot,count in enumerate(slots):
            ghost=0 if slot>=12 else slot//3
            ticks[ghost]+=count
            pattern=case['pattern']
            if case['stock_patterns']:
                offset=8 if slot==12 else 12 if slot==13 else 16+4*(slot%3)
                data=reference[table+offset:table+offset+4]
                # Game shifts the second word first, then the first word;
                # carry comes from the first word's most significant bit.
                pattern=int.from_bytes(data[:2],'little')<<16 | int.from_bytes(data[2:],'little')
            pixels[ghost]+=(count//32)*pattern.bit_count()+sum((pattern>>(31-i))&1 for i in range(count%32))
        return pixels,ticks,slots

    for before,after in zip(baseline,modified):
        assert before['bank_switch_reads']==after['bank_switch_reads']==0, 'Unexpected daughterboard decode trap access'
        identity=('mode','pattern','frames','level','stock_patterns')
        assert all(before[key]==after[key] for key in identity)
        if before['mode'].startswith('collision_'):
            if before['mode']=='collision_normal':
                passed=before['dead']>0 and after['dead']>0
            else:
                passed=before['dead']==after['dead']==0 and before['ghost_chain']==after['ghost_chain']==1 and before['score']==after['score']
            passed=passed and before['pixels']==after['pixels']==[1]*4
            checks.append({'mode':before['mode'],'board':before['level']+1,'passed':passed,'reference':before,'modified':after})
            continue
        if before['mode'] in ('returning_eyes','house'):
            passed=before['pixels']==after['pixels'] and before['gate_updates']==after['gate_updates']==[0]*4
            checks.append({'mode':before['mode'],'board':before['level']+1,'reference_pixels':before['pixels'],
                           'modified_pixels':after['pixels'],'expected_ratio':'unchanged','passed':passed})
            continue
        expected_before=expected(before,False)
        expected_after=expected(after,True)
        actual=lambda case:(case['pixels'],case['gate_updates'],case['slots'])
        passed=actual(before)==expected_before and actual(after)==expected_after
        checks.append({'mode':before['mode'],'board':before['level']+1,'pattern':hex(before['pattern']),
                       'stock_patterns':before['stock_patterns'],'frames':before['frames'],
                       'reference_pixels':before['pixels'],'modified_pixels':after['pixels'],
                       'expected_reference':expected_before,'expected_modified':expected_after,
                       'actual_reference':actual(before),'actual_modified':actual(after),'passed':passed})
    # This compares two source-built trees, never original CPU binaries. It
    # catches unintended changes to player movement, other rules, and daughterboard.
    source_only_differences=[]
    for name,_,_ in project.CHIPS:
        before=(ROOT/'src/speedup-originals/build/chips'/name).read_bytes()
        after=(ROOT/'src/mspac-is-back/build/chips'/name).read_bytes()
        changed_bytes=sum(x!=y for x,y in zip(before,after))
        # The independent collision suite and build guard pin these exact
        # instructions/overlay/constants; keep the ghost/player audit narrow.
        adjusted=bytearray(before)
        for address in collision_changes(name):adjusted[address]=after[address]
        before=bytes(adjusted)
        differences=[i for i,(x,y) in enumerate(zip(before,after)) if x!=y]
        differences=[i for i in differences if i not in stage_hud_offsets(name)|continue_offsets(name)|freeplay_offsets(name)]
        if name=='pacman.6f':
            assert all(any(a<=i<b for a,b in [(0x317,0x318),(0x31f,0x320),(0x327,0x328),(0x34c,0x34d),(0x5b4,0x5bd),(0x5e6,0x600),(0x608,0x687),(0x47,0x53),(0x257,0x25f),(0x2d7,0x2df),(0x41f,0x427),(0x490,0x498),(0x4fe,0x501),(0x510,0x513),(0x52e,0x531),(0x56f,0x572),(0x584,0x587),(0x599,0x59c),(0x5ae,0x5b1),(0x87d,0x880),(0x883,0x886),(0x8bf,0x8c2),(0x8c5,0x8c8),(0xf9a,0x1000)]) for i in differences)
            assert before[0x80b]==after[0x80b]==1
        elif name=='u6':
            # Audit all reviewed variation ranges in decoded address order;
            # compare source builds, never original CPU inputs/catalog hashes.
            def view(raw):
                fake={chip:bytes(size) for chip,_,size in project.CHIPS}
                fake['u6']=raw
                return project.decode(fake)[1]
            before_view,after_view=view(before),view(after)
            changed=[i for i,(x,y) in enumerate(zip(before_view,after_view)) if x!=y]
            # Maze streams are now generated into explicitly owned data pools;
            # exact source/allocation checks and nine-maze runtime tests cover them.
            assert all(any(a<=i<b for a,b in [(0x8833,0x883a),(0x9590,0x95c3),(0x93dc,0x93f9),(0x88c1,0x946a),(0x94bd,0x94ec),(0x95c8,0x95c9),(0x94fb,0x94fe),(0x9513,0x9516),(0x9531,0x9537),(0x9542,0x9545),(0x9549,0x954c),(0x9550,0x9553),(0x9797,0x979a),(0x97a9,0x97b0),(0x97c4,0x9800),
                    (0x8800,0x8808),(0x9474,0x947c),(0x9499,0x94a1),(0x94b5,0x94bd),(0x951c,0x9524),(0x9578,0x9580),(0x95df,0x95e3)]) for i in changed),'Unexpected U6 change'
        elif name=='u5':
            def view5(raw):
                fake={chip:bytes(size) for chip,_,size in project.CHIPS}
                fake['u5']=raw
                return project.decode(fake)[1]
            changed=[i for i,(x,y) in enumerate(zip(view5(before),view5(after))) if x!=y]
            assert all(any(a<=i<b for a,b in [(0x81dd,0x81e0),(0x08e5,0x08e8),(0x804c,0x804d),(0x134c,0x134d),(0x2b31,0x2b33),(0x8030,0x8048),(0x8060,0x8080),(0x80b0,0x80c0),(0x80f0,0x8100),(0x8108,0x8110),(0x8111,0x8113),(0x8128,0x8140),(0x8150,0x8160),(0x8170,0x8180),(0x8162,0x8165),(0x2d62,0x2d65),(0x21a1,0x21a4),(0x81a1,0x81a4),(0x81b0,0x81c0),(0x81e8,0x81f0),(0x875f,0x8770),(0x8784,0x8787),(0x8793,0x879d),(0x87b2,0x87b5),(0x87f8,0x8800),(0x229a,0x229d),(0x80a2,0x80a5),(0x2419,0x241c),(0x2448,0x244b),(0x248a,0x248d),(0x8001,0x8004),(0x8058,0x805b),(0x8082,0x8085),(0x86b1,0x86b4),(0x869c,0x869f),(0x86c5,0x86c8),(0x86d9,0x86dc)]) for i in changed),'Unexpected U5 change'
        elif name=='u7':
            # Existing title, double-tempo Chase and instruction handoff have
            # independent exact-package tests. Keep this cumulative audit exact.
            from test_attract_title import assert_title_change,isolated_title_baseline
            assert_title_change(isolated_title_baseline(after,before),after)
            def view7(raw):
                chips={chip:bytes(size) for chip,_,size in project.CHIPS};chips['u7']=raw
                return project.decode(chips)[1]
            native,modified=view7(before),view7(after);expected=bytearray(native)
            for start,end in ((0x3bdc,0x3c35),(0x3c60,0x3cd6)):
                assert all(0x20<=n<0xf0 for n in native[start:end])
                expected[start:end]=bytes(n-0x20 for n in native[start:end])
            for a in (*range(0x37ff,0x3814),0x37fd,0x3d4d,0x370b,0x370c):expected[a]=modified[a]
            assert native[0x3e88:0x3e8a]==bytes.fromhex('c93e')
            expected[0x3e88:0x3e8a]=bytes.fromhex('7104')
            for lo,hi in ((0x3b08,0x3b2a),(0x3ce0,0x3d00),(0x3e86,0x3e88),(0x3818,0x390a)):
                expected[lo:hi]=modified[lo:hi] # Independently guarded attract challenge and Act6 overlay/retirement.
            assert modified==expected,'Unexpected U7 code/data change'
        elif name=='pacman.6e':
            #0E46's pursuit counter hook is pinned byte-for-byte by the build.
            assert all(0xe0<=i<0xe4 or 0x65<=i<0x68 or 0x420<=i<0x45f or 0x471<=i<0x57c or 0x674<=i<0x677 or 0x706<=i<0x708 or 0x6be<=i<0x6c1 or 0x8e5<=i<0x8e8 or 0x9e8<=i<0x9ef or i==0x9d9 or i==0x9f0 or 0xa90<=i<0xa93 or 0x779<=i<0x77c or 0x792<=i<0x795 or 0x837<=i<0x83a or 0x952<=i<0x955 or 0x988<=i<0x98b or 0xa45<=i<0xa6f or 0xe46<=i<0xe49 or 0xe62<=i<0xe65 or 0xf3c<=i<0x1000 for i in differences)
        elif name=='pacman.6h':
            assert all(any(a<=i<b for a,b in [(0x4f3,0x4f6),(0xd2e,0xd31),(0xdc6,0xdc9),(0x110,0x120),(0x128,0x195),(0xb4b,0xb4c),(0xb73,0xb74),(0xbfe,0xbff),(0xc00,0xc01),(0x3de,0x3e0),(0x1a8,0x297),(0x2a7,0x30b),(0xb31,0xb33),(0xc03,0xc06),(0xc0c,0xc0f),(0xc13,0xc16),(0xc2e,0xc44),(0x419,0x41c),(0x448,0x44b),(0x487,0x48a),(0x534,0x541),(0xc5e,0xc61),(0xfba,0x1000)]) for i in differences)
        elif name=='pacman.6j':
            assert all(0x30f<=i<0x6a5 or 0x713<=i<0x90a or 0xb08<=i<0xb30 or 0xc00<=i<0xc80 or i==0xb8d or 0x9d2<=i<0xa4f or 0xd00<=i<0xe4f or 0xe4f<=i<0xe5c or 0xce0<=i<0xd00 or 0xe5c<=i<0xffa for i in differences)
        else:
            assert not differences,'Unexpected change to '+name
        source_only_differences.append({'chip':name,'changed_bytes':changed_bytes})
    report={'passed':all(c['passed'] for c in checks),'seeded':True,'inverted':args.inverted,
            'checks':checks,'artifacts':reports,'source_build_differences':source_only_differences,
            'limits':'Controlled straight-segment RAM-seeded cases; not full gameplay, audio or hardware timing validation.'}
    (ROOT/'src/mspac-is-back/build'/('ghost-speed-inverted-report.json' if args.inverted else 'ghost-speed-report.json')).write_text(json.dumps(report,indent=2)+'\n')
    for check in checks:
        if not check['passed']:
            print('FAIL '+json.dumps(check))
    print(('PASS' if report['passed'] else 'FAIL')+f" {len(checks)} ghost-speed scenarios across boards "+
          ', '.join(str(level) for level in sorted({c['board'] for c in checks})))
    for check in checks:
        if check.get('stock_patterns') and check['mode']=='normal':
            print(f"  Board {check['board']}: {check['modified_pixels'][0]} pixels / {check['frames']} frames (stock {check['reference_pixels'][0]})")
    return 0 if report['passed'] else 1


if __name__=='__main__':
    raise SystemExit(main())
