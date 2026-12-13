"""Local exact-package continue countdown, coins, credits and per-player resumption."""
import argparse,concurrent.futures,hashlib,json,os,subprocess,tempfile
from pathlib import Path
import project
from stock_prom_test_support import stock_cpu_offsets, stock_asset_offsets, assert_stock_asset
from continue_test_support import continue_offsets
from freeplay_test_support import freeplay_offsets

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');p.add_argument('--quick',action='store_true');p.add_argument('--scenario');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text())
    archive=Path((v['deployment']if args.installed else v)['archive'])
    assert v['packaged']and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
    # Compare only source-built physical images; preserve every unrelated byte,
    # independent U7 diagnostics/Easter egg, graphics and full maze/fruit data.
    base=out/'continue-baseline'
    for name,_,_ in project.CHIPS:
        old=(base/'chips'/name).read_bytes();new=(out/'chips'/name).read_bytes()
        assert len(old)==len(new)
        allowed=continue_offsets(name)|stock_cpu_offsets(name)|freeplay_offsets(name)
        # Separately source-guarded and lifecycle-tested bonus/duration helpers.
        if name=='pacman.6j':allowed.update((*range(0x8bb,0x8dc),*range(0xdf0,0xe1e)))
        assert all(a==b or i in allowed for i,(a,b)in enumerate(zip(old,new))),name
    for old in (base/'assets').rglob('*'):
        if old.is_file():assert_stock_asset(old,out/'assets'/old.relative_to(base/'assets'))
    cases=[('resume',0,0,1),('timeout',0,0,0)]if args.quick else[(action,player,level,credits)for action,player,level,credits in [
        ('resume',0,0,1),('resume',1,7,0x10),('resume',0,9,0x99),('resume',1,17,1),('resume',0,53,1),
        ('timeout',0,0,0),('timeout',1,9,1),('other-player',0,7,0),('held-start',0,0,1),
        ('wrong-start',0,7,1),('wrong-start',1,9,1),('no-credit',0,0,0),('coin-reset',0,9,0),
        ('coin-reset',1,17,0),('two-coins',0,7,0),('freeplay',0,9,0xff),('freeplay',1,17,0xff),
        ('real-death',0,0,1),('real-death',1,9,1),('repeat',0,7,2),('repeat',1,17,2),('both-players',0,0,1),('nonlast',0,0,1),('demo',0,0,0),('service',0,9,0)]]
    if args.scenario:cases=[case for case in cases if case[0]==args.scenario];assert cases
    def run(case,baseline=False):
        action,player,level,credits=case
        where=out/(('continue-native-baseline-installed'if args.installed else'continue-native-baseline')if baseline else'continue-installed'if args.installed else'continue-screen')/f'{action}-p{player+1}-s{level+1}-c{credits}';where.mkdir(parents=True,exist_ok=True)
        evidence=where/'continue-screen-result.json';evidence.unlink(missing_ok=True)
        with tempfile.TemporaryDirectory(prefix='cfg-',dir=where)as cfg:
            tested_archive=out/'continue-baseline/mame-roms/mspacman.7z'if baseline else archive
            cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(tested_archive.parent),'-noreadconfig','-rompath',str(tested_archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','150','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/continue-screen.lua'),'-cfg_directory',cfg,'-nvram_directory','nvram','-snapshot_directory','snap']
            result=subprocess.run(cmd,cwd=where,capture_output=True,text=True,timeout=120,env=dict(os.environ,MSPAC_CONTINUE_ACTION=action,MSPAC_CONTINUE_PLAYER=str(player),MSPAC_CONTINUE_LEVEL=str(level),MSPAC_CONTINUE_CREDITS=str(credits),MSPAC_CONTINUE_BASELINE='1'if baseline else'0'))
        (where/'mame.log').write_text(result.stdout+result.stderr)
        assert result.returncode==0 and evidence.exists(),result.stdout+result.stderr
        r=json.loads(evidence.read_text());assert r['passed'],r
        print('PASS native baseline:'if baseline else'PASS continue:',case,flush=True);return r
    baseline_cases=sorted({('resume',player,level,1)for _,player,level,_ in cases})
    with concurrent.futures.ThreadPoolExecutor(max_workers=3)as pool:
        native=list(pool.map(lambda case:run(case,True),baseline_cases))
        results=list(pool.map(run,cases))
    before={(r['player'],r['level']):r['max_irq_cycles']for r in native}
    for r in results:
        assert r['max_continue_irq_cycles']<50688,r
        assert r['score_resets']==r['resumes'],r
        if r['action']!='both-players':assert r['max_irq_cycles']<=before[r['player'],r['level']]+2048,('native death path grew unexpectedly',r,before)
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
    project.write(out/('continue-installed-report.json'if args.installed else'continue-screen-report.json'),dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),installed=args.installed,cases=results,native_baseline=native,limits='Real coin/start/IRQ/game-over paths with seeded board/final-life/credits. Not complete interactive gameplay or physical I/O/timing validation.'))
if __name__=='__main__':main()
