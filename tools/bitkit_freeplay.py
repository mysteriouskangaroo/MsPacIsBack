"""Source-only optional 6H assembly and exact-package forced-free-play tests."""
from pathlib import Path
import concurrent.futures
import hashlib
import json
import os
import shutil
import subprocess
import tempfile
import project


def assemble(asm, output, baseline):
    """Reassemble 6H twice; never patch a binary or read supplied CPU ROMs."""
    output.mkdir(parents=True, exist_ok=True)
    source = asm / 'chips/pacman_6h.asm'
    project.check_source_layout(source, 0x2000)
    binary = output / 'pacman.6h'
    binary.unlink(missing_ok=True)
    definitions = {'CHECKSUM_EVEN': 0, 'CHECKSUM_ODD': 0}
    for number in (1, 2):
        command = [str(project.resolve(project.config()['assembler'])), '--nologo', '--syntax=abf',
                   f'--raw={binary}', f'--lst={output/"pacman.6h.lst"}',
                   f'--sym={output/"pacman.6h.sym"}', '-DBITKIT_FREEPLAY=1']
        command += [f'-D{key}={value}' for key, value in definitions.items()]
        result = subprocess.run(command + [str(source)], capture_output=True, text=True)
        project.write(output/f'pass{number}.log', result.stdout + result.stderr)
        if result.returncode:
            raise ValueError('BitKit2 free-play assembly failed: ' + result.stdout + result.stderr)
        data = binary.read_bytes()
        if len(data) != 4096:
            raise ValueError('BitKit2 6H must remain exactly 4096 bytes')
        if number == 1:
            definitions = {key: (-sum(data[lane:-2:2])) & 255
                           for lane, key in enumerate(definitions)}
    if list(data[-2:]) != list(definitions.values()) or any(sum(data[lane::2]) & 255 for lane in (0, 1)):
        raise ValueError('BitKit2 6H listing/checksum mismatch')
    differences = {i for i, (a, b) in enumerate(zip(baseline, data)) if a != b}
    if len(baseline) != 4096 or baseline[0x6d4:0x6d6] != bytes.fromhex('e603') or data[0x6d4:0x6d6] != bytes.fromhex('af00'):
        raise ValueError('Unreviewed Coinage initialization')
    if differences != {0x6d4, 0x6d5, 0xffe, 0xfff}:
        raise ValueError('BitKit2 export changed unrelated 6H bytes')
    report = dict(passed=True, passes=2, size=4096, checksum_definitions=definitions,
                  even_sum=0, odd_sum=0, changed_offsets=sorted(differences),
                  sha256=hashlib.sha256(data).hexdigest(), source_only=True)
    project.write(output/'verification.json', report)
    return data, report


def check_archive(archive, output, chips, assets):
    """Real DIP/input tests; every run loads this standalone ZIP in isolation."""
    enabled = project.decode(chips)[1]
    expected = {'cpu': enabled[:0x4000] + enabled[0x8000:0xc000],
                'graphics': assets['5e'] + assets['5f'],
                'colors': assets['82s123.7f'] + assets['82s126.4a'],
                'sound': assets['82s126.1m'] + assets['82s126.3m']}
    runtime = output/'freeplay-check';runtime.mkdir(parents=True, exist_ok=True)
    wrapper = runtime/'check.lua'
    wrapper.write_text('dofile(' + json.dumps((project.ROOT/'tests/freeplay-attract.lua').as_posix()) + ')\n' + r'''
local loaded_frame=0
emu.register_frame_done(function()
 loaded_frame=loaded_frame+1
 if loaded_frame~=1 then return end
 local regions=manager.machine.memory.regions
 for _,entry in ipairs({{'cpu',':maincpu',{{0x10000,0x13fff},{0x18000,0x1bfff}}},
                        {'graphics',':gfx1',{{0,8191}}},{'colors',':proms',{{0,287}}},
                        {'sound',':namco',{{0,511}}}}) do
  local f=assert(io.open('loaded-'..entry[1]..'.bin','wb'))
  for _,range in ipairs(entry[3]) do
   for address=range[1],range[2] do f:write(string.char(regions[entry[2]]:read_u8(address))) end
  end
  f:close()
 end
end,'frame')
''', encoding='utf-8')
    cases = [('intro', players, coinage, coinage*4, coinage*16, 64 if coinage%2 else 0)
             for coinage in range(4) for players in (1, 2)]
    cases += [(action, players, 1, 8, 0, 64) for action in ('help', 'demo') for players in (1, 2)]
    cases += [('idle', 1, 1, 8, 0, 64)]
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    def run(case):
        action, players, coinage, lives, bonus, difficulty = case
        where = runtime/f'{action}-{players}p-dip{coinage}';where.mkdir(exist_ok=True)
        evidence = where/'freeplay-attract-result.json';evidence.unlink(missing_ok=True)
        for name in expected:(where/f'loaded-{name}.bin').unlink(missing_ok=True)
        with tempfile.TemporaryDirectory(prefix='isolated-', dir=where) as directory:
            isolated=Path(directory);roms=isolated/'roms';roms.mkdir()
            shutil.copyfile(archive, roms/'mspacman.zip')
            command=[str(project.resolve(project.config()['mame'])), 'mspacman', '-noreadconfig',
                     '-rompath', str(roms), '-video', 'none', '-sound', 'none', '-nothrottle',
                     '-skip_gameinfo', '-seconds_to_run', '600', '-autoboot_delay', '0',
                     '-autoboot_script', str(wrapper), '-cfg_directory', str(isolated/'cfg'),
                     '-nvram_directory', str(isolated/'nvram')]
            env=dict(os.environ, MSPAC_FORCE_FREEPLAY='1', MSPAC_FREEPLAY_ACTION=action,
                     MSPAC_FREEPLAY_PLAYERS=str(players), MSPAC_TEST_COINAGE=str(coinage),
                     MSPAC_TEST_LIVES=str(lives), MSPAC_TEST_BONUS=str(bonus),
                     MSPAC_TEST_DIFFICULTY=str(difficulty))
            result=subprocess.run(command, cwd=where, env=env, capture_output=True, text=True, timeout=180)
        project.write(where/'mame.log', result.stdout+result.stderr)
        if result.returncode or not evidence.exists():raise ValueError('BitKit2 test failed: '+str(where))
        record=json.loads(evidence.read_text())
        if not record['passed']:raise ValueError(str(record))
        for name, data in expected.items():
            if (where/f'loaded-{name}.bin').read_bytes()!=data:raise ValueError('MAME loaded wrong '+name)
        record.update(coinage=coinage, lives=lives, bonus=bonus, difficulty=difficulty, exact_loaded_bytes=True)
        print('PASS BitKit2 free play:', action, players, 'players; Coinage DIP', coinage, flush=True)
        return record
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:records=list(pool.map(run, cases))
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=digest:raise ValueError('Tested BitKit2 ZIP changed')
    return dict(passed=True, archive_sha256=digest, cases=records,
                limits='Exact ZIP in isolated MAME; real DIP/coin/start inputs, no RAM injection. BitKit2 hardware remains untested.')
