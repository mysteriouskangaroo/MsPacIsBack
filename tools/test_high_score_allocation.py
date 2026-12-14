"""Audit proposed HSS storage against the retained, source-built predecessor."""
import argparse, collections, concurrent.futures, hashlib, json, os, shutil, subprocess, tempfile
import project

BASE=project.ROOT/'src/mspac-is-back/build/high-score-baseline'
OUT=BASE.parent/'high-score-allocation-v9'

def snapshot():
    b=BASE.parent
    v=json.loads((b/'verification.json').read_text())
    assert v['status']=='passed'
    assert project.source_digest(b.parent/'asm')==v['source_sha256']
    if BASE.exists():
        assert json.loads((BASE/'verification.json').read_text())['source_sha256']==v['source_sha256']
        return
    BASE.mkdir()
    for directory in ('asm',):shutil.copytree(b.parent/directory,BASE/directory)
    for directory in ('chips','assets','mame-roms'):shutil.copytree(b/directory,BASE/directory)
    for name in ('verification.json','cpu-enabled.bin','cpu-disabled.bin'):
        shutil.copy2(b/name,BASE/name)

def verify_existing():
    import high_scores
    r=json.loads((OUT/'report.json').read_text())
    baseline=json.loads((BASE/'verification.json').read_text())
    current=json.loads((BASE.parent/'verification.json').read_text())
    assert r['source_sha256']==baseline['source_sha256']==project.source_digest(BASE/'asm')
    assert r['archive_sha256']==hashlib.sha256((BASE/'mame-roms/mspacman.7z').read_bytes()).hexdigest()
    assert current['source_sha256']==project.source_digest(BASE.parent.parent/'asm')
    classified={}
    for scenario,result in r['results'].items():
        a=result['allocation'];assert a['audit_version']==9
        reads=collections.Counter();writes=collections.Counter()
        for key,count in a['reads'].items():
            addr,pc=(int(x,16)for x in key.split('@'))
            if not any(lo<=addr<hi for lo,hi in high_scores.POOLS):continue
            if 0xb9b7<=addr<0xb9c7:
                reads['replaced in-place current-player continue reset']+=count
                continue
            if pc==0x300b:reads['native startup checksum']+=count
            elif pc==0x2a31:reads['native ROM-data PRNG']+=count
            elif 0x039e<=addr<=0x03a2 and 0x039d<=pc<=0x03a2:reads['retired Pac-Man counter guard']+=count
            else:raise AssertionError(('Live read in claimed HSS island',scenario,key,count))
        for key,count in a['writes'].items():
            addr,pc=(int(x,16)for x in key.split('@'))
            if not(0x4c44<=addr<=0x4c6e or 0x4fd2<=addr<=0x4fdc):continue
            # hybrid-fruit.lua clears4C00..4EFF from the host for each of288
            # isolated tours. PC is merely where the paused CPU was: native
            # AND A2391 on the first setup, test-stub HALT4F0B on later setups.
            # Neither instruction writes RAM. Keep exact scenario/count scope.
            if scenario=='fruit' and 0x4c44<=addr<=0x4c6e and (pc,count)in ((0x2391,1),(0x4f0b,287)):
                writes['host fixture bulk-clear, not native code']+=count
                continue
            assert pc in (9,0x3050,0x30cb),('Live HSS RAM writer',scenario,key,count)
            writes[f'native startup {pc:04X}']+=count
        classified[scenario]=dict(frames=a['frames'],reads=dict(reads),writes=dict(writes))
    old=(BASE/'cpu-enabled.bin').read_bytes();new=(BASE.parent/'cpu-enabled.bin').read_bytes()
    for name in ('5e','5f'):
        high_scores.verify_graphics((BASE/'assets'/name).read_bytes(),(BASE.parent/'assets'/name).read_bytes(),name)
    for scenario,result in r['results'].items():
        writers={k:n for k,n in result['allocation']['glyph_writes'].items()if k.startswith('85@')and k.split('@')[1]!='3050'}
        assert not writers,('Arrow glyph has existing rendering writers',scenario,writers)
    for lo,hi in ((0x3b30,0x3ce0),(0xbb80,0xbb90),(0xbba0,0xbbb0),(0x15b4,0x15e6),
                  (0x3d00,0x3d34),(0x3d3c,0x3d55),(0x3d67,0x3d76),(0x3d86,0x3d95),(0x3ed0,0x3f7f)):
        assert old[lo:hi]==new[lo:hi],('Preserve live sound/cabinet art',hex(lo))
    project.write(BASE.parent/'high-score-allocation-verified.json',dict(passed=True,
        source_sha256=current['source_sha256'],baseline_source_sha256=baseline['source_sha256'],
        baseline_archive_sha256=r['archive_sha256'],reserved_bytes=sum(hi-lo for lo,hi in high_scores.POOLS),
        classified=classified,arrow_glyph=0x85,arrow_rendering_writes=0,limits='Bounded source-built predecessor read/write/glyph audit plus static gate/bank proof. Not every execution path or physical adapter/timing validation.'))
    print('PASS HSS allocation: cold boot/54 boards/6 scenes/288 fruit tours/service; only classified predecessor accesses; active sounds/cocktail art exact')

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--verify-existing',action='store_true');args=p.parse_args()
    if args.verify_existing:verify_existing();return
    if not BASE.exists():snapshot()
    v=json.loads((BASE/'verification.json').read_text())
    archive=BASE/'mame-roms/mspacman.7z'
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
    def run(scenario):
        where=OUT/scenario;where.mkdir(parents=True,exist_ok=True)
        with tempfile.TemporaryDirectory(prefix='cfg-',dir=where)as cfg:
            cmd=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','20000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/high-score-allocation.lua'),'-cfg_directory',cfg,'-nvram_directory',str(where/'nvram')]
            p=subprocess.run(cmd,cwd=where,capture_output=True,text=True,timeout=1200,env=dict(os.environ,MSPAC_PROJECT_ROOT=str(project.ROOT),MSPAC_CONTINUE_AUDIT=scenario,MSPAC_HELP_ACTION='service-hold',MSPAC_RACK_SKIP='0'))
        (where/'mame.log').write_text(p.stdout+p.stderr)
        assert p.returncode==0,p.stdout+p.stderr
        r=json.loads((where/'high-score-allocation.json').read_text())
        name={'boards':'board-start-colors','fruit':'hybrid-fruit','service':'attract-instructions'}[scenario]
        flow=json.loads((where/(name+'-result.json')).read_text())
        assert flow.get('passed',not flow.get('failures')),flow
        print(scenario,r['frames'],'frames;',len(r['reads']),'read sites;',len(r['writes']),'RAM write sites',flush=True)
        return scenario,dict(allocation=r,flow=flow)
    with concurrent.futures.ThreadPoolExecutor(max_workers=3)as pool:results=dict(pool.map(run,('boards','fruit','service')))
    project.write(OUT/'report.json',dict(source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],results=results,limits='Candidate discovery audit, not an assertion that every candidate is free. Classify reads and writes before allocation.'))
    verify_existing()

if __name__=='__main__':main()
