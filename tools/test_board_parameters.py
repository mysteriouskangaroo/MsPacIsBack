"""Exact-package all-board difficulty, energizer lifecycle and Elroy preservation."""
from pathlib import Path
import argparse, hashlib, json, subprocess
import project

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text());info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    def check():
        assert v['status']=='passed' and v['packaged'] and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    check();runtime=out/('board-parameters-installed' if args.installed else 'board-parameters');runtime.mkdir(exist_ok=True)
    evidence=runtime/'board-parameters-result.json';evidence.unlink(missing_ok=True)
    command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','1000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/board-parameters.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    r=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=120);(runtime/'mame.log').write_text(r.stdout+r.stderr)
    assert r.returncode==0 and evidence.exists(),r.stdout+r.stderr
    result=json.loads(evidence.read_text());assert result['passed'],result['failures']
    assert len(result['cases'])==1024 and result['decoder_trap_reads']==0
    check();result.update(source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),installed=args.installed,clone_overrides=overrides,limits='Test-only RAM stubs: native difficulty/activation/countdown, all256 boards/both players/normal and hard difficulty; native Elroy masks/thresholds preserved. Movement ratios separately measured by test_ghost_speed.py. Not full gameplay or physical timing.')
    project.write(out/('board-parameters-installed-report.json' if args.installed else 'board-parameters-report.json'),result)
    print('PASS board parameters:1024 cases; all256 boards/both players/both difficulties; exact energizer activation/countdown/expiry and reversal/sound commands; Elroy masks/thresholds retained;16-bit cadence resets; no decoder traps')
if __name__=='__main__':main()
