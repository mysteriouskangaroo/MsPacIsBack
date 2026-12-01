"""Test the packaged later-board random reversal schedule and real transitions."""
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
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    check();runtime=out/('ghost-reversal-random-installed' if args.installed else 'ghost-reversal-random');runtime.mkdir(exist_ok=True)
    def run(script,result,where,board=1):
        where.mkdir(exist_ok=True);evidence=where/result;evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','1200','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests'/script),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        p=subprocess.run(command,cwd=where,capture_output=True,text=True,timeout=120,env=dict(os.environ,MSPAC_RANDOM_BOARD=str(board)))
        (where/'mame.log').write_text(p.stdout+p.stderr)
        assert p.returncode==0 and evidence.exists(),p.stdout+p.stderr
        r=json.loads(evidence.read_text());assert r['passed'],r['failures'][:20]
        return r
    r=run('ghost-reversal-random.lua','ghost-reversal-random-result.json',runtime)
    assert len(r['cases'])==1047 and r['decoder_trap_reads']==0
    for n in (14,30,256):
        for player in (0,1):
            choices={d for c in r['cases'] if c['board']==n and c['mode']==3 and c['state']==3 and c['player']==player for d in c['delays']}
            assert choices==set(range(600,1201,60)),(n,player,choices)
    live=[]
    for board in (14,30):
        q=run('ghost-blink-gameplay.lua','ghost-blink-gameplay-result.json',runtime/('board-'+str(board)),board)
        assert q['requested_board']==board and q['completed_board']
        assert len(q['life_rounds'])==2
        for life in q['life_rounds']:
            events=life['events'];intervals=life['intervals']
            assert len(events)==len(intervals)==6 and events[0]==300 and life['first_warning']==120
            assert all(600<=d<=1200 and d%60==0 for d in intervals)
            assert events[1:]==intervals[:-1],life
        assert q['first_warning_counter']==120 and q['decoder_trap_reads']==0,q
        live.append(q)
    check();r.update(actual_gameplay=live,source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],archive=str(archive),installed=args.installed,clone_overrides=overrides,
        limits='RAM-seeded source-built loader cases, native frame loop on boards14/30 after a seeded completion; not complete gameplay or physical timing.')
    (out/('ghost-reversal-random-installed-report.json' if args.installed else 'ghost-reversal-random-report.json')).write_text(json.dumps(r,indent=2)+'\n')
    print('PASS random reversal:1047 loader/repeated-event cases, all11 delays/both players, counter wrap/pause/eye-warning boundaries, six reversals per life on boards14/30, death restart and board completion')
if __name__=='__main__':main()
