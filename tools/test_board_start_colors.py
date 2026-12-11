"""Local execution checks of real board-start sprite color handoffs."""
from pathlib import Path
import argparse
import hashlib
import json
import subprocess
import os
import tempfile
import project


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--installed",action="store_true",help="Test the deployed archive and clone overrides in the configured MAME ROM directory")
    parser.add_argument("--rack-skip",action="store_true",help="Advance with the real rack-test DIP instead of seeding completion")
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
    runtime=output/('board-rack-skip' if args.rack_skip else 'board-start-colors')
    runtime.mkdir(parents=True,exist_ok=True)
    evidence=runtime/'board-start-colors-result.json'
    evidence.unlink(missing_ok=True)
    command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig',
             '-rompath',str(archive.parent),'-window','-video','none','-sound','none',
             '-nothrottle','-skip_gameinfo','-seconds_to_run','1100','-autoboot_delay','0',
             '-autoboot_script',str(root/'tests/board-start-colors.lua'),'-cfg_directory','cfg',
             '-nvram_directory','nvram','-state_directory','sta','-snapshot_directory','snap']
    env=dict(os.environ,MSPAC_RACK_SKIP="1" if args.rack_skip else "0")
    with tempfile.TemporaryDirectory(prefix="inputs-",dir=runtime) as settings:
        command[command.index("-cfg_directory")+1]=str(Path(settings)/"cfg")
        run=subprocess.run(command,cwd=runtime,env=env,capture_output=True,text=True,timeout=120)
    (runtime/'mame.log').write_text(run.stdout+run.stderr,encoding='utf-8')
    if run.returncode or not evidence.exists():
        raise ValueError('MAME board-start color test failed: '+run.stdout+run.stderr)
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=digest:
        raise ValueError('Tested archive changed during execution')
    check_override()
    result=json.loads(evidence.read_text())
    result.update(rack_skip=args.rack_skip,installed=args.installed,archive=str(archive),archive_sha256=digest,source_sha256=verification['source_sha256'],clone_overrides=overrides,
                  limits=('Real rack-test DIP transitions;300 active frames observed on board6.' if args.rack_skip else 'Real transitions with dots-eaten seeded after five active frames per board.')+' Observed stack/interrupt samples are bounded evidence, not complete interactive gameplay, audio or physical timing validation.')
    (output/('board-rack-skip'+('-installed'if args.installed else'')+'-report.json' if args.rack_skip else 'board-start-colors-installed-report.json' if args.installed else 'board-start-colors-report.json')).write_text(json.dumps(result,indent=2)+'\n')
    if not result['passed']:
        raise ValueError('Board-start color checks failed: '+str(result['failures'][:8])+f' ({len(result["failures"])} failures total)')
    print('PASS board-start colors:',result['boards'],'real starts, post-intermission handoffs, hardware sprite attributes and HUD glyph confinement')
    return 0


if __name__=='__main__':
    raise SystemExit(main())
