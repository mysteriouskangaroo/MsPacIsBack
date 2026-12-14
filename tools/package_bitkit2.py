"""Export the validated variation as a flat mspacman or mspacmnf ZIP.

This separate BitKit2 export does not replace the full merged MAME archive.
CPU bytes come exclusively from the source build, including the fast 6F.
"""
from pathlib import Path
import argparse
from datetime import datetime, timezone
import hashlib
import json
import shutil
import subprocess
import tempfile
import zipfile

import project
import bitkit_freeplay


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def deploy_freeplay(archive):
    """Keep a recoverable previous export before atomically replacing it."""
    destination=project.resolve(project.config()['deployment']['rom_directory'])/'mspacman-bitkit2.zip'
    if destination.exists() and sha(destination) != sha(archive):
        backup = project.ROOT/'build/deployment-backup/bitkit2'
        backup.mkdir(parents=True, exist_ok=True)
        previous = backup/('mspacman-bitkit2-' + datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%f') + '.zip')
        shutil.copyfile(destination, previous)
        if sha(previous) != sha(destination):raise ValueError('BitKit2 backup verification failed')
    temporary = destination.with_suffix('.zip.deploying')
    try:
        shutil.copyfile(archive, temporary)
        if sha(temporary) != sha(archive):raise ValueError('BitKit2 copy verification failed')
        temporary.replace(destination)
    finally:
        temporary.unlink(missing_ok=True)
    return dict(archive=str(destination), archive_sha256=sha(destination))


def check_mame(archive, output, build, driver):
    runtime = output / 'mame-check' / driver
    runtime.mkdir(parents=True, exist_ok=True)
    script = runtime / 'check.lua'
    smoke = (project.ROOT / 'tests/mame-smoke.lua').as_posix()
    script.write_text('dofile(' + json.dumps(smoke) + ')\n' + r'''
local frames = 0
local function dump(region, ranges, filename)
    local f = assert(io.open(filename, 'wb'))
    for _, range in ipairs(ranges) do
        for a = range[1], range[2] do f:write(string.char(region:read_u8(a))) end
    end
    f:close()
end
emu.register_frame_done(function()
    frames = frames + 1
    if frames == 1 then
        local r = manager.machine.memory.regions
        dump(r[':maincpu'], {{0x10000,0x13fff},{0x18000,0x1bfff}}, 'loaded-cpu.bin')
        dump(r[':gfx1'], {{0,8191}}, 'loaded-graphics.bin')
        dump(r[':proms'], {{0,287}}, 'loaded-colors.bin')
        dump(r[':namco'], {{0,511}}, 'loaded-sound.bin')
    end
end, 'frame')
''', encoding='utf-8')
    for name in ('smoke-result.json', 'loaded-cpu.bin', 'loaded-graphics.bin', 'loaded-colors.bin', 'loaded-sound.bin'):
        (runtime / name).unlink(missing_ok=True)
    with tempfile.TemporaryDirectory(prefix='isolated-', dir=runtime) as directory:
        where = Path(directory)
        roms = where / 'roms'
        roms.mkdir()
        shutil.copyfile(archive, roms / archive.name)
        command = [str(project.resolve(project.config()['mame'])), driver,
                   '-noreadconfig', '-rompath', str(roms), '-video', 'none',
                   '-sound', 'none', '-nothrottle', '-skip_gameinfo',
                   '-seconds_to_run', '25', '-autoboot_delay', '0',
                   '-autoboot_script', str(script), '-cfg_directory', str(where / 'cfg'),
                   '-nvram_directory', str(where / 'nvram')]
        run = subprocess.run(command, cwd=runtime, capture_output=True, text=True, timeout=60)
    (runtime / 'mame.log').write_text(run.stdout + run.stderr)
    if run.returncode or not (runtime / 'smoke-result.json').exists():
        raise ValueError('Flat ZIP MAME test failed; see ' + str(runtime / 'mame.log'))
    result = json.loads((runtime / 'smoke-result.json').read_text())
    enabled = (build / 'cpu-enabled.bin').read_bytes()
    for name, expected in (
        ('cpu', enabled[:0x4000] + enabled[0x8000:0xc000]),
        ('graphics', (build / 'assets/5e').read_bytes() + (build / 'assets/5f').read_bytes()),
        ('colors', (build / 'assets/82s123.7f').read_bytes() + (build / 'assets/82s126.4a').read_bytes()),
        ('sound', (build / 'assets/82s126.1m').read_bytes() + (build / 'assets/82s126.3m').read_bytes()),
    ):
        result['checks']['exact_loaded_' + name] = (runtime / f'loaded-{name}.bin').read_bytes() == expected
    result['passed'] = result['passed'] and all(result['checks'].values())
    if not result['passed']:
        raise ValueError('Flat ZIP runtime mismatch: ' + str(result['checks']))
    result['limits'] = 'Exact flat ZIP in isolation; startup/attract/coin/start and loaded bytes in MAME only. BitKit2 hardware has not been tested.'
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--set', choices=('mspacman', 'mspacmnf'), default='mspacman',
                        help='ZIP/file naming: mspacman uses pacman.6f; mspacmnf uses pacfast.6f (identical custom fast bytes)')
    parser.add_argument('--test-mame', action='store_true', help='Test this exact ZIP alone using the stock mspacman file names')
    parser.add_argument('--free-play', action='store_true', help='Source-build a free-play-only mspacman-bitkit2.zip; always tests it in MAME')
    parser.add_argument('--deploy', action='store_true', help='Copy the tested free-play ZIP beside mspacman.zip in the configured ROM directory')
    args = parser.parse_args()
    if args.deploy and not args.free_play:
        parser.error('--deploy requires --free-play')
    if args.free_play and args.set != 'mspacman':
        parser.error('--free-play uses the standard mspacman member names')
    build = project.ROOT / 'src/mspac-is-back/build'
    verification = json.loads((build / 'verification.json').read_text())
    if not (verification['status'] == 'passed' and verification.get('stock_color_proms_preserved') and verification.get('startup_smoke_validated')):
        raise ValueError('Run build.ps1 successfully before exporting')
    if verification['source_sha256'] != project.source_digest(project.ROOT / 'src/mspac-is-back/asm'):
        raise ValueError('Source changed since the validated build; rebuild first')
    if sha(Path(verification['archive'])) != verification['archive_sha256']:
        raise ValueError('Validated merged archive changed')
    output = project.ROOT / 'build/bitkit2'
    output.mkdir(parents=True, exist_ok=True)
    files = {name: (build / 'chips' / name, size) for name, _, size in project.CHIPS}
    files.update({name: (build / 'assets' / name, size) for name, size in project.ASSETS})
    # List names only; never read original CPU ROMs to make the export.
    original = project.archive_entries(project.resolve(project.config()['deployment']['template']), output, 'original-names.log')
    if set(files) != {name for name in original if '/' not in name} or len(files) != 13:
        raise ValueError('Export names must match the thirteen original root ROM names')
    fast_name = 'pacfast.6f' if args.set == 'mspacmnf' else 'pacman.6f'
    if args.set == 'mspacmnf':
        files[fast_name] = files.pop('pacman.6f')
    # Verify the complete standalone file list against the pinned MAME set
    # definition. Clone merge attributes do not remove required shared files.
    driver_source = (project.ROOT / 'docs/references/mame/pacman.cpp').read_text(encoding='utf-8-sig')
    import re
    section = driver_source.split(f'ROM_START( {args.set} )', 1)[1].split('ROM_END', 1)[0]
    required = re.findall(r'ROM_LOAD\(\s*"([^"]+)"', section)
    if len(required) != 13 or set(required) != set(files):
        raise ValueError('ZIP names differ from the selected MAME set definition')
    inputs = project.resolve(project.config()['rom_inputs'])
    data = {}
    for name, (path, size) in files.items():
        data[name] = path.read_bytes()
        if len(data[name]) != size:
            raise ValueError('Incorrect chip size: ' + name)
    variant = None
    if args.free_play:
        data['pacman.6h'], variant = bitkit_freeplay.assemble(
            project.ROOT/'src/mspac-is-back/asm', output/'freeplay-build', data['pacman.6h'])
        chips = {name: data[name] for name, _, _ in project.CHIPS}
        disabled, enabled = project.decode(chips)
        variant['structural_checks'] = project.structural(chips, disabled, enabled)
    for name in ('82s123.7f', '82s126.4a', '82s126.1m', '82s126.3m'):
        if data[name] != (inputs / name).read_bytes():
            raise ValueError('Original color/sound PROM changed: ' + name)
    export_name = 'mspacman-bitkit2' if args.free_play else args.set
    archive = output / (export_name + '.zip')
    temporary = output / (export_name + '.packaging.zip')
    with zipfile.ZipFile(temporary, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as package:
        for name, value in sorted(data.items()):
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            package.writestr(info, value)
    with zipfile.ZipFile(temporary) as package:
        if package.testzip() is not None or len(package.infolist()) != 13 or set(package.namelist()) != set(files):
            raise ValueError('Flat ZIP structure or CRC validation failed')
        for item in package.infolist():
            if item.is_dir() or '/' in item.filename or '\\' in item.filename or package.read(item) != data[item.filename]:
                raise ValueError('Unexpected ZIP path or bytes: ' + item.filename)
    forced_tests = bitkit_freeplay.check_archive(temporary, output, chips, data) if args.free_play else None
    temporary.replace(archive)
    digest = sha(archive)
    report = dict(passed=True, created_utc=project.now(), version=(project.ROOT / 'VERSION').read_text().strip(),
                  archive=str(archive), archive_sha256=digest, source_sha256=verification['source_sha256'],
                  set_name=args.set, layout='13 root ROM files, selected MAME set names, no subfolders',
                  members={name: dict(size=len(value), sha256=hashlib.sha256(value).hexdigest()) for name, value in sorted(data.items())},
                  fast_6f_name=fast_name, original_color_and_sound_proms_preserved=True,
                  bitkit2_hardware_validated=False)
    if args.free_play:
        report.update(free_play_only=True, assembly=variant, mame=forced_tests,
                      upload_name='mspacman.zip', changed_from_standard=['pacman.6h'])
    elif args.test_mame:
        report['mame'] = check_mame(archive, output, build, args.set)
    if sha(archive) != digest:
        raise ValueError('Flat ZIP changed during validation')
    if args.deploy:
        report['deployment']=deploy_freeplay(archive)
    project.write(output / ('verification-' + export_name + '.json'), report)
    print('PASS flat BitKit2 export: ' + str(archive) + ' (13 selected-set ROM names; no subfolders)')


if __name__ == '__main__':
    main()
