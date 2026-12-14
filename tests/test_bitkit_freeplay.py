"""Build both coinage variants using source only, with no supplied ROMs."""
import json
from pathlib import Path
import shutil
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import project
import bitkit_freeplay


class BitKitSourceTests(unittest.TestCase):
    def test_freeplay_variant_preserves_other_program_bytes_and_startup_checks(self):
        assembler=project.resolve(project.config()['assembler'])
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            asm=root/'src/mspac-is-back/asm'
            shutil.copytree(ROOT/'src/mspac-is-back/asm',asm)
            reference=root/'docs/references/mame'
            reference.mkdir(parents=True)
            shutil.copyfile(ROOT/'docs/references/mame/pacman.cpp',reference/'pacman.cpp')
            (root/'project.json').write_text(json.dumps({'assembler':str(assembler),'rom_inputs':'absent/roms'}))
            with patch.object(project,'ROOT',root):
                project.build(SimpleNamespace(tree='mspac-is-back',assembler=None,skip_packaging=True))
                build=root/'src/mspac-is-back/build'
                chips={name:(build/'chips'/name).read_bytes() for name,_,_ in project.CHIPS}
                original=chips['pacman.6h']
                chips['pacman.6h'],report=bitkit_freeplay.assemble(asm,root/'bitkit',original)
                self.assertEqual(report['changed_offsets'],[0x6d4,0x6d5,0xffe,0xfff])
                self.assertEqual(report['passes'],2)
                disabled,enabled=project.decode(chips)
                project.structural(chips,disabled,enabled)
                for bank in (disabled,enabled):
                    self.assertEqual(bank[0x26d0:0x26d6],bytes.fromhex('3a805047af00'))
                self.assertEqual((build/'chips/pacman.6h').read_bytes(),original)
                self.assertFalse((root/'absent').exists())

if __name__=='__main__':unittest.main()
