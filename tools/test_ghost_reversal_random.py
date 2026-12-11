"""Test the packaged board-tier random reversal schedule and real transitions."""
from pathlib import Path
import argparse, hashlib, json, os, subprocess
import project


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--installed',action='store_true');args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text())
    info=v['deployment'] if args.installed else v;archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    assert v['status']=='passed' and v['packaged'] and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    def check():
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    check();runtime=out/('ghost-reversal-random-installed' if args.installed else 'ghost-reversal-random');runtime.mkdir(exist_ok=True)
    def run(script,result,where,board=1):
        where.mkdir(exist_ok=True);evidence=where/result;evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','1200','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests'/script),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        p=subprocess.run(command,cwd=where,capture_output=True,text=True,timeout=120,env=dict(os.environ,MSPAC_RANDOM_BOARD=str(board)))
        (where/'mame.log').write_text(p.stdout+p.stderr)
        assert p.returncode==0 and evidence.exists(),p.stdout+p.stderr
        r=json.loads(evidence.read_text());assert r['passed'],r['failures'][:20]
        return r
    r=run('ghost-reversal-random.lua','ghost-reversal-random-result.json',runtime)
    assert len(r['cases'])==2589 and r['decoder_trap_reads']==0
    def minimum(board):return 1620 if board<=5 else 1140 if board<=9 else 720 if board<=18 else 300
    for n in (1,5,6,9,10,18,19,54,256):
        for player in (0,1):
            cases=[c for c in r['cases'] if c['board']==n and c['mode']==3 and c['state']==3 and c['player']==player and not c['wrap']]
            expected=set(range(minimum(n),minimum(n)+421,60))
            assert {c['first'] for c in cases}=={420},(n,player,'fixed opening')
            assert {d for c in cases for d in c['delays']}==expected,(n,player,'recurring')
    live=[]
    for board in (1,5,6,9,10,18,19,30,53):
        q=run('ghost-blink-gameplay.lua','ghost-blink-gameplay-result.json',runtime/('board-'+str(board)),board)
        assert q['requested_board']==board and q['completed_board']
        assert len(q['life_rounds'])==2
        for life in q['life_rounds']:
            events=life['events'];intervals=life['intervals']
            assert len(events)==len(intervals)==6 and events[0]==life['initial_deadline'] and life['first_warning']==events[0]-96
            assert life['initial_deadline']==420 and life['first_warning']==324 and life['pursuit_start']==240
            assert all(minimum(board)<=d<=minimum(board)+420 and d%60==0 for d in intervals)
            assert events[1:]==intervals[:-1],life
        assert q['first_warning_counter']==q['initial_deadline']-96 and q['decoder_trap_reads']==0 and 0<q['max_irq_cycles']<50688 and q['irq_samples']>=12,q
        live.append(q)
    check();r.update(actual_gameplay=live,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),installed=args.installed,clone_overrides=overrides,
        limits='RAM-seeded source-built loader cases, native frame loop on boards1/5/6/9/10/18/19/30/53 after a seeded completion; not complete gameplay or physical timing.')
    (out/('ghost-reversal-random-installed-report.json' if args.installed else 'ghost-reversal-random-report.json')).write_text(json.dumps(r,indent=2)+'\n')
    print('PASS reversal timing:2589 cases, pursuit240/warning324/reversal420 on both lives,96-tick mixed-speed warning, all tiers/delays/players, six reversals per life on nine boards, death restart and board completion')
if __name__=='__main__':main()
