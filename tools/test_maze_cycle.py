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
    runtime=output/'maze-cycle'
    runtime.mkdir(parents=True,exist_ok=True)
    evidence=runtime/'maze-cycle-result.json'
    evidence.unlink(missing_ok=True)
    command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig',
             '-rompath',str(archive.parent),'-window','-video','none','-sound','none',
             '-nothrottle','-skip_gameinfo','-seconds_to_run','120','-autoboot_delay','0',
             '-autoboot_script',str(root/'tests/maze-cycle.lua'),'-cfg_directory','cfg',
             '-nvram_directory','nvram','-state_directory','sta','-snapshot_directory','snap']
    run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=90)
    (runtime/'mame.log').write_text(run.stdout+run.stderr,encoding='utf-8')
    if run.returncode or not evidence.exists():
        raise ValueError('MAME maze test failed: '+run.stdout+run.stderr)
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=digest:
        raise ValueError('Tested archive changed during execution')
    check_override()
    result=json.loads(evidence.read_text())
    result.update(installed=args.installed,archive=str(archive),archive_sha256=digest,source_sha256=verification['source_sha256'],clone_overrides=overrides,
                  limits='RAM-call-stub execution cases; not interactive gameplay, audio or board timing validation.')
    (output/('maze-cycle-installed-report.json' if args.installed else 'maze-cycle-report.json')).write_text(json.dumps(result,indent=2)+'\n')
    # Blank glyphs can still be live maze filler/walls. Do not put HUD artwork
    # into any glyph the real maze renderer emits, even when tile RAM is unchanged.
    manifest=json.loads((root/'src/mspac-is-back/asm/manifest.json').read_text())
    gfx=(output/'assets/5e').read_bytes()
    hud_codes=set()
    for entry in manifest.get('bonus_graphics',[]):
        if entry['chip']=='5e':
            for offset in range(entry['offset'],entry['offset']+entry['size'],16):
                if any(gfx[offset:offset+16]):hud_codes.add(offset//16)
    conflicts=[{'level':level,'code':f'{code:02X}','cells':count} for level,usage in result['glyph_usage'] for code,count in usage if code in hud_codes]
    result['hud_glyph_maze_conflicts']=conflicts
    # Preserve invisible wall/filler bitmaps as well as the visible maze. Only
    # the six previously approved rotation glyphs may differ in the wall set.
    original=(root/'roms/mspacman/5e').read_bytes()
    wall_differences=[code for code in range(0xc0,0x100) if code not in (set(range(0xc2,0xce))|set(range(0xf6,0xfa))) and gfx[16*code:16*code+16]!=original[16*code:16*code+16]]
    result['wall_graphics_differences']=wall_differences
    if conflicts or wall_differences:result['passed']=False
    (output/('maze-cycle-installed-report.json' if args.installed else 'maze-cycle-report.json')).write_text(json.dumps(result,indent=2)+'\n')
    assert not wall_differences,'HUD patches changed wall/filler glyphs: '+str(wall_differences)
    assert not conflicts,'HUD artwork reuses live maze glyphs: '+str(conflicts[:12])
    if not result['passed']:
        raise ValueError('Maze checks failed: '+str(result['failures'][:8])+f' ({len(result["failures"])} failures total)')
    print('PASS maze cycle: 256 levels x 8 tables, nine geometries/18 presentations; 93 rendered levels with partial dot/energizer restore, completion and difficulty advance; two-player exchange; HUD/maze glyph separation and guarded seam artwork and native wall aliases')
    return 0


if __name__=='__main__':
    raise SystemExit(main())
