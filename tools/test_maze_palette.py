"""MAME checks of the five-scheme palette loop and native special colors."""
from pathlib import Path
import argparse,hashlib,json,subprocess
import project
from test_hud_border import png


def expected_palette(board):
    if board<=2:return 0x1d
    if board<=5:return 0x16
    if board<=9:return 0x14
    if board<=13:return 7
    return (0x18,0x1d,0x16,0x14,7)[((board-14)//4)%5]


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--installed',action='store_true');args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build'
    v=json.loads((out/'verification.json').read_text());info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    assert v['status']=='passed' and v['packaged']
    assert project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    def check_files():
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
        for entry in overrides:assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest()==entry['sha256']
    check_files()
    runtime=out/('maze-palette-installed' if args.installed else 'maze-palette');runtime.mkdir(exist_ok=True)
    evidence=runtime/'maze-palette-result.json';evidence.unlink(missing_ok=True)
    cmd=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','120','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/maze-palette.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    run=subprocess.run(cmd,cwd=runtime,capture_output=True,text=True,timeout=90)
    (runtime/'mame.log').write_text(run.stdout+run.stderr)
    assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
    r=json.loads(evidence.read_text());assert r['passed'],r['failures'][:8]
    boards=[c for c in r['cases'] if c['kind']=='board']
    assert [c['board'] for c in boards]==list(range(1,257))
    for c in r['cases']:
        expected=0x1f if c['kind']=='white' else 1 if c['kind']=='logo' else expected_palette(c['board'])
        assert c['palette']==expected,c
    assert len(r['cases'])==268
    combinations={(c['maze'],c['palette'],c['rotated']) for c in boards if c['board']>=14}
    assert combinations=={(m,p,flip) for m in range(1,10) for p in (0x18,0x1d,0x16,0x14,7) for flip in (False,True)}
    def colors(name):
        w,h,rows=png(runtime/'snap'/name);assert (w,h)==(224,288)
        return {rgb for row in rows for rgb in row if rgb!=(0,0,0)}
    native=colors('board-3.png');rgb_cases=[]
    for c in boards:
        if c['palette']==0x16 and c['snapshot']:
            assert colors(c['snapshot'])==native,c
            rgb_cases.append(c['board'])
    assert len(rgb_cases)>=9
    check_files()
    r.update(source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],archive=str(archive),installed=args.installed,clone_overrides=overrides,
             layout_palette_orientation_combinations=len(combinations),native_light_blue_rgb_boards=rgb_cases,
             limits='RAM-seeded calls of source-built routines for256 boards and12 special-color scenarios, complete color RAM/HUD/door checks and rendered RGB sets; not full gameplay or physical hardware timing.')
    (out/('maze-palette-installed-report.json' if args.installed else 'maze-palette-report.json')).write_text(json.dumps(r,indent=2)+'\n')
    print(f'PASS maze palettes:256 boards;{len(combinations)} layout/color/orientation combinations;12 flash/logo/demo cases; native light-blue/yellow RGBs; fixed HUD/door and unchanged player state')

if __name__=='__main__':main()
