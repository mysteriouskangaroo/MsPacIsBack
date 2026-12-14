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
NEW_TITLE = b'@@@MS%@PAC@IS@BACK[@@'
PREVIOUS_TITLE = b'@@@MS%@PAC@IS@BACK[[['
OLD_STARRING = b'MS@PAC;MAN'
NEW_STARRING = b'MS%@PAC;MAN'


def isolated_title_baseline(current_u7, historical_u7, preserve_starring=False):
    """Keep current music/code; restore only the historical title-screen data."""
    restored = bytearray(current_u7)
    starring=()if preserve_starring else(0x370b,0x370c)
    for cpu in (*range(0x37ff, 0x3814), 0x37fd, 0x3d4d, *starring):
        physical = project.bitswap(cpu-0x3000, (11, 3, 7, 9, 10, 8, 6, 5, 4, 2, 1, 0))
        restored[physical] = historical_u7[physical]
    return bytes(restored)


def assert_title_change(before_u7, after_u7):
    """Isolate U7 so independent later CPU/HUD changes do not widen its allowance."""
    def view(raw):
        chips = {name: bytes(size) for name, _, size in project.CHIPS}
        chips['u7'] = raw
        return project.decode(chips)[1]
    old, new = view(before_u7), view(after_u7)
    assert old[0x37ff:0x3814] == OLD_TITLE and new[0x37ff:0x3814] == NEW_TITLE
    assert old[0x37fd:0x37ff] == bytes.fromhex('6503')
    assert new[0x37fd:0x37ff] == bytes.fromhex('0503')
    assert old[0x3d3c:0x3d55] == b'\x5b\x02\\@MIDWAY@MFG@CO@@@@/\x81/\x80'
    assert new[0x3d3c:0x3d55] == b'\x5b\x02\\@MIDWAY@MFG@COW@@@/\x81/\x80'
    reclaimed=new[0x3d95:0x3da5]!=b'\x6e\x02'+OLD_STARRING+b'/\x89/\x80'
    assert old[0x370b:0x370d]==bytes.fromhex('30b6'if reclaimed else'953d')
    assert new[0x370b:0x370d]==bytes.fromhex('30b6')
    assert old[0x3d95:0x3da5]==new[0x3d95:0x3da5]
    if not reclaimed:assert new[0x3d95:0x3da5]==b'\x6e\x02'+OLD_STARRING+b'/\x89/\x80'
    allowed = {*range(0x37ff, 0x3814), 0x37fd, 0x3d4d, 0x370b, 0x370c}
    assert all(a == b for i, (a, b) in enumerate(zip(old, new)) if i not in allowed)


def assert_attract_raster(before, after, graphics, historical_quotes=False):
    """Allow only exact title/name/manufacturer and the centered challenge pixels."""
    assert before[:2] == after[:2] == (224, 288)
    if before == after:
        return False
    a, b = before[2], after[2]
    # All three numeric HUD fields now use8 zero-suppressed cells. Their exact
    # glyph values are checked by test_high_scores; labels above stay exact here.
    saved_score=json.loads((project.ROOT/'src/mspac-is-back/asm/manifest.json').read_text()).get('high_scores')
    for y in range(288):
        for x in range(224):
            if not ((16 <= x < 200 and 56 <= y < 64) or
                    (saved_score and 8 <= y < 16) or
                    (208 <= x < 216 and 232 <= y < 240) or
                    (80 <= x < 168 and 128 <= y < 136) or
                    (80 <= x < 176 and 184 <= y < 192) or
                    (72 <= x < 184 and 200 <= y < 208)):
                assert a[y][x] == b[y][x], ('Unexpected attract pixel', x, y)
    xoffset = (64, 65, 66, 67, 0, 1, 2, 3)

    def glyph_pixel(glyph, x, y, color, historical=False):
        n = glyph * 128 + (7-x)*8 + xoffset[y]
        data=graphics
        if historical and historical_quotes and glyph==0x26:
            data=graphics[:0x260]+bytes.fromhex('000000000000000000ddee00ddee0000')+graphics[0x270:]
        if historical and glyph==0x27:
            data=graphics[:0x270]+bytes.fromhex('000000000000000000eedd00eedd0000')+graphics[0x280:]
        lit = any((data[(n+p)//8] >> (7-(n+p)%8)) & 1 for p in (0, 4))
        return color if lit else (0, 0, 0)

    if any(a[y][16:200] != b[y][16:200] for y in range(56, 64)):
        # Both retained predecessors are legitimate: the stock title and
        # the previous three-exclamation variation. Accept exact known pixels.
        for rows,candidates in ((a,((OLD_TITLE,16),(PREVIOUS_TITLE,32))), (b,((NEW_TITLE,40),))):
            matches=[]
            for title,origin in candidates:
                valid=True
                for y in range(8):
                    for x in range(16,208):
                        cell,dx=divmod(x-origin,8)
                        glyph=title[cell]if 0<=cell<len(title)else 0x40
                        if rows[56+y][x]!=glyph_pixel(glyph,dx,y,(255,184,81),rows is a):valid=False
                matches.append(valid)
            assert any(matches),'Title raster differs from every exact approved text layout'
    if any(a[y][208:216] != b[y][208:216] for y in range(232, 240)):
        for rows, glyph in ((a, 0x40), (b, 0x57)):
            for y in range(8):
                for x in range(8):
                    assert rows[232+y][208+x] == glyph_pixel(glyph, x, y, (255, 0, 0)), ('Manufacturer W', x, y)
    if any(a[y][80:168] != b[y][80:168] for y in range(128,136)):
        for rows,text in ((a,OLD_STARRING),(b,NEW_STARRING)):
            for y in range(8):
                for x in range(88):
                    cell,dx=divmod(x,8)
                    glyph=text[cell] if cell<len(text) else 0x40
                    assert rows[128+y][80+x]==glyph_pixel(glyph,dx,y,(255,255,0)),('Starring glyph',cell,dx,y)
    for origin,yorigin,text in ((80,184,b'CAN@YOU@BEAT'),(72,200,b'ALL@54@STAGES&')):
        if any(a[y][origin:origin+len(text)*8]!=b[y][origin:origin+len(text)*8] for y in range(yorigin,yorigin+8)):
            for y in range(8):
                for x in range(len(text)*8):
                    assert a[yorigin+y][origin+x]==(0,0,0),('Previous challenge area',x,y)
                    cell,dx=divmod(x,8)
                    assert b[yorigin+y][origin+x]==glyph_pixel(text[cell],dx,y,(222,222,255)),('Challenge glyph',cell,dx,y)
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
        assert hashlib.sha256(archive.read_bytes()).hexdigest() == project.archive_sha256(v,archive)
        for entry in overrides:
            assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest() == entry['sha256']

    check()
    current_u7 = (out/'chips/u7').read_bytes()
    assert (out/'cpu-enabled.bin').read_bytes()[0xb630:0xb641]==b'\x6e\x02'+NEW_STARRING+b'/\x89/\x80'
    # Assert the exact starring record above; compare U7 text changes in
    # isolation below so unrelated instruction-layout edits remain independent.
    # HSS reuses the replaced LOW3D95 record. Keep its code and the live
    # B630 starring record/pointer in both isolated packages; B630's exact
    # desired text is independently asserted above. Restore main title only.
    hss=json.loads((out.parent/'asm/manifest.json').read_text()).get('high_scores',False)
    original_title_u7 = isolated_title_baseline(current_u7, (baseline/'chips/u7').read_bytes(),hss)
    assert_title_change(original_title_u7, current_u7)
    runtime = out / ('attract-title-installed' if args.installed else 'attract-title')
    graphics = (out/'assets/5e').read_bytes()
    # Hold current source-built chips/assets AND U7 music/code fixed; restore
    # ONLY historical title-screen data. Historical HUD/music may differ.
    baseline_rompath = runtime/'baseline-roms'
    baseline_rompath.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(baseline_rompath/'mspacmnf.zip', 'w', zipfile.ZIP_DEFLATED) as z:
        for name, _, _ in project.CHIPS:
            z.writestr('pacfast.6f' if name=='pacman.6f' else name,
                       original_title_u7 if name=='u7' else (out/'chips'/name).read_bytes())
        for name, _ in project.ASSETS:
            data=(out/'assets'/name).read_bytes()
            if name=='5e':
                # Historical title alone uses both retired quote glyphs. Restore
                # their actual source-built pixels for the reference package.
                historical=(baseline/'assets/5e').read_bytes()
                data=data[:0x270]+historical[0x270:0x280]+data[0x280:]
            z.writestr(name,data)
    for name, rompath in (('baseline', baseline_rompath), ('modified', archive.parent)):
        where = runtime/name
        where.mkdir(parents=True, exist_ok=True)
        evidence = where/'attract-glyph-audit.json'
        evidence.unlink(missing_ok=True)
        command = [str(project.resolve(project.config()['mame'])), project.driver_for_rompath(rompath),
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
    # The extra native glyph changes Z80 R before the randomized demo. Compare
    # exact first-introduction/sheet pixels; subsequent demo routes can differ.
    for frame in range(1000, 2501, 500):
        name = f'attract-{frame}.png'
        changed += assert_attract_raster(png(runtime/'baseline/snap'/name),
                                         png(runtime/'modified/snap'/name), graphics)
    assert changed > 0, 'Replacement title never rendered'
    check()
    report = dict(passed=True, installed=args.installed, source_sha256=v['source_sha256'],
                  archive=str(archive), archive_sha256=project.archive_sha256(v,archive), clone_overrides=overrides,
                  text='MS. PAC IS BACK!', title_cell_bounds=[64, 191], marquee_center_x=128,
                  manufacturer='MIDWAY MFG COW', starring='MS. PAC-MAN', changed_chips=['u7','pacman.6j'], exact_raster_samples=4,
                  title_samples=changed, unseeded_attract_frames=10000,
                  limits='Native attract raster and source-built byte comparison; audio disabled; not physical-board or full gameplay validation.')
    project.write(out/('attract-title-installed-report.json' if args.installed else 'attract-title-report.json'), report)
    print('PASS attract title: centered at x128, MIDWAY MFG COW, yellow MS. PAC-MAN;4 exact first-cycle rasters outside requested text,10000 unseeded frames; isolated U7 text-data comparison')


if __name__ == '__main__':
    main()
