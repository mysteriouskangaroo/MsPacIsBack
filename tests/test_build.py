"""ROM-free tests for failures that could otherwise permit unsafe output."""
import importlib.util
import json
from pathlib import Path
import tempfile
import shutil
from types import SimpleNamespace
import unittest
import zipfile
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('project',ROOT/'tools/project.py')
project=importlib.util.module_from_spec(spec)
spec.loader.exec_module(project)


class SourceValidationTests(unittest.TestCase):
    def test_post_player_contact_guard_rejects_missing_check_or_early_exit(self):
        bank=bytearray(65536)
        bank[0x1044:0x1053]=bytes.fromhex('cd0618cde81f3aa44db7c0cd9a1f00')
        bank[0x1fe8:0x1fee]=bytes.fromhex('cd1d17c38917')
        project.verify_ghost_collision(bank,bank)
        for address in (0x1044,0x1047,0x1048,0x104b,0x104d,0x104e,0x104f,0x1050,0x1fe8,0x1feb):
            bad=bytearray(bank);bad[address]^=1
            with self.subTest(address=hex(address)):
                with self.assertRaises(ValueError):project.verify_ghost_collision(bank,bad)
                with self.assertRaises(ValueError):project.verify_ghost_collision(bad,bank)

    def test_attract_question_guards_retired_quote(self):
        original=bytearray(4096)
        original[0x260:0x270]=bytes.fromhex('000000000000000000ddee00ddee0000')
        changed=project.apply_attract_challenge_graphics(bytes(original),bytes([1])*16)
        self.assertEqual(changed[:0x260],original[:0x260])
        self.assertEqual(changed[0x260:0x270],bytes([1])*16)
        self.assertEqual(changed[0x270:],original[0x270:])
        for source,data in ((bytes(4096),bytes(16)),(bytes(original),bytes(15)),(bytes(4095),bytes(16))):
            with self.assertRaises(ValueError):project.apply_attract_challenge_graphics(source,data)
        manifest=self.manifest();manifest['attract_challenge_graphics']={'source':'../roms/5e','size':16}
        with self.assertRaises(ValueError):project.check_layout(manifest)

    def test_clearing_readout_guards_art_and_slots(self):
        slots=list(project.CLEAR_BONUS_GLYPHS)
        specification={'glyphs':slots,'original_glyphs':['00'*16]*7}
        changed=project.apply_clearing_bonus_graphics(bytes(4096),bytes([1])*112,specification)
        self.assertTrue(all(v==(1 if i//16 in slots else 0)for i,v in enumerate(changed)))
        for altered in ({**specification,'glyphs':slots[:-1]+[0xfd]}, {**specification,'original_glyphs':[]}, {**specification,'original_glyphs':['ff'*16]*7}):
            with self.assertRaises(ValueError):project.apply_clearing_bonus_graphics(bytes(4096),bytes(112),altered)
        manifest=self.manifest();manifest['clearing_bonus_graphics']={'source':'../roms/5e','size':112}
        with self.assertRaises(ValueError):project.check_layout(manifest)

    def test_hybrid_graphics_sources_and_allocations_are_pinned(self):
        manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
        settings=manifest['hybrid_wall_graphics']
        self.assertEqual([item['size']for item in settings],[96,64])
        for key,value in [('source','../roms/5e'),('source','graphics/patch.bin'),('offset',0xfc0),('size',128)]:
            altered=json.loads(json.dumps(manifest));altered['hybrid_wall_graphics'][0][key]=value
            with self.assertRaises(ValueError):project.check_layout(altered)

    def test_centered_hud_guards_tiles_and_source_paths(self):
        slots=list(project.HUD_CENTER_GLYPHS)
        spec={'glyphs':slots,'original_glyphs':['00'*16]*14}
        result=project.apply_centered_hud_graphics(bytes(4096),bytes([1])*224,spec)
        self.assertTrue(all(value==(1 if i//16 in slots else 0) for i,value in enumerate(result)))
        for altered in ({**spec,'glyphs':slots[:-1]+[0xfd]}, {**spec,'original_glyphs':[]}, {**spec,'original_glyphs':['ff'*16]*14}):
            with self.assertRaises(ValueError):project.apply_centered_hud_graphics(bytes(4096),bytes(224),altered)
        for source in ('../roms/5e','graphics/hud.bin'):
            manifest=self.manifest();manifest['centered_hud_graphics']={'source':source,'size':224}
            with self.assertRaises(ValueError):project.check_layout(manifest)

    def test_help_score_graphics_guards_allocations_and_source_paths(self):
        slots=list(range(0x60,0x6e))+list(range(0x70,0x77))
        specification={'glyphs':slots,'original_glyphs':['00'*16]*21}
        result=project.apply_help_score_graphics(bytes(4096),bytes([1])*336,specification)
        assert all(byte==(1 if i//16 in slots else 0) for i,byte in enumerate(result))
        for altered in ({**specification,'glyphs':slots[:-1]+[0xfd]},
                        {**specification,'original_glyphs':[]},
                        {**specification,'original_glyphs':['ff'*16]*21}):
            with self.assertRaises(ValueError):project.apply_help_score_graphics(bytes(4096),bytes(336),altered)
        manifest=self.manifest()
        for source in ('../roms/5e','graphics/scores.bin'):
            manifest['help_score_graphics']={'source':source,'size':336}
            with self.assertRaises(ValueError):project.check_layout(manifest)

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


    def test_u6_source_encoding_round_trips_all_bytes(self):
        # Exercise every byte value at asymmetric addresses and both halves.
        decoded=bytes(((i*73)^(i>>3)^(i>>7))&255 for i in range(0x1000))
        chips={name:bytes(size) for name,_,size in project.CHIPS}
        chips['u6']=project.encode_u6(decoded)
        self.assertEqual(project.decode(chips)[1][0x8800:0x9800],decoded)
        self.assertNotEqual(chips['u6'],decoded)
        with self.assertRaisesRegex(ValueError,'exactly'):
            project.encode_u6(decoded[:-1])

    def test_u5_source_encoding_round_trips_all_bytes(self):
        decoded=bytes(((i*73)^(i>>3)^(i>>7))&255 for i in range(0x800))
        chips={name:bytes(size) for name,_,size in project.CHIPS}
        chips['u5']=project.encode_u5(decoded)
        self.assertEqual(project.decode(chips)[1][0x8000:0x8800],decoded)
        self.assertNotEqual(chips['u5'],decoded)
        with self.assertRaisesRegex(ValueError,'exactly'):
            project.encode_u5(decoded[:-1])

    def test_rotation_graphics_preserve_hud_and_rotate_an_asymmetric_pixel(self):
        graphics=bytearray(4096)
        graphics[0x100]=0xa5 # HUD glyph, outside the wall range.
        for source in project.ROTATED_WALL_SPARES:
            graphics[source*16]=0x80
        patched=project.rotated_wall_graphics(graphics)
        self.assertEqual(patched[0x100],0xa5)
        for target in project.ROTATED_WALL_SPARES.values():
            self.assertEqual(patched[target*16:target*16+16],bytes(15)+bytes([0x10]))
        self.assertEqual(graphics[0xc20:0xc80],bytes(0x60))
        with self.assertRaisesRegex(ValueError,'exactly'):
            project.rotated_wall_graphics(bytes(4095))

    def test_sprite_physical_planes_match_native_eye_and_body_pens(self):
        # MAME lists the high pen plane first. A swapped interpretation renders
        # closed-eye lines in pupil blue instead of the original white outline.
        for byte,pen in ((0x80,2),(0x08,1),(0x88,3)):
            graphics=bytearray(4096);graphics[0x20*64]=byte
            grid=project.sprite_pixels(graphics,0x20)
            self.assertEqual(grid[12][15],pen)
            self.assertEqual(sum(v!=0 for row in grid for v in row),1)

    def test_hud_meter_graphics_guard_live_energizer_and_blank_slots(self):
        data=bytes(range(112));original=bytearray(4096)
        original[0x140:0x150]=bytes(range(16));original[0x150:0x160]=bytes(range(16))
        result=project.apply_hud_meter_graphics(bytes(original),data)
        self.assertEqual(result[0x140:0x150],bytes(range(16)))
        allowed={i for g in project.HUD_METER_GLYPHS for i in range(g*16,g*16+16)}
        self.assertTrue(all(a==b for i,(a,b) in enumerate(zip(original,result)) if i not in allowed))
        original[0x240]=1
        with self.assertRaises(ValueError):project.apply_hud_meter_graphics(bytes(original),data)
        original[0x240]=0;original[0x110]=1
        with self.assertRaises(ValueError):project.apply_hud_meter_graphics(bytes(original),data)
        original[0x110]=0;original[0x150]=99
        with self.assertRaises(ValueError):project.apply_hud_meter_graphics(bytes(original),data)

    def test_hud_meter_graphics_paths_and_allocations_are_pinned(self):
        for source in ('../../roms/5e','/tmp/graphics.asm'):
            manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
            manifest['hud_meter_graphics']['source']=source
            with self.assertRaises(ValueError):project.check_layout(manifest)
        manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
        manifest['hud_meter_graphics']['glyphs'][-1]=0xfd
        with self.assertRaises(ValueError):project.check_layout(manifest)

    def test_ghost_blink_cannot_overlap_other_sprite_or_escape_source_tree(self):
        for source in ('../../roms/5f','graphics/blink.bin'):
            manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
            manifest['ghost_blink_graphics']['source']=source
            with self.assertRaisesRegex(ValueError,'Character source'):
                project.check_layout(manifest)
        manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
        manifest['ghost_blink_graphics']['offset']=0xe00
        with self.assertRaisesRegex(ValueError,'reviewed5F'):
            project.check_layout(manifest)
        with self.assertRaisesRegex(ValueError,'full4096'):
            project.apply_ghost_blink_graphics(bytes(4095),bytes(128))
        graphics=bytearray(4096);graphics[0xe40]=1
        with self.assertRaisesRegex(ValueError,'nonduplicate'):
            project.apply_ghost_blink_graphics(graphics,bytes(128))

    def test_blink_colors_touch_only_four_blank_palettes_and_unused_rgb(self):
        lookup=bytes(256);rgb=bytes(32)
        colored,palette=project.apply_ghost_blink_colors(lookup,rgb,project.GHOST_BLINK_COLORS)
        self.assertEqual(palette[4],0xc2)
        self.assertEqual((palette[8],palette[10]),(0x05,0x95))
        self.assertTrue(all(a==b for i,(a,b)in enumerate(zip(rgb,palette))if i not in (4,8,10)))
        self.assertEqual([colored[p*4:p*4+4] for p in (4,6,8,10)],
                         [bytes((0,5,11,8)),bytes((0,1,11,10)),bytes((0,11,11,13)),bytes((0,4,11,2))])
        changed={p*4+i for p in (4,6,8,10)for i in range(4)}
        self.assertTrue(all(a==b for i,(a,b)in enumerate(zip(lookup,colored))if i not in changed))
        for offset in (16,24,32,40,99):
            bad=bytearray(lookup);bad[offset]=4 if offset==99 else 1
            with self.subTest(offset=offset),self.assertRaises(ValueError):
                project.apply_ghost_blink_colors(bad,rgb,project.GHOST_BLINK_COLORS)
        for index in (4,8,10):
            with self.subTest(index=index),self.assertRaises(ValueError):
                project.apply_ghost_blink_colors(lookup,rgb[:index]+b'\x01'+rgb[index+1:],project.GHOST_BLINK_COLORS)
            bad=bytearray(lookup);bad[99]=index
            with self.subTest(index=index),self.assertRaises(ValueError):
                project.apply_ghost_blink_colors(bad,rgb,project.GHOST_BLINK_COLORS)

    def test_blink_color_source_and_allocation_are_pinned(self):
        for source in ('../../roms/82s123.7f','graphics/colors.bin'):
            manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
            manifest['ghost_blink_colors']={'source':source,'size':19,'palettes':[4,6,8,10],'rgb_indices':[4,8,10]}
            with self.assertRaises(ValueError):project.check_layout(manifest)
        for key,value in (('palettes',[1,3,5,7]),('rgb_indices',[0,8,10]),('size',18)):
            manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
            manifest['ghost_blink_colors']={'source':'graphics/ghost-blink-colors.asm','size':19,'palettes':[4,6,8,10],'rgb_indices':[4,8,10]};manifest['ghost_blink_colors'][key]=value
            with self.subTest(key=key),self.assertRaises(ValueError):project.check_layout(manifest)

    def test_character_patch_stays_inside_exact_blank_glyph_slots(self):
        graphics=bytearray(4096)
        graphics[0x150]=0xa5
        graphics[0x190]=0x5a
        data=bytes(range(48))
        patched=project.apply_character_patch(graphics,data,0x160)
        self.assertEqual(patched[:0x160],graphics[:0x160])
        self.assertEqual(patched[0x160:0x190],data)
        self.assertEqual(patched[0x190:],graphics[0x190:])
        self.assertEqual(graphics[0x160:0x190],bytes(48))
        for bad_offset,bad_data in ((0x161,data),(4096,data),(-16,data),(0x160,bytes(15))):
            with self.assertRaisesRegex(ValueError,'whole glyphs'):
                project.apply_character_patch(graphics,bad_data,bad_offset)

    def test_character_patch_refuses_nonblank_supplied_artwork(self):
        graphics=bytearray(4096)
        graphics[0x160]=0x80
        with self.assertRaisesRegex(ValueError,'nonblank'):
            project.apply_character_patch(graphics,bytes(48),0x160)

    def test_surprise_palette_changes_only_blank_reserved_entries(self):
        original=bytearray((i*7)&15 for i in range(256))
        original[8:12]=bytes(4)
        result=project.apply_palette_patch(original,bytes((0,5,7,9)))
        self.assertEqual(result[:8],original[:8])
        self.assertEqual(result[8:12],bytes((0,5,7,9)))
        self.assertEqual(result[12:],original[12:])
        self.assertEqual(original[8:12],bytes(4))
        original[9]=1
        with self.assertRaisesRegex(ValueError,'nonblank'):
            project.apply_palette_patch(original,bytes((0,5,7,9)))
        for chip,data in ((bytes(255),bytes((0,5,7,9))),(bytes(256),bytes((1,5,7,9))),(bytes(256),bytes(3))):
            with self.assertRaisesRegex(ValueError,'four reviewed'):
                project.apply_palette_patch(chip,data)

    def test_bonus_graphics_replace_only_reviewed_blank_or_duplicate_slots(self):
        original=bytearray(4096);original[0xd00:0xd40]=bytes(range(64));original[0xe00:0xe40]=bytes(range(64))
        settings={'chip':'5f','offset':0xe00,'size':64,'duplicate_of':0xd00}
        result=project.apply_bonus_graphic(original,bytes([0xa5])*64,settings)
        self.assertEqual(result[:0xe00],original[:0xe00]);self.assertEqual(result[0xe40:],original[0xe40:])
        self.assertEqual(result[0xe00:0xe40],bytes([0xa5])*64)
        original[0xe00]^=1
        with self.assertRaisesRegex(ValueError,'not a reviewed duplicate'):
            project.apply_bonus_graphic(original,bytes(64),settings)
        hud={'chip':'5e','offset':0x7c0,'size':64}
        self.assertEqual(project.apply_bonus_graphic(bytes(4096),bytes([1])*64,hud)[0x7c0:0x800],bytes([1])*64)
        original[0x7c0]=1
        with self.assertRaisesRegex(ValueError,'must be blank'):
            project.apply_bonus_graphic(original,bytes(64),hud)
        with self.assertRaisesRegex(ValueError,'reviewed 64-byte slots'):
            project.apply_bonus_graphic(bytes(4096),bytes(63),hud)

    def test_risk_palette_preserves_all_original_entries_except_spare13(self):
        original=bytearray((i*3)&15 for i in range(256));original[0x4c:0x50]=bytes(4)
        result=project.apply_risk_palette_patch(original,bytes((0,1,9,15)))
        self.assertEqual(result[:0x4c],original[:0x4c]);self.assertEqual(result[0x50:],original[0x50:])
        self.assertEqual(result[0x4c:0x50],bytes((0,1,9,15)))
        original[0x4c]=1
        with self.assertRaisesRegex(ValueError,'nonblank'):
            project.apply_risk_palette_patch(original,bytes((0,1,9,15)))
        with self.assertRaisesRegex(ValueError,'four reviewed'):
            project.apply_risk_palette_patch(bytes(256),bytes((0,1,9,14)))

    def test_blank_maze_wall_glyphs_are_never_bonus_slots(self):
        # FD is blank artwork but the real maze renderer emits it as filler.
        # C8..CD and FC..FF must stay out of bonus allocation altogether.
        for offset in (0xc80,0xcc0,0xfc0):
            with self.assertRaisesRegex(ValueError,'reviewed'):
                project.apply_bonus_graphic(bytes(4096),bytes(64),{'chip':'5e','offset':offset,'size':64})
        manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
        next(entry for entry in manifest['bonus_graphics'] if entry['name']=='risk-corners')['offset']=0xfc0
        with self.assertRaisesRegex(ValueError,'four reviewed slots'):
            project.check_layout(manifest)

    def test_bonus_sources_must_be_assembly_and_all_slots_are_required(self):
        manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
        manifest['bonus_graphics'][0]['source']='../../roms/5f'
        with self.assertRaisesRegex(ValueError,'Bonus graphic source'):
            project.check_layout(manifest)
        manifest['bonus_graphics'].pop()
        with self.assertRaisesRegex(ValueError,'four reviewed slots'):
            project.check_layout(manifest)

    def test_risk_palette_source_cannot_escape_into_rom_inputs(self):
        for source in ('../../roms/82s126.4a','graphics/risk-palette.bin'):
            manifest=json.loads((ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
            manifest['risk_palette_patch']={'source':source,'offset':76,'size':4}
            with self.assertRaisesRegex(ValueError,'Character source'):
                project.check_layout(manifest)

    def test_character_source_cannot_escape_into_rom_inputs(self):
        for source in ('../../roms/5e','graphics/missy.bin'):
            manifest=self.manifest()
            manifest['character_patch']={'source':source,'offset':0x160,'size':144}
            with self.assertRaisesRegex(ValueError,'Character source'):
                project.check_layout(manifest)

    def test_palette_source_cannot_escape_into_rom_inputs(self):
        for source in ('../../roms/82s126.4a','graphics/palette.bin'):
            manifest=self.manifest()
            manifest['palette_patch']={'source':source,'offset':8,'size':4}
            with self.assertRaisesRegex(ValueError,'Character source'):
                project.check_layout(manifest)

    def test_source_encoding_is_restricted_to_reviewed_u6(self):
        manifest=self.manifest()
        manifest['chips'][0]['source_encoding']='u6-decoded'
        with self.assertRaisesRegex(ValueError,'encoding'):
            project.check_layout(manifest)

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
            (root/'project.json').write_text(json.dumps({'assembler':str(assembler),'rom_inputs':'absent/roms','deployment':{'tree':'mspac-is-back','rom_directory':'absent/installed'}}))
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
            (root/'project.json').write_text(json.dumps({'assembler':str(assembler),'rom_inputs':'absent/roms','deployment':{'tree':'mspac-is-back','rom_directory':'absent/installed'}}))
            with patch.object(project,'ROOT',root):
                project.build(SimpleNamespace(tree='mspac-is-back',assembler=None,skip_packaging=True))
            output=root/'src/mspac-is-back/build'
            result=json.loads((output/'verification.json').read_text())
            for chip in ('pacman.6e','pacman.6f','pacman.6h'):
                checks=json.loads((output/(chip+'.checksum.json')).read_text())
                self.assertEqual(checks['passes'],2)
                self.assertEqual((checks['even_sum'],checks['odd_sum']),(0,0))
            self.assertEqual((output/'assets/missy-glyphs.bin').stat().st_size,144)
            self.assertFalse((output/'assets/surprise-palette.bin').exists())
            self.assertFalse((output/'assets/risk-palette.bin').exists())
            self.assertFalse((output/'assets/ghost-blink-colors.bin').exists())
            for name in ('galaxian-history','galaxian-sprite','7650-sprite','risk-corners'):
                self.assertEqual((output/'assets'/(name+'.bin')).stat().st_size,64)
            self.assertFalse((output/'assets/5f').exists())
            self.assertEqual(result['driver'],'mspacmnf')
            self.assertFalse(result['packaged'])
            self.assertFalse((output/'roms/mspacmnf.zip').exists())



    def test_merged_replacements_use_existing_shared_paths(self):
        chips={name:b'assembled CPU' for name,_,_ in project.CHIPS}
        assets={name:b'generated or supplied asset' for name,_ in project.ASSETS}
        paths={'mspacmnf/pacfast.6f','pacman.6e','pacman.6h','pacman.6j',
               'u5','u6','u7','5e','5f','82s123.7f','82s126.4a',
               'pacman.6f','82s126.1m','82s126.3m','another-variation/program'}
        replacements=project.game_archive_replacements(chips,assets,{'pacman.6f':'pacfast.6f'},paths)
        self.assertEqual(len(replacements),11)
        self.assertEqual({name for name in replacements if '/' in name},{'mspacmnf/pacfast.6f'})
        self.assertEqual(replacements['u6'],chips['u6'])
        self.assertEqual(replacements['mspacmnf/pacfast.6f'],chips['pacman.6f'])
        self.assertNotIn('pacman.6f',replacements)
        self.assertNotIn('82s126.1m',replacements)
        with self.assertRaisesRegex(ValueError,'existing'):
            project.game_archive_replacements(chips,assets,{'pacman.6f':'pacfast.6f'},paths-{'u6'})

    def test_merged_validation_rejects_dropped_or_added_paths(self):
        before={'u6':{'size':4096,'crc':'stock'},'other-variation/program':{'size':4096,'crc':'preserve'}}
        after={**before,'u6':{'size':4096,'crc':'built'}}
        project.verify_merged_members(before,after,{'u6':b'built'})
        for invalid in ({'u6':after['u6']},{**after,'mspacmnf/u6':after['u6']}):
            with self.subTest(paths=list(invalid)):
                with self.assertRaisesRegex(ValueError,'every original member path'):
                    project.verify_merged_members(before,invalid,{'u6':b'built'})

    def test_merged_validation_rejects_unrelated_variation_changes(self):
        before={'u6':{'size':4096,'crc':'stock'},'other-variation/program':{'size':4096,'crc':'preserve'}}
        changed={**before,'other-variation/program':{'size':4096,'crc':'wrong'}}
        with self.assertRaisesRegex(ValueError,'unrelated original variation'):
            project.verify_merged_members(before,changed,{'u6':b'built'})

    def test_flat_package_keeps_custom_fast_6f_under_standard_name(self):
        chips={name:bytes([index])*size for index,(name,_,size) in enumerate(project.CHIPS)}
        assets={name:bytes(size) for name,size in project.ASSETS}
        with tempfile.TemporaryDirectory() as directory:
            archive=project.make_flat_game_archive(chips,assets,Path(directory))
            with zipfile.ZipFile(archive) as package:
                self.assertEqual(len(package.namelist()),13)
                self.assertTrue(all('/' not in name for name in package.namelist()))
                self.assertEqual(package.read('pacman.6f'),chips['pacman.6f'])
                self.assertNotIn('pacfast.6f',package.namelist())

    def test_flat_deployment_removes_conflicts_and_preserves_other_games(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory);target=root/'installed';target.mkdir()
            (target/'mspacman.7z').write_bytes(b'prior merged archive')
            (target/'mspacmnf.zip').write_bytes(b'prior fast set')
            (target/'other-game.zip').write_bytes(b'unrelated game')
            source=root/'mspacman.zip';source.write_bytes(b'validated flat ZIP')
            with patch.object(project,'ROOT',root):
                result=project.deploy_game_archive(source,{'rom_directory':str(target),'format':'flat-mspacman'},root)
                self.assertEqual((target/'mspacman.zip').read_bytes(),source.read_bytes())
                self.assertEqual(result['driver'],'mspacman')
                self.assertFalse((target/'mspacman.7z').exists())
                self.assertFalse((target/'mspacmnf.zip').exists())
                self.assertEqual((target/'other-game.zip').read_bytes(),b'unrelated game')
                retired={Path(r['original']).name:Path(r['backup']).read_bytes() for r in result['retired_legacy_sets']}
                self.assertEqual(retired['mspacman.7z'],b'prior merged archive')
                self.assertEqual(retired['mspacmnf.zip'],b'prior fast set')
                project.deploy_game_archive(source,{'rom_directory':str(target),'format':'flat-mspacman'},root)
                self.assertTrue((target/'mspacman.zip').is_file())

    def test_game_deployment_keeps_first_backup_on_rebuild(self):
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
                result=project.deploy_game_archive(source,settings,output)
                backup=Path(result['backup'])
                self.assertEqual(backup.read_bytes(),b'first original archive')
                self.assertEqual(installed.read_bytes(),b'first rebuilt archive')
                source.write_bytes(b'second rebuilt archive')
                project.deploy_game_archive(source,settings,output)
                self.assertEqual(backup.read_bytes(),b'first original archive')
                self.assertEqual(installed.read_bytes(),b'second rebuilt archive')
            self.assertEqual(unrelated.read_bytes(),b'untouched')

    def test_game_deployment_retires_loose_set_and_deletes_obsolete_zips(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory)
            target=root/'installed'
            (target/'mspacmnf').mkdir(parents=True)
            (target/'mspacmnf/u6').write_bytes(b'old loose U6')
            (target/'mspacmnf.zip').write_bytes(b'obsolete clone ZIP')
            (target/'mspacman.zip').write_bytes(b'obsolete parent ZIP')
            (target/'unrelated.zip').write_bytes(b'preserve')
            source=root/'mspacman.7z';source.write_bytes(b'complete archive')
            with patch.object(project,'ROOT',root):
                result=project.deploy_game_archive(source,{'rom_directory':str(target)},root)
            self.assertFalse((target/'mspacmnf').exists())
            self.assertFalse((target/'mspacmnf.zip').exists())
            self.assertFalse((target/'mspacman.zip').exists())
            self.assertEqual((target/'mspacman.7z').read_bytes(),b'complete archive')
            self.assertEqual((target/'unrelated.zip').read_bytes(),b'preserve')
            retired=result['retired_legacy_sets'][0]
            self.assertEqual((Path(retired['backup'])/'u6').read_bytes(),b'old loose U6')

    def test_failed_archive_deploy_restores_prior_loose_set(self):
        with tempfile.TemporaryDirectory() as directory:
            anchor=Path(directory)/'path-alias';anchor.mkdir()
            root=anchor/'..'
            target=root/'installed'
            (target/'mspacmnf').mkdir(parents=True)
            (target/'mspacmnf/u6').write_bytes(b'old U6')
            installed=target/'mspacman.7z';installed.write_bytes(b'old archive')
            (target/'mspacmnf.zip').write_bytes(b'old ZIP')
            source=root/'mspacman.7z';source.write_bytes(b'new archive')
            replace=project.os.replace
            failures=[]
            def fail_archive(source,destination):
                if Path(destination).resolve()==installed.resolve():
                    self.assertFalse((target/'mspacmnf').exists())
                    failures.append(destination)
                    raise OSError('simulated archive-replacement failure')
                return replace(source,destination)
            with patch.object(project,'ROOT',root),patch.object(project.os,'replace',side_effect=fail_archive):
                with self.assertRaisesRegex(OSError,'simulated'):
                    project.deploy_game_archive(source,{'rom_directory':str(target)},root)
            self.assertEqual(len(failures),1)
            self.assertEqual(installed.read_bytes(),b'old archive')
            self.assertEqual((target/'mspacmnf/u6').read_bytes(),b'old U6')
            self.assertEqual((target/'mspacmnf.zip').read_bytes(),b'old ZIP')
            self.assertFalse(list(target.rglob('*.deploying')))

    def test_game_deployment_refuses_missing_original_backup(self):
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
                result=project.deploy_game_archive(source,settings,output)
                Path(result['backup']).unlink()
                source.write_bytes(b'later')
                with self.assertRaisesRegex(ValueError,'backup is missing'):
                    project.deploy_game_archive(source,settings,output)
            self.assertEqual(installed.read_bytes(),b'rebuilt')

    def test_game_deployment_rejects_wrong_archive_name(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory);target=root/'installed';target.mkdir()
            source=root/'mspacmnf.7z';source.write_bytes(b'wrong filename')
            with patch.object(project,'ROOT',root):
                with self.assertRaisesRegex(ValueError,'must target mspacman.7z'):
                    project.deploy_game_archive(source,{'rom_directory':str(target)},root)
            self.assertEqual(list(target.iterdir()),[])


if __name__=='__main__': unittest.main()
