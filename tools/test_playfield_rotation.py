"""Local execution checks of maze selection and dependent game routines."""
from pathlib import Path
import argparse
import hashlib
import json
import subprocess
import project


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--installed",action="store_true",help="Test the deployed archive and clone overrides in the configured MAME ROM directory")
    args=parser.parse_args()
    root=project.ROOT
    output=root/'src/mspac-is-back/build'
    verification=json.loads((output/'verification.json').read_text())
    archive=Path(verification['deployment']['archive'] if args.installed else verification['archive'])
    digest=hashlib.sha256(archive.read_bytes()).hexdigest()
    if verification['status']!='passed' or digest!=project.archive_sha256(verification,archive):
        raise ValueError('Rebuild the variation before testing its archive')
    if project.source_digest(root/'src/mspac-is-back/asm')!=verification['source_sha256']:
        raise ValueError('Source changed since build')
    overrides=project.runtime_overrides(verification['deployment'] if args.installed else verification)
    def check_override():
        for override in overrides:
            path=Path(override['path'])
            if not path.is_file() or hashlib.sha256(path.read_bytes()).hexdigest()!=override['sha256']:
                raise ValueError('Required clone chip is missing or changed: '+str(path))
    check_override()
    runtime=output/'playfield-rotation'
    runtime.mkdir(parents=True,exist_ok=True)
    evidence=runtime/'playfield-rotation-result.json'
    evidence.unlink(missing_ok=True)
    command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig',
             '-rompath',str(archive.parent),'-window','-video','none','-sound','none',
             '-nothrottle','-skip_gameinfo','-seconds_to_run','300','-autoboot_delay','0',
             '-autoboot_script',str(root/'tests/playfield-rotation.lua'),'-cfg_directory','cfg',
             '-nvram_directory','nvram','-state_directory','sta','-snapshot_directory','snap']
    run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=90)
    (runtime/'mame.log').write_text(run.stdout+run.stderr,encoding='utf-8')
    if run.returncode or not evidence.exists():
        raise ValueError('MAME rotation test failed: '+run.stdout+run.stderr)
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=digest:
        raise ValueError('Tested archive changed during execution')
    check_override()
    result=json.loads(evidence.read_text())
    result.update(installed=args.installed,archive=str(archive),archive_sha256=digest,source_sha256=verification['source_sha256'],clone_overrides=overrides,
                  limits='RAM-call-stub execution cases; not interactive gameplay, audio or board timing validation.')
    (output/('playfield-rotation-installed-report.json' if args.installed else 'playfield-rotation-report.json')).write_text(json.dumps(result,indent=2)+'\n')
    if not result['passed']:
        raise ValueError('Rotation checks failed: '+str(result['failures'][:8])+f' ({len(result["failures"])} failures total)')
    print('PASS playfield rotation: phase, address mapping, controls, HUD and sprites')
    return 0


if __name__=='__main__':
    raise SystemExit(main())
