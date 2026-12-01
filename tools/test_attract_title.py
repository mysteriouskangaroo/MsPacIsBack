"""Exact-package native-font attract title and unchanged surrounding raster."""
from pathlib import Path
import argparse
import hashlib
import json
import subprocess
import zipfile
import project
from test_hud_border import png

OLD_TITLE = b"@@@@@@@@&MS@PAC;MAN'@"
NEW_TITLE = b'@@@MS%@PAC@IS@BACK[[['


def assert_title_change(before_u7, after_u7):
    """Isolate U7 so independent later CPU/HUD changes do not widen its allowance."""
    def view(raw):
        chips = {name: bytes(size) for name, _, size in project.CHIPS}
        chips['u7'] = raw
        return project.decode(chips)[1]
    old, new = view(before_u7), view(after_u7)
    assert old[0x37ff:0x3814] == OLD_TITLE and new[0x37ff:0x3814] == NEW_TITLE
    assert old[:0x37ff] == new[:0x37ff] and old[0x3814:] == new[0x3814:]


def assert_attract_raster(before, after, graphics):
    """Accept only the exact old -> new title pixels; retain every other pixel."""
    assert before[:2] == after[:2] == (224, 288)
    if before == after:
        return False
    a, b = before[2], after[2]
    for y in range(288):
        for x in range(224):
            if not (16 <= x < 184 and 56 <= y < 64):
                assert a[y][x] == b[y][x], ('Unexpected attract pixel', x, y)
    xoffset = (64, 65, 66, 67, 0, 1, 2, 3)
    for rows, title in ((a, OLD_TITLE), (b, NEW_TITLE)):
        for cell, glyph in enumerate(title):
            for y in range(8):
                for x in range(8):
                    n = glyph * 128 + (7-x)*8 + xoffset[y]
                    lit = any((graphics[(n+p)//8] >> (7-(n+p)%8)) & 1 for p in (0, 4))
                    expected = (255, 184, 81) if lit else (0, 0, 0)
                    assert rows[56+y][16+cell*8+x] == expected, ('Title glyph', cell, x, y)
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--installed', action='store_true')
    args = parser.parse_args()
    out = project.ROOT / 'src/mspac-is-back/build'
    baseline = out / 'attract-title-baseline'
    v = json.loads((out/'verification.json').read_text())
    info = v['deployment'] if args.installed else v
    archive = Path(info['archive'])
    overrides = project.runtime_overrides(info)
    assert v['status'] == 'passed' and v['packaged']
    assert project.source_digest(project.ROOT/'src/mspac-is-back/asm') == v['source_sha256']

    def check():
        assert hashlib.sha256(archive.read_bytes()).hexdigest() == v['archive_sha256']
        for entry in overrides:
            assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest() == entry['sha256']

    check()
    original_title_u7 = (baseline/'chips/u7').read_bytes()
    assert_title_change(original_title_u7, (out/'chips/u7').read_bytes())
    runtime = out / ('attract-title-installed' if args.installed else 'attract-title')
    graphics = (out/'assets/5e').read_bytes()
    # Hold every current source-built chip/asset fixed and change ONLY U7 title.
    # The immutable historical baseline predates independent HUD layout changes.
    baseline_rompath = runtime/'baseline-roms'
    baseline_rompath.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(baseline_rompath/'mspacmnf.zip', 'w', zipfile.ZIP_DEFLATED) as z:
        for name, _, _ in project.CHIPS:
            z.writestr('pacfast.6f' if name=='pacman.6f' else name,
                       original_title_u7 if name=='u7' else (out/'chips'/name).read_bytes())
        for name, _ in project.ASSETS:
            z.writestr(name, (out/'assets'/name).read_bytes())
    for name, rompath in (('baseline', baseline_rompath), ('modified', archive.parent)):
        where = runtime/name
        where.mkdir(parents=True, exist_ok=True)
        evidence = where/'attract-glyph-audit.json'
        evidence.unlink(missing_ok=True)
        command = [str(project.resolve(project.config()['mame'])), 'mspacmnf',
                   '-noreadconfig', '-rompath', str(rompath), '-window', '-video', 'none',
                   '-sound', 'none', '-nothrottle', '-skip_gameinfo', '-seconds_to_run', '180',
                   '-autoboot_delay', '0', '-autoboot_script', str(project.ROOT/'tests/hud-meter-attract.lua'),
                   '-cfg_directory', 'cfg', '-nvram_directory', 'nvram', '-snapshot_directory', 'snap']
        result = subprocess.run(command, cwd=where, capture_output=True, text=True, timeout=90)
        (where/'mame.log').write_text(result.stdout+result.stderr)
        assert result.returncode == 0, result.stdout+result.stderr
        audit = json.loads(evidence.read_text())
        assert audit['frames'] == 10000 and audit['unsafe_writes'] == 0
    changed = 0
    for frame in range(1000, 6001, 500):
        name = f'attract-{frame}.png'
        changed += assert_attract_raster(png(runtime/'baseline/snap'/name),
                                         png(runtime/'modified/snap'/name), graphics)
    assert changed > 0, 'Replacement title never rendered'
    check()
    report = dict(passed=True, installed=args.installed, source_sha256=v['source_sha256'],
                  archive=str(archive), archive_sha256=v['archive_sha256'], clone_overrides=overrides,
                  text='MS. PAC IS BACK!!!', changed_chip='u7', exact_raster_samples=11,
                  title_samples=changed, unseeded_attract_frames=10000,
                  limits='Native attract raster and source-built byte comparison; audio disabled; not physical-board or full gameplay validation.')
    project.write(out/('attract-title-installed-report.json' if args.installed else 'attract-title-report.json'), report)
    print('PASS attract title: exact native glyphs, 11 rasters unchanged outside title, 10000 unseeded frames; only U7 title bytes differ in isolated comparison')


if __name__ == '__main__':
    main()
