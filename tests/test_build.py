"""ROM-free tests for failures that could otherwise permit unsafe output."""
import importlib.util
import json
from pathlib import Path
import tempfile
import shutil
from types import SimpleNamespace
import unittest
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('project',ROOT/'tools/project.py')
project=importlib.util.module_from_spec(spec)
spec.loader.exec_module(project)


class SourceValidationTests(unittest.TestCase):
    def manifest(self):
        return json.loads((ROOT/'src/originals/asm/manifest.json').read_text())

    def test_missing_chip_is_rejected(self):
        manifest=self.manifest()
        manifest['chips'].pop()
        with self.assertRaises(ValueError): project.check_layout(manifest)

    def test_duplicate_chip_is_rejected(self):
        manifest=self.manifest()
        manifest['chips'].append(manifest['chips'][0])
        with self.assertRaises(ValueError): project.check_layout(manifest)

    def test_wrong_loader_origin_is_rejected(self):
        manifest=self.manifest()
        manifest['chips'][1]['loader_origin']=0
        with self.assertRaises(ValueError): project.check_layout(manifest)

    def test_source_escape_is_rejected(self):
        manifest=self.manifest()
        manifest['chips'][0]['source']='../../roms/pacman.6e'
        with self.assertRaises(ValueError): project.check_layout(manifest)

    def test_checksum_failure_is_rejected(self):
        # Synthetic chips: no supplied CPU or sound ROMs are read by tests.
        chips={name:bytearray(size) for name,origin,size in project.CHIPS}
        disabled=bytearray(65536)
        enabled=bytearray(65536)
        disabled[:8]=bytes.fromhex('f33e3fed47c30b23')
        for bank in (disabled,enabled): bank[0x301a:0x301c]=bytes.fromhex('2015')
        chips['pacman.6e'][0]=1
        with self.assertRaisesRegex(ValueError,'even/odd'):
            project.structural(chips,disabled,enabled)

    def test_checksum_bypass_is_rejected(self):
        chips={name:bytearray(size) for name,origin,size in project.CHIPS}
        disabled=bytearray(65536)
        enabled=bytearray(65536)
        disabled[:8]=bytes.fromhex('f33e3fed47c30b23')
        with self.assertRaisesRegex(ValueError,'branch 301A'):
            project.structural(chips,disabled,enabled)

    def test_decoder_chip_wiring_and_mirrors(self):
        # Deliberately asymmetric single bits catch permutation direction and
        # the U6 half exchange. Expected positions are calculated from wiring.
        chips={name:bytearray(size) for name,origin,size in project.CHIPS}
        chips['u5'][0x400]=1             # U5 address bit 10 <- decoded bit 8.
        chips['u6'][0x800]=0x10        # U6 high half -> decoded 8800, data bit4 -> bit6.
        chips['u7'][0x800]=0x80        # U7 bit11 unchanged; data bit7 -> bit4.
        chips['pacman.6f'][0x812]=0x55
        chips['pacman.6h'][0x123]=0xa5
        disabled,enabled=project.decode(chips)
        self.assertEqual(enabled[0x8100],0x80)
        self.assertEqual(enabled[0x8800],0x40)
        self.assertEqual(enabled[0x3800],0x10)
        self.assertEqual(enabled[0x9812],0x55)
        self.assertEqual(enabled[0xa123],0xa5)
        self.assertEqual(disabled[0x9812],0x55)


    def test_overlapping_source_origin_is_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            source=Path(directory)/'overlap.asm'
            source.write_text('    ORG $0000\n    DB $00\n    ORG $0000\n    DB $01\n')
            with self.assertRaisesRegex(ValueError,'exactly one ORG'):
                project.check_source_layout(source,0)

    def test_binary_input_is_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            source=Path(directory)/'external.asm'
            source.write_text('    ORG $0000\n    INCBIN "original.rom"\n')
            with self.assertRaisesRegex(ValueError,'binary-input directive'):
                project.check_source_layout(source,0)

    def test_failed_build_removes_stale_package(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            asm=root/'src/originals/asm'
            asm.mkdir(parents=True)
            (asm/'manifest.json').write_text(json.dumps(self.manifest()))
            output=root/'src/originals/build'
            (output/'roms').mkdir(parents=True)
            archive=output/'roms/mspacman.zip'
            archive.write_bytes(b'stale')
            (root/'project.json').write_text(json.dumps({'assembler':'missing.exe'}))
            with patch.object(project,'ROOT',root):
                with self.assertRaisesRegex(ValueError,'Assembler missing'):
                    project.build(SimpleNamespace(tree='originals',assembler=None,skip_packaging=True))
            self.assertFalse(archive.exists())
            self.assertEqual(json.loads((output/'verification.json').read_text())['status'],'failed')

    def test_real_source_build_needs_no_rom_directory(self):
        # Use an isolated source tree with no CPU, graphics or sound inputs.
        # This calls the real installed assembler, not an assembler mock.
        assembler=project.resolve(project.config()['assembler'])
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            shutil.copytree(ROOT/'src/originals/asm',root/'src/originals/asm')
            driver=root/'docs/references/mame/pacman.cpp'
            driver.parent.mkdir(parents=True)
            shutil.copy2(ROOT/'docs/references/mame/pacman.cpp',driver)
            (root/'project.json').write_text(json.dumps({'assembler':str(assembler),'rom_inputs':'absent/roms','merged_deployment':{'tree':'mspac-is-back','template':'absent/mspacman.7z','template_folder':'absent/roms','rom_directory':'absent/installed'}}))
            with patch.object(project,'ROOT',root):
                project.build(SimpleNamespace(tree='originals',assembler=None,skip_packaging=True))
            result=json.loads((root/'src/originals/build/verification.json').read_text())
            self.assertEqual(result['status'],'passed')
            self.assertFalse(result['packaged'])
            self.assertFalse((root/'src/originals/build/roms/mspacman.zip').exists())



    def test_invalid_manifest_removes_stale_package(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            asm=root/'src/mspac-is-back/asm'
            asm.mkdir(parents=True)
            (asm/'manifest.json').write_text('invalid json')
            output=root/'src/mspac-is-back/build'
            (output/'roms').mkdir(parents=True)
            archive=output/'roms/mspacmnf.zip'
            archive.write_bytes(b'stale')
            with patch.object(project,'ROOT',root):
                with self.assertRaises(ValueError):
                    project.build(SimpleNamespace(tree='mspac-is-back',assembler=None,skip_packaging=True))
            self.assertFalse(archive.exists())
            self.assertEqual(json.loads((output/'verification.json').read_text())['status'],'failed')

    def test_variation_two_pass_build_without_rom_inputs(self):
        assembler=project.resolve(project.config()['assembler'])
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            shutil.copytree(ROOT/'src/mspac-is-back/asm',root/'src/mspac-is-back/asm')
            driver=root/'docs/references/mame/pacman.cpp'
            driver.parent.mkdir(parents=True)
            shutil.copy2(ROOT/'docs/references/mame/pacman.cpp',driver)
            (root/'project.json').write_text(json.dumps({'assembler':str(assembler),'rom_inputs':'absent/roms','merged_deployment':{'tree':'mspac-is-back','template':'absent/mspacman.7z','template_folder':'absent/roms','rom_directory':'absent/installed'}}))
            with patch.object(project,'ROOT',root):
                project.build(SimpleNamespace(tree='mspac-is-back',assembler=None,skip_packaging=True))
            output=root/'src/mspac-is-back/build'
            result=json.loads((output/'verification.json').read_text())
            checks=json.loads((output/'pacman.6f.checksum.json').read_text())
            self.assertEqual(checks['passes'],2)
            self.assertEqual((checks['even_sum'],checks['odd_sum']),(0,0))
            self.assertEqual(result['driver'],'mspacmnf')
            self.assertFalse(result['packaged'])
            self.assertFalse((output/'roms/mspacmnf.zip').exists())



    def test_merged_deployment_keeps_first_backup_on_rebuild(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            target=root/'installed'
            target.mkdir()
            installed=target/'mspacman.7z'
            installed.write_bytes(b'first original archive')
            installed.chmod(0o444)
            unrelated=target/'another-game.7z'
            unrelated.write_bytes(b'untouched')
            output=root/'out'
            output.mkdir()
            source=output/'mspacman.7z'
            source.write_bytes(b'first rebuilt archive')
            settings={'rom_directory':str(target)}
            with patch.object(project,'ROOT',root):
                result=project.deploy_merged_archive(source,settings,output)
                backup=Path(result['backup'])
                self.assertEqual(backup.read_bytes(),b'first original archive')
                self.assertEqual(installed.read_bytes(),b'first rebuilt archive')
                source.write_bytes(b'second rebuilt archive')
                project.deploy_merged_archive(source,settings,output)
                self.assertEqual(backup.read_bytes(),b'first original archive')
                self.assertEqual(installed.read_bytes(),b'second rebuilt archive')
            self.assertEqual(unrelated.read_bytes(),b'untouched')

    def test_merged_deployment_refuses_missing_original_backup(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            target=root/'installed'
            target.mkdir()
            installed=target/'mspacman.7z'
            installed.write_bytes(b'original')
            output=root/'out'
            output.mkdir()
            source=output/'mspacman.7z'
            source.write_bytes(b'rebuilt')
            settings={'rom_directory':str(target)}
            with patch.object(project,'ROOT',root):
                result=project.deploy_merged_archive(source,settings,output)
                Path(result['backup']).unlink()
                source.write_bytes(b'later')
                with self.assertRaisesRegex(ValueError,'backup is missing'):
                    project.deploy_merged_archive(source,settings,output)
            self.assertEqual(installed.read_bytes(),b'rebuilt')

    def test_merged_deployment_rejects_shadowing_zip(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            target=root/'installed'
            target.mkdir()
            (target/'mspacman.zip').write_bytes(b'existing zip')
            source=root/'mspacman.7z'
            source.write_bytes(b'rebuilt')
            with patch.object(project,'ROOT',root):
                with self.assertRaisesRegex(ValueError,'would shadow'):
                    project.deploy_merged_archive(source,{'rom_directory':str(target)},root)
            self.assertFalse((target/'mspacman.7z').exists())
            self.assertEqual((target/'mspacman.zip').read_bytes(),b'existing zip')


if __name__=='__main__': unittest.main()
