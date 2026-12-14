"""Source build and local validation for the stock Ms. Pac-Man daughterboard set.

CPU assembly/validation reads source alone; `bootstrap` imports supplied CPUs.
Packaging reads supplied graphics/PROM assets and preserves unrelated members
of the complete local merged archive.
"""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import stat
import zipfile

ROOT = Path(__file__).resolve().parents[1]
CHIPS = [('pacman.6e',0x0000,0x1000),('pacman.6f',0x1000,0x1000),
         ('pacman.6h',0x2000,0x1000),('pacman.6j',0x3000,0x1000),
         ('u5',0x8000,0x0800),('u6',0x9000,0x1000),('u7',0xb000,0x1000)]
ASSETS = [('5e',4096),('5f',4096),('82s123.7f',32),('82s126.4a',256),
          ('82s126.1m',256),('82s126.3m',256)]
TREES = ('originals','speedup-originals','mspac-is-back')


def now():
    return datetime.now(timezone.utc).isoformat()


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(value if isinstance(value,str) else json.dumps(value,indent=2)+'\n',encoding='utf-8')


def config():
    return json.loads((ROOT/'project.json').read_text(encoding='utf-8-sig'))


def resolve(value):
    path=Path(value)
    return path if path.is_absolute() else ROOT/path


def source_digest(asm):
    digest=hashlib.sha256()
    for path in sorted(asm.rglob('*.asm')):
        digest.update(path.relative_to(asm).as_posix().encode()+b'\0'+path.read_bytes()+b'\0')
    return digest.hexdigest()


def bitswap(value, positions):
    result=0
    for bit in positions:
        result=(result<<1)|((value>>bit)&1)
    return result


def patch_pairs():
    # Keep the address pairs derived from the pinned MAME implementation, not
    # from ROM inputs. This also makes the provenance independently reviewable.
    text=(ROOT/'docs/references/mame/pacman.cpp').read_text(encoding='utf-8-sig')
    section=text.split('void pacman_state::mspacman_install_patches',1)[1].split('void pacman_state::init_mspacman',1)[0]
    pairs=[(int(a,16),int(b,16)) for a,b in re.findall(r'ROM\[0x([0-9a-f]+)\+i\]\s*=\s*ROM\[0x([0-9a-f]+)\+i\]',section,re.I)]
    if len(pairs)!=40 or len({a for a,b in pairs})!=40:
        raise ValueError('Expected forty distinct 8-byte daughterboard patch destinations')
    return pairs


def decode(chips):
    disabled=bytearray(65536)
    for name,origin,size in CHIPS[:4]:
        disabled[origin:origin+size]=chips[name]
        disabled[origin+0x8000:origin+0x8000+size]=chips[name]
    enabled=bytearray(65536)
    enabled[:0x3000]=disabled[:0x3000]
    data_bits=(0,4,5,7,6,3,2,1)
    for i in range(0x1000):
        enabled[0x3000+i]=bitswap(chips['u7'][bitswap(i,(11,3,7,9,10,8,6,5,4,2,1,0))],data_bits)
    for i in range(0x800):
        enabled[0x8000+i]=bitswap(chips['u5'][bitswap(i,(8,7,5,9,10,6,3,4,2,1,0))],data_bits)
        offset=bitswap(i,(3,7,9,10,8,6,5,4,2,1,0))
        enabled[0x8800+i]=bitswap(chips['u6'][0x800+offset],data_bits)
        enabled[0x9000+i]=bitswap(chips['u6'][offset],data_bits)
        enabled[0x9800+i]=chips['pacman.6f'][0x800+i]
    enabled[0xa000:0xb000]=chips['pacman.6h']
    enabled[0xb000:0xc000]=chips['pacman.6j']
    for destination,source in patch_pairs():
        enabled[destination:destination+8]=enabled[source:source+8]
    return disabled,enabled


def encode_u6(decoded):
    """Encode assembly at CPU 8800-97FF into scrambled physical U6 storage."""
    if len(decoded)!=0x1000:
        raise ValueError('Decoded U6 must cover exactly 8800-97FF')
    raw=bytearray(0x1000)
    for i in range(0x800):
        offset=bitswap(i,(3,7,9,10,8,6,5,4,2,1,0))
        # Inverse of decode()'s data permutation (0,4,5,7,6,3,2,1).
        raw[offset]=bitswap(decoded[0x800+i],(4,3,5,6,2,1,0,7))
        raw[0x800+offset]=bitswap(decoded[i],(4,3,5,6,2,1,0,7))
    return bytes(raw)


def encode_u5(decoded):
    """Encode assembly at CPU 8000-87FF into scrambled physical U5 storage."""
    if len(decoded)!=0x800:
        raise ValueError('Decoded U5 must cover exactly 8000-87FF')
    raw=bytearray(0x800)
    for i in range(0x800):
        raw[bitswap(i,(8,7,5,9,10,6,3,4,2,1,0))]=bitswap(decoded[i],(4,3,5,6,2,1,0,7))
    return bytes(raw)


WALL_ROTATION = (192, 193, 206, 207, 240, 241, 250, 251, 200, 201, 202, 203, 204, 205, 194, 195, 213, 212, 211, 210, 209, 208, 217, 216, 215, 214, 220, 220, 218, 218, 228, 228, 227, 226, 225, 224, 222, 222, 235, 234, 233, 232, 231, 230, 239, 238, 237, 236, 196, 197, 245, 244, 243, 242, 235, 234, 231, 230, 198, 199, 252, 253, 254, 255)
ROTATED_WALL_SPARES = {0xce:0xc2,0xcf:0xc3,0xf0:0xc4,0xf1:0xc5,0xfa:0xc6,0xfb:0xc7}


def runtime_overrides(verification):
    return ([verification['clone_override']] if verification.get('clone_override') else []) + verification.get('extra_clone_overrides',[])


def rotated_wall_graphics(original):
    """Add six rotated wall glyphs to unused character slots; retain HUD tiles."""
    if len(original)!=4096:
        raise ValueError('5e character graphics must be exactly 4096 bytes')
    def pixels(raw,code):
        def bit(n): return (raw[n//8]>>(7-n%8))&1
        return tuple(bit(code*128+y*8+x)+2*bit(code*128+y*8+x+4)
                     for y in range(8) for x in (64,65,66,67,0,1,2,3))
    result=bytearray(original)
    for source,target in ROTATED_WALL_SPARES.items():
        rotated=pixels(original,source)[::-1]
        encoded=bytearray(16)
        for y in range(8):
            for x,offset in enumerate((64,65,66,67,0,1,2,3)):
                for plane in range(2):
                    n=y*8+offset+plane*4
                    encoded[n//8] |= ((rotated[y*8+x]>>plane)&1)<<(7-n%8)
        result[target*16:target*16+16]=encoded
    # Validate every wall glyph against the assembly's exact lookup table.
    for code,destination in enumerate(WALL_ROTATION,0xc0):
        if pixels(result,destination)!=pixels(result,code)[::-1]:
            raise ValueError(f'Wall glyph {code:02X} lacks its exact rotated image')
    if result[:0xc20]!=original[:0xc20] or result[0xc80:]!=original[0xc80:]:
        raise ValueError('Graphics patch escaped the six spare wall tiles')
    return bytes(result)


def apply_character_patch(original, data, offset):
    """Merge source-assembled glyphs into blank physical 5E character slots."""
    if len(original)!=4096 or offset%16 or not data or len(data)%16 or offset<0 or offset+len(data)>4096:
        raise ValueError('Character patch must fit whole glyphs inside a 4096-byte 5E chip')
    if any(original[offset:offset+len(data)]):
        raise ValueError('Character patch would overwrite nonblank supplied artwork')
    return original[:offset]+data+original[offset+len(data):]


HUD_METER_GLYPHS=(0x15,0x1f,0x24,0x2f,0x77,0x8f,0x11)
HUD_CENTER_GLYPHS=tuple(range(0x28,0x2f))+tuple(range(0x8c,0x8f))+tuple(range(0xac,0xb0))
CLEAR_BONUS_GLYPHS=(0x0a,0x0b,0x0c,0x0d,0x0e,0x12,0x13)


def apply_clearing_bonus_graphics(original,data,specification):
    """Seven audited unused characters; native digits, walls and HUD stay intact."""
    if len(original)!=4096 or len(data)!=112 or tuple(specification['glyphs'])!=CLEAR_BONUS_GLYPHS or len(specification['original_glyphs'])!=7:
        raise ValueError('Clearing readout requires exactly seven reviewed character slots')
    result=bytearray(original)
    for i,(glyph,expected) in enumerate(zip(CLEAR_BONUS_GLYPHS,specification['original_glyphs'])):
        offset=glyph*16
        if original[offset:offset+16]!=bytes.fromhex(expected):raise ValueError(f'Clearing readout allocation guard failed at {glyph:02X}')
        result[offset:offset+16]=data[16*i:16*(i+1)]
    return bytes(result)


def apply_attract_challenge_graphics(original,data):
    """Only the retired opening-quote glyph26; every other font pixel stays exact."""
    if len(original)!=4096 or len(data)!=16:
        raise ValueError('Attract question mark requires one16-byte glyph in a4096-byte5E')
    if original[0x260:0x270]!=bytes.fromhex('000000000000000000ddee00ddee0000'):
        raise ValueError('Attract question mark would overwrite an unreviewed glyph26')
    return original[:0x260]+data+original[0x270:]


def apply_centered_hud_graphics(original,data,specification):
    """Four-pixel translation, using fourteen audited legacy Pac-Man tiles."""
    if len(original)!=4096 or len(data)!=224 or tuple(specification['glyphs'])!=HUD_CENTER_GLYPHS or len(specification['original_glyphs'])!=14:
        raise ValueError('Centered HUD requires exactly fourteen reviewed character slots')
    result=bytearray(original)
    for i,(glyph,expected) in enumerate(zip(HUD_CENTER_GLYPHS,specification['original_glyphs'])):
        offset=glyph*16
        if original[offset:offset+16]!=bytes.fromhex(expected):raise ValueError(f'Centered HUD allocation guard failed for glyph{glyph:02X}')
        result[offset:offset+16]=data[i*16:(i+1)*16]
    return bytes(result)

def apply_hud_meter_graphics(original,data):
    """Five audited blanks plus duplicate energizer15 and duplicate dot11; live10/14 retained."""
    if len(original)!=4096 or len(data)!=112:raise ValueError('HUD meters require full4096-byte5E and seven16-byte glyphs')
    if original[0x150:0x160]!=original[0x140:0x150]:raise ValueError('HUD meter15 must be an exact duplicate of native energizer14')
    if original[0x110:0x120]!=original[0x100:0x110]:raise ValueError('HUD endcap11 must be an exact duplicate of native dot10')
    result=bytearray(original)
    for i,code in enumerate(HUD_METER_GLYPHS):
        if code not in (0x15,0x11) and any(original[16*code:16*(code+1)]):raise ValueError('HUD meter glyph must be blank before allocation')
        result[16*code:16*(code+1)]=data[16*i:16*(i+1)]
    return bytes(result)


def apply_palette_patch(original, data):
    """Assign only the four blank palette02 entries in physical 256x4 PROM4A."""
    if len(original)!=256 or data!=bytes((0,5,7,9)):
        raise ValueError('Palette02 requires a 256-byte chip and four reviewed lookup entries')
    if any(original[8:12]):
        raise ValueError('Palette02 would overwrite a nonblank original color lookup')
    return original[:8]+data+original[12:]


BONUS_GRAPHIC_SLOTS = {('5e',0x780):None,('5e',0x7c0):None,('5f',0xe00):0xd00,('5f',0xf80):0xd80}
# Maze walls emit blankFD; blank artwork alone never makes a safe HUD slot.
BONUS_GRAPHIC_SIZES = {key:64 for key in BONUS_GRAPHIC_SLOTS}
BONUS_GRAPHIC_NAMES = {'galaxian-history','galaxian-sprite','7650-sprite','risk-corners'}


def apply_bonus_graphic(original, data, settings):
    """Patch only the reserved HUD glyphs or reviewed duplicate sprite aliases."""
    key=(settings['chip'],settings['offset'])
    if key not in BONUS_GRAPHIC_SLOTS or len(original)!=4096 or len(data)!=BONUS_GRAPHIC_SIZES.get(key) or settings['size']!=BONUS_GRAPHIC_SIZES.get(key):
        raise ValueError('Bonus graphics must use reviewed 64-byte slots or 32-byte quadrant pairs inside a4096-byte chip')
    offset=settings['offset'];duplicate=BONUS_GRAPHIC_SLOTS[key];size=BONUS_GRAPHIC_SIZES[key]
    if settings.get('duplicate_of')!=duplicate:
        raise ValueError('Bonus duplicate sprite mapping differs from reviewed alias')
    if duplicate is None:
        if any(original[offset:offset+size]):raise ValueError('Bonus HUD glyphs must be blank')
    elif original[offset:offset+size]!=original[duplicate:duplicate+size]:
        raise ValueError('Bonus sprite would overwrite artwork that is not a reviewed duplicate')
    return original[:offset]+data+original[offset+size:]



def apply_risk_palette_patch(original,data):
    """Only previously black palette13; native red/yellow plus white for its corner."""
    if len(original)!=256 or data!=bytes((0,1,9,15)):
        raise ValueError('Palette13 requires a256-byte chip and four reviewed entries')
    if any(original[0x4c:0x50]):raise ValueError('Palette13 would overwrite nonblank lookup entries')
    return original[:0x4c]+data+original[0x50:]


GHOST_BLINK_PALETTES = (4,6,8,10)
GHOST_BLINK_RGB_INDICES = (4,8,10)
GHOST_BLINK_ASSET_OFFSETS = {'5f':set(range(0xe40,0xec0)), '82s126.4a':{4*p+i for p in GHOST_BLINK_PALETTES for i in range(4)}, '82s123.7f':set(GHOST_BLINK_RGB_INDICES)}
GHOST_BLINK_COLORS = bytes.fromhex('00050b0800010b0a000b0b0d00040b02c20595')


def apply_ghost_blink_colors(lookup,rgb,data):
    """Allocate four blank palettes and three otherwise unreferenced RGB entries."""
    if len(lookup)!=256 or len(rgb)!=32 or data!=GHOST_BLINK_COLORS:
        raise ValueError('Blink colors require full256/32-byte PROMs and19 reviewed source bytes')
    if any(rgb[i]!=0 or i in lookup for i in GHOST_BLINK_RGB_INDICES):
        raise ValueError('Blink pulse would overwrite a referenced/nonblack RGB entry04/08/0A')
    result=bytearray(lookup)
    for i,palette in enumerate(GHOST_BLINK_PALETTES):
        if any(lookup[palette*4:palette*4+4]):
            raise ValueError('Blink palette would overwrite nonblank lookup entries')
        result[palette*4:palette*4+4]=data[i*4:i*4+4]
    colors=bytearray(rgb)
    for index,value in zip(GHOST_BLINK_RGB_INDICES,data[16:]):colors[index]=value
    return bytes(result),bytes(colors)



def sprite_pixels(raw, code):
    """Physical5F to upright16x16 pen indices, per the pinned MAME layout."""
    offsets=(64,65,66,67,128,129,130,131,192,193,194,195,0,1,2,3)
    rows=tuple(range(0,64,8))+tuple(range(256,320,8))
    def bit(n):return (raw[n//8]>>(7-n%8))&1
    native=[[2*bit(code*512+y+x)+bit(code*512+y+x+4) for x in offsets] for y in rows]
    return tuple(tuple(native[15-x][y] for x in range(16)) for y in range(16))


def apply_help_score_graphics(original, data, specification):
    """Reuse audited legacy Pac-Man art; retain every live wall/HUD/fruit tile."""
    slots=tuple(range(0x60,0x6e))+tuple(range(0x70,0x77))
    if len(original)!=4096 or len(data)!=336 or tuple(specification['glyphs'])!=slots or len(specification['original_glyphs'])!=21:
        raise ValueError('Help artwork requires exactly21 reviewed character slots')
    result=bytearray(original)
    for index,(glyph,expected) in enumerate(zip(slots,specification['original_glyphs'])):
        offset=glyph*16
        if original[offset:offset+16]!=bytes.fromhex(expected):
            raise ValueError(f'Help score allocation guard failed for glyph{glyph:02X}')
        result[offset:offset+16]=data[index*16:index*16+16]
    return bytes(result)


def apply_ghost_blink_graphics(original,data):
    """Replace only verified duplicate aliases39/3A; preserve both native feet."""
    if len(original)!=4096 or len(data)!=128:
        raise ValueError('Ghost blink requires full4096-byte5F and128 source-built bytes')
    for target,alias in ((0x39,0x35),(0x3a,0x36)):
        if original[target*64:target*64+64]!=original[alias*64:alias*64+64]:
            raise ValueError('Ghost blink would overwrite a nonduplicate sprite alias')
    result=original[:0xe40]+data+original[0xec0:]
    for phase in range(2):
        native=sprite_pixels(original,0x20+phase)
        expected=tuple(tuple(1 if y in (6,7) and x in (4,5,6,9,10,11) else 3 if pixel in (1,2) else pixel
                             for x,pixel in enumerate(row)) for y,row in enumerate(native))
        filled=expected
        expected=tuple(tuple(0 if pixel==3 and y<12 and all(0<=x+dx<16 and 0<=y+dy<16 and filled[y+dy][x+dx]
                               for dy in (-1,0,1) for dx in (-1,0,1)) else pixel
                             for x,pixel in enumerate(row)) for y,row in enumerate(filled))
        if sprite_pixels(result,0x39+phase)!=expected:
            raise ValueError('Blink sprite must keep a hollow native outline, exact bottom three foot rows and two3x2 eyelid bars')
    return result

def reference_hints():
    text=(ROOT/'docs/references/ScottLawrence/disassemble/mspac.asm').read_bytes().decode('latin1')
    hints={}
    for line in text.splitlines():
        match=re.match(r'^([0-9A-Fa-f]{4})\s+([0-9A-Fa-f]{2,8})\s+(.+)$',line)
        if not match or len(match[2])%2:
            continue
        address=int(match[1],16)
        data=bytes.fromhex(match[2])
        hints.setdefault(address,[]).append((data,match[3].strip()))
    return hints


def bootstrap(args):
    asm=ROOT/'src/originals/asm'
    if (asm/'manifest.json').exists():
        raise ValueError('Canonical source already imported; bootstrap will not overwrite it')
    inputs=resolve(config()['rom_inputs'])
    hints=reference_hints()
    inventory=[]
    # Explicit one-time import. All later builds are independent of these files.
    for name,origin,size in CHIPS:
        raw=(inputs/name).read_bytes()
        if len(raw)!=size:
            raise ValueError(f'{name}: expected {size} bytes, found {len(raw)}')
        source='chips/'+name.replace('.','_')+'.asm'
        lines=[f'; Stock Ms. Pac-Man physical chip: {name}',
               f'; Raw loader origin ${origin:04X}; {size} bytes. Z80; SjASMPlus.',
               '; U5/U6/U7 are scrambled storage, not direct CPU addresses.',
               '; Initial reconstruction: byte declarations with verified reference hints.',
               '; Hints are present only where the flat reference bytes match this region.',
               '; No claim is made that the complete game has been analyzed.',
               f'    ORG ${origin:04X}',f'CHIP_{name.replace(".","_").upper()}_START:']
        offset=0
        while offset<size:
            address=origin+offset
            hint=None
            if name.startswith('pacman.'):
                for data,comment in hints.get(address,[]):
                    if raw[offset:offset+len(data)]==data:
                        hint=(data,comment)
                        break
            length=len(hint[0]) if hint else min(16,size-offset)
            # Stop an unknown row at the next potentially documented instruction.
            if hint is None and name.startswith('pacman.'):
                for i in range(1,length):
                    if address+i in hints:
                        length=i
                        break
            fragment=raw[offset:offset+length]
            comment=f'${address:04X}'
            if hint:
                comment+=' | reference: '+hint[1]
            if name=='pacman.6e' and offset==0:
                lines.append('RESET:')
            lines.append('    DB '+','.join(f'${b:02X}' for b in fragment)+' ; '+comment)
            offset+=length
        lines += [f'    ASSERT $ == ${origin+size:04X}']
        write(asm/source,'\n'.join(lines)+'\n')
        inventory.append({'name':name,'loader_origin':origin,'size':size,'source':source})
    write(asm/'manifest.json',{'format':1,'target':'stock mspacman daughterboard',
          'imported_utc':now(),'status':'initial byte reconstruction; partial reference hints',
          'chips':inventory})
    write(ROOT/'build/input-inventory.json',{'created_utc':now(),
          'files':[{'name':name,'size':(inputs/name).stat().st_size} for name,_,_ in CHIPS]+
                  [{'name':name,'size':(inputs/name).stat().st_size} for name,size in ASSETS]})
    print('Imported seven stock CPU chips into canonical assembly. Original inputs remain untouched.')


def check_layout(manifest):
    expected={name:(origin,size) for name,origin,size in CHIPS}
    found={}
    for chip in manifest['chips']:
        if chip['name'] in found:
            raise ValueError('Duplicate chip: '+chip['name'])
        found[chip['name']]=(chip['loader_origin'],chip['size'])
        encoding=chip.get('source_encoding','physical')
        if encoding!='physical' and not ((chip['name']=='u6' and encoding=='u6-decoded') or (chip['name']=='u5' and encoding=='u5-decoded')):
            raise ValueError('Unreviewed source encoding for '+chip['name'])
        path=Path(chip['source'])
        if path.is_absolute() or '..' in path.parts:
            raise ValueError('Source path leaves assembly directory')
    if found!=expected:
        raise ValueError('Manifest does not cover the seven stock chips with their exact layout')
    for key in ('character_patch','palette_patch','risk_palette_patch','ghost_blink_graphics','ghost_blink_colors','hud_meter_graphics','help_score_graphics','centered_hud_graphics','clearing_bonus_graphics','attract_challenge_graphics'):
        if manifest.get(key):
            path=Path(manifest[key]['source'])
            if path.anchor or '..' in path.parts or path.suffix.lower()!='.asm':
                raise ValueError('Character source must be assembly inside the assembly directory')
    if manifest.get('ghost_blink_graphics'):
        settings=manifest['ghost_blink_graphics']
        if (settings['offset'],settings['size'])!=(0xe40,128):
            raise ValueError('Ghost blink must use only reviewed5F aliases39/3A')
    if manifest.get('ghost_blink_colors'):
        settings=manifest['ghost_blink_colors']
        if settings.get('size')!=19 or settings.get('palettes')!=list(GHOST_BLINK_PALETTES) or settings.get('rgb_indices')!=list(GHOST_BLINK_RGB_INDICES):
            raise ValueError('Blink colors must use spare palettes04/06/08/0A and RGB04/08/0A')
    if manifest.get('hud_meter_graphics'):
        settings=manifest['hud_meter_graphics']
        if (settings['offset'],settings['size'])!=(0,112) or settings['glyphs']!=list(HUD_METER_GLYPHS):raise ValueError('HUD meters must use exactly the seven audited5E glyphs')
    if manifest.get('help_score_graphics') and manifest['help_score_graphics']['size']!=336:
        raise ValueError('Help artwork requires exactly21 audited character tiles')
    if manifest.get('centered_hud_graphics') and manifest['centered_hud_graphics']['size']!=224:
        raise ValueError('Centered HUD requires fourteen exact character tiles')
    if manifest.get('clearing_bonus_graphics') and manifest['clearing_bonus_graphics']['size']!=112:
        raise ValueError('Clearing readout requires seven exact character tiles')
    bonus_settings=manifest.get('bonus_graphics',[])
    if bonus_settings:
        bonus_found={(entry['chip'],entry['offset']) for entry in bonus_settings}
        if bonus_found!=set(BONUS_GRAPHIC_SLOTS) or len(bonus_settings)!=4:
            raise ValueError('Bonus graphics must cover exactly the four reviewed slots')
        for entry in bonus_settings:
            path=Path(entry['source'])
            if path.is_absolute() or '..' in path.parts or path.suffix.lower()!='.asm':
                raise ValueError('Bonus graphic source must be assembly inside assembly directory')
            if entry['name'] not in BONUS_GRAPHIC_NAMES or entry['size']!=BONUS_GRAPHIC_SIZES[(entry['chip'],entry['offset'])] or entry.get('duplicate_of')!=BONUS_GRAPHIC_SLOTS[(entry['chip'],entry['offset'])]:
                raise ValueError('Unreviewed bonus graphic assignment')
    if manifest.get('hybrid_wall_graphics'):
        expected_hybrid=[{'source':'graphics/hybrid-walls-a.asm','offset':0xc80,'size':96},
                         {'source':'graphics/hybrid-walls-b.asm','offset':0xf60,'size':64}]
        if not manifest.get('hybrid_maze_cycle')or manifest['hybrid_wall_graphics']!=expected_hybrid:
            raise ValueError('Hybrid wall sources must use exactly six blank and four remapped duplicate glyphs')
    regions=sorted((origin,origin+size,name) for name,(origin,size) in found.items())
    for a,b in zip(regions,regions[1:]):
        if a[1]>b[0]:
            raise ValueError('Overlapping physical loader regions')


def check_source_layout(path, origin):
    text=path.read_text(encoding='utf-8')
    origins=[]
    for line in text.splitlines():
        code=line.split(';',1)[0].strip()
        match=re.match(r'ORG\s+\$([0-9a-f]+)$',code,re.I)
        if match:
            origins.append(int(match[1],16))
        elif re.match(r'(ORG|DISP|ENT|PHASE|DEPHASE|DEVICE|INCBIN|OUTPUT|SAVEBIN|INCLUDE)\b',code,re.I):
            raise ValueError(f'{path.name}: unreviewed layout or binary-input directive: {code}')
    if origins!=[origin]:
        raise ValueError(f'{path.name}: expected exactly one ORG at {origin:04X}')


def structural(chips,disabled,enabled):
    checks=[]
    for name,origin,size in CHIPS:
        if len(chips[name])!=size:
            raise ValueError(f'{name}: expected {size}, got {len(chips[name])}')
        checks.append(f'{name}: {size} bytes; raw loader {origin:04X}-{origin+size-1:04X}')
    if disabled[:8]!=bytes.fromhex('f33e3fed47c30b23'):
        raise ValueError('Unreviewed Z80 reset entry; expected stock DI/LD A,3F/LD I,A/JP 230B sequence')
    # The stock test at 3000 accumulates even/odd byte lanes. It is NOT a
    # whole-ROM FF checksum. Trap 0038 disables decoding before base-ROM reads.
    for name,_,_ in CHIPS[:3]:
        sums=[sum(chips[name][lane::2])&255 for lane in (0,1)]
        if sums!=[0,0]:
            raise ValueError(f'{name}: startup even/odd sums failed: {sums}; preserve the stock check')
        checks.append(f'{name}: startup even/odd sums = 00/00')
    for label,bank in [('disabled',disabled),('enabled',enabled)]:
        if bank[0x301a:0x301c]!=bytes.fromhex('2015'):
            raise ValueError(f'{label}: stock checksum-failure branch 301A was changed or bypassed')
        checks.append(f'{label} bank: checksum-failure branch 301A retained (JR NZ,3031)')
    checks.append('Forty daughterboard patches decoded from the pinned MAME driver')
    return checks


def verify_ghost_collision(disabled, enabled):
    """Protect the extra check and its early exit before ghost movement."""
    expected=bytes.fromhex('cd0618cde81f3aa44db7c0cd9a1f00')
    for bank in (disabled,enabled):
        if bank[0x1044:0x1053]!=expected or bank[0x1fe8:0x1fee]!=bytes.fromhex('cd1d17c38917'):
            raise ValueError('Post-player contact must call native tile/blue checks and return on4DA4 before ghost movement104F')
    return 'Ghost tile swap:1047 CALL1FE8 / LD A,(4DA4) / OR A / RET NZ; original ghost scheduler CALL1F9A moved to104F; continuation1053/native tile+blue handlers retained;8 of9 existing NOP bytes consumed,1 remains; only physical6F/checksum changes, no new RAM/chip capacity or decoder-trap access'


def verify_fruit_collision(disabled, enabled):
    """Pin the reviewed in-place rewrite, including the physical U5 overlay."""
    body=bytes.fromhex('3ad24da7280c3ad44da728062a084dc3188821bf4d7e3600a7c03eff329d4dc3d219')
    if enabled[0x198e:0x19b0]!=body or disabled[0x198e:0x19b0]!=body:
        raise ValueError('Fruit checks must precede the consumed tunnel gate; base6F/U5 overlay must agree')
    if enabled[0x80a8:0x80b0]!=body[-8:] or enabled[0x19cd:0x19d2]!=bytes.fromhex('c3a0190000'):
        raise ValueError('All fruit exits must retain the tunnel gate before native item lookup19D2')
    if enabled[0x8818:0x8841]!=bytes.fromhex('f5ed5bd24d7c92c605fe0a30187d93c605fe0a30103e01320d4cf1cd3080320c4c79c3b219f1c3cd19'):
        raise ValueError('Moving fruit must use10x10 signed -5..+4 pickup bounds and native award/miss exits')
    return 'Fruit collision: existing6F198E-19AF/19CD-19D1 and U5 overlay80A8-80AF reordered in place; fruit checked before edge-tunnel gate, gate consumed on every exit, native dot/energizer protection retained; U6 only four constants change for10x10 (-5..+4) bounds; no additional ROM/RAM/graphics or decoder-trap access'


def verify_attract_instructions(enabled, asm):
    """Validate source-described help records in the reviewed physical6J mirror."""
    specification=json.loads((asm/'attract-instructions.json').read_text())
    if specification['hold_frames']!=900 or specification['reveal_frames']!=45 or specification['entry']!=0xb55e:
        raise ValueError('Attract instructions require one illustrated sheet at B55E with paced reveals')
    high_scores=json.loads((asm/'manifest.json').read_text()).get('high_scores')
    gate_ok=enabled[0x0471]==0xc3 if high_scores else enabled[0x0471:0x0474]==bytes.fromhex('3a014f')
    if enabled[0x3e88:0x3e8a]!=bytes.fromhex('7104') or not gate_ok:
        raise ValueError('Attract instructions must hook only native stage10 after Ms Pac animation')
    if enabled[0x3ec9:0x3ed0]!=bytes.fromhex('af32144ec37c05'):
        raise ValueError('Original attract demo entry must remain intact')
    if enabled[0xb54e:0xb55b]!=bytes.fromhex('c308bb1027e80364000a000100') or enabled[0xbb08:0xbb2e]!=bytes.fromhex('dde5dd21c84f1151b50605c51a4f131a47133eff3cb7ed4230fa09dd7700dd23c110e8dde1c9'):
        raise ValueError('Retain the original bounded bonus formatter through its fixed B54E entry and audited HIGH BB08 body')
    cursor=0xb55e
    for line in specification['lines']:
        text=line['text']
        if any(c not in " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'!" for c in text):
            raise ValueError('Help text must use the reviewed native font')
        x,y=line['x'],line['y']
        if x%8 or y%8 or not (0<=x and x+8*len(text)<=224 and 16<=y<=264):
            raise ValueError('Help text leaves the cleared playfield')
        offset=((29-x//8)<<5)+(y//8-2)
        tag=line['visual']|(0x80 if line['delay']==1 else 0)
        glyphs=bytes(0x40 if c==' ' else 0x27 if c=="'" else 0x5b if c=='!' else ord(c) for c in text)
        record=bytes([tag])+offset.to_bytes(2,'little')+glyphs+bytes([0x2f,line['color']|0x80])
        if line['record']!=cursor or enabled[cursor:cursor+len(record)]!=record:
            raise ValueError('Help record/source metadata mismatch')
        cursor+=len(record)
    if enabled[cursor]!=0xff:raise ValueError('Help sheet lacks its terminator')
    cursor+=1
    if cursor!=specification['data_end'] or cursor>0xb626:
        raise ValueError('Help data overlaps the preserved Act6 actor positions')
    return f'Attract instructions: nine draw-only native records at B55E-B624, including TIME BONUS FOR / COMPLETING LEVELS FAST;45-frame reveals/900-frame hold; {cursor-0xb400}/677 bytes at B400; original bounded bonus formatter through B54E trampoline/HIGH BB08-BB2F audited inactive history copy; fixed Act6 tables at B626; legacy0471-057B controller/retired4F01-07 RAM/native demo retained; no graphics/PROM changes'


def seven_zip(arguments, output, log_name):
    executable=resolve(config()['seven_zip'])
    if not executable.is_file():
        raise ValueError('7-Zip executable is missing: '+str(executable))
    process=subprocess.run([str(executable),*arguments],capture_output=True,text=True)
    write(output/log_name,process.stdout+process.stderr)
    if process.returncode:
        raise ValueError('7-Zip failed; see '+str(output/log_name))
    return process.stdout


def archive_entries(archive, output, log_name):
    listing=seven_zip(['l','-slt','-ba',str(archive)],output,log_name)
    entries={}
    for block in listing.replace('\r\n','\n').split('\n\n'):
        fields=dict(line.split(' = ',1) for line in block.splitlines() if ' = ' in line)
        if 'Path' not in fields or not fields.get('CRC'):
            continue
        name=fields['Path'].replace('\\','/')
        if name in entries:
            raise ValueError('Duplicate archive entry: '+name)
        entries[name]={'size':int(fields['Size']),'crc':fields['CRC']}
    if not entries:
        raise ValueError('Archive contains no file entries')
    return entries


def game_archive_replacements(chips, assets, names, template_entries):
    """Keep the merged layout: shared chips at root, fast 6F in its clone folder."""
    if names.get('pacman.6f')!='pacfast.6f':
        raise ValueError('The merged speedup target requires the pacfast.6f alias')
    replacements={('mspacmnf/pacfast.6f' if name=='pacman.6f' else name):data
                  for name,data in {**chips,**assets}.items()
                  if name not in ('82s126.1m','82s126.3m')}
    expected={'mspacmnf/pacfast.6f','pacman.6e','pacman.6h','pacman.6j',
              'u5','u6','u7','5e','5f','82s123.7f','82s126.4a'}
    if set(replacements)!=expected or not expected.issubset(template_entries):
        raise ValueError('Merged template must contain all 11 existing speedup/shared replacement paths')
    return replacements


def verify_merged_members(before, after, replacements):
    if set(after)!=set(before):
        raise ValueError('Merged package must retain exactly every original member path')
    if any(before[name]!=after[name] for name in before if name not in replacements):
        raise ValueError('An unrelated original variation member was changed')


def make_game_archive(chips, assets, names, output):
    """Rebuild the complete original merged archive; overwrite existing paths only."""
    source=resolve(config()['deployment']['template']).resolve()
    before=archive_entries(source,output,'package-template-list.log')
    replacements=game_archive_replacements(chips,assets,names,before)
    archive=output/'mame-roms/mspacman.7z'
    archive.parent.mkdir(parents=True,exist_ok=True)
    if archive.resolve()==source: raise ValueError('Output must not overwrite the immutable template')
    if any((archive.parent/name).exists() for name in ('mspacman.zip','mspacmnf.zip','mspacmnf.7z','mspacmnf','mspacman')):
        raise ValueError('Package directory contains a shadowing ROM set')
    temporary=archive.with_name('mspacman.packaging.7z')
    temporary.unlink(missing_ok=True)
    try:
        with tempfile.TemporaryDirectory(prefix='package-',dir=output) as directory:
            staging=Path(directory)/'input'
            seven_zip(['x','-y','-o'+str(staging),str(source)],output,'package-template-extract.log')
            original_files={path.relative_to(staging).as_posix() for path in staging.rglob('*') if path.is_file()}
            if original_files!=set(before): raise ValueError('Extracted template differs from its member listing')
            original_directories={path.relative_to(staging).as_posix() for path in staging.rglob('*') if path.is_dir()}
            # Retain hashes only for preserved entries. Our modified CPU outputs
            # were already assembled/validated without consulting original CPUs.
            preserved={name:hashlib.sha256((staging/name).read_bytes()).hexdigest()
                       for name in before if name not in replacements}
            for name,data in replacements.items():
                (staging/name).chmod((staging/name).stat().st_mode|stat.S_IWRITE)
                (staging/name).write_bytes(data)
            process=subprocess.run([str(resolve(config()['seven_zip'])),'a','-t7z','-m0=LZMA','-mx=9',
                                    '-mtm=off','-mtc=off','-mta=off',str(temporary),'*'],
                                   cwd=staging,capture_output=True,text=True)
            write(output/'package-create.log',process.stdout+process.stderr)
            if process.returncode: raise ValueError('Could not create merged mspacman.7z; see package-create.log')
            seven_zip(['t',str(temporary)],output,'package-integrity.log')
            entries=archive_entries(temporary,output,'package-list.log')
            verify_merged_members(before,entries,replacements)
            verified=Path(directory)/'verified'
            seven_zip(['x','-y','-o'+str(verified),str(temporary)],output,'package-extract.log')
            if {path.relative_to(verified).as_posix() for path in verified.rglob('*') if path.is_dir()}!=original_directories:
                raise ValueError('Original variation folder structure changed')
            if any((verified/name).read_bytes()!=data for name,data in replacements.items()):
                raise ValueError('Archived replacement differs from its source-built physical image')
            if any(hashlib.sha256((verified/name).read_bytes()).hexdigest()!=digest for name,digest in preserved.items()):
                raise ValueError('Preserved original variation bytes changed during packaging')
        temporary.replace(archive)
        report={'layout':'original merged mspacman.7z layout','driver':'mspacmnf',
                'template':str(source),'template_entry_count':len(before),'entry_count':len(entries),
                'original_structure_preserved':True,'variation_folders':sorted(original_directories),
                'replaced_entries':sorted(replacements),'preserved_entries':len(preserved),
                'preserved_members':preserved,
                'members':{name:{'size':len(data),'sha256':hashlib.sha256(data).hexdigest()}
                           for name,data in sorted(replacements.items())},
                'integrity_test':'passed','extracted_bytes_match':True,
                'other_archive_required':False,'loose_files_required':False}
        write(output/'package.json',report)
        return archive,report
    finally:
        temporary.unlink(missing_ok=True)


def make_flat_game_archive(chips, assets, output):
    """Standard mspacman names; keep the custom fast 6F bytes unchanged."""
    files={**chips,**assets}
    expected={name:size for name,_,size in CHIPS}
    expected.update(dict(ASSETS))
    if set(files)!=set(expected) or any(len(files[name])!=size for name,size in expected.items()):
        raise ValueError('Flat mspacman ZIP requires exactly thirteen complete ROM images')
    archive=output/'flat-roms/mspacman.zip'
    archive.parent.mkdir(parents=True,exist_ok=True)
    temporary=archive.with_suffix('.packaging.zip')
    try:
        with zipfile.ZipFile(temporary,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as package:
            for name,data in sorted(files.items()):
                item=zipfile.ZipInfo(name,date_time=(1980,1,1,0,0,0))
                item.compress_type=zipfile.ZIP_DEFLATED
                package.writestr(item,data)
        with zipfile.ZipFile(temporary) as package:
            if package.testzip() is not None or len(package.infolist())!=13 or set(package.namelist())!=set(expected):
                raise ValueError('Flat ZIP structure is invalid')
            for name,data in files.items():
                if package.read(name)!=data:raise ValueError('Flat ZIP ROM mismatch: '+name)
        temporary.replace(archive)
    finally:
        temporary.unlink(missing_ok=True)
    return archive


def driver_for_archive(archive):
    """Flat standard-set ZIPs use mspacman; historical merged tests use the fast clone."""
    return 'mspacman' if Path(archive).name=='mspacman.zip' else 'mspacmnf'


def driver_for_rompath(rompath):
    return 'mspacman' if (Path(rompath)/'mspacman.zip').is_file() else 'mspacmnf'


def archive_sha256(verification, archive):
    """The installed ZIP has a different container hash from the merged build."""
    deployed=verification.get('deployment',{})
    if deployed.get('archive') and Path(deployed['archive']).resolve()==Path(archive).resolve():
        return deployed['archive_sha256']
    return verification['archive_sha256']


def deploy_game_archive(archive, settings, output):
    target=resolve(settings['rom_directory']).resolve()
    if not target.is_dir():
        raise ValueError('MAME ROM destination does not exist: '+str(target))
    flat=settings.get('format')=='flat-mspacman'
    filename='mspacman.zip' if flat else 'mspacman.7z'
    destination=target/filename
    if archive.name!=filename or destination.resolve().parent!=target:
        raise ValueError('Deployment must target '+filename+' in the configured folder')
    backup_directory=(ROOT/'build/deployment-backup').resolve()
    backup_directory.mkdir(parents=True,exist_ok=True)
    state=backup_directory/('mspacman.zip.first-deployment.json' if flat else 'mspacman.first-deployment.json')
    if not state.exists():
        record={'recorded_utc':now(),'target':str(destination),'existed':destination.exists()}
        if destination.exists():
            backup=backup_directory/('mspacman.pre-build.zip' if flat else 'mspacman.pre-build.7z')
            with destination.open('rb') as src, backup.open('xb') as dst:
                shutil.copyfileobj(src,dst)
            record['backup']=str(backup)
        write(state,record)
    else:
        record=json.loads(state.read_text())
        if Path(record['target']).resolve()!=destination.resolve():
            raise ValueError('Destination differs from the original backup record')
        if record.get('existed') and not Path(record['backup']).is_file():
            raise ValueError('First pre-build archive backup is missing; deployment refused')
    digest=hashlib.sha256(archive.read_bytes()).hexdigest()
    temporary=target/(filename+'.deploying')
    retired=[]
    old_mode=destination.stat().st_mode if destination.exists() else None
    try:
        shutil.copyfile(archive,temporary)
        if hashlib.sha256(temporary.read_bytes()).hexdigest()!=digest:
            raise ValueError('Deployment copy does not match the tested complete game archive')
        # Preserve conflicting legacy sets outside rompath before retiring them.
        # Resolve and check both endpoints before moving a directory on Windows.
        conflicts=('mspacman','mspacmnf.7z','mspacmnf','mspacman.7z','mspacmnf.zip') if flat else ('mspacman','mspacmnf.7z','mspacmnf')
        for name in conflicts:
            previous=target/name
            if not previous.exists(): continue
            saved=backup_directory/(name+'.retired-'+datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%f'))
            if previous.resolve().parent!=target or saved.resolve().parent!=backup_directory:
                raise ValueError('Legacy clone retirement path escapes its intended directory')
            shutil.move(str(previous),str(saved))
            retired.append({'original':str(previous),'backup':str(saved)})
        if old_mode is not None: destination.chmod(old_mode|stat.S_IWRITE)
        os.replace(temporary,destination)
    except Exception:
        if old_mode is not None and destination.exists(): destination.chmod(old_mode)
        for item in reversed(retired): shutil.move(item['backup'],item['original'])
        raise
    finally:
        temporary.unlink(missing_ok=True)
    for name in (() if flat else ('mspacmnf.zip','mspacman.zip')):
        obsolete_zip=target/name
        if obsolete_zip.exists():
            obsolete_zip.chmod(obsolete_zip.stat().st_mode|stat.S_IWRITE)
            obsolete_zip.unlink()
    retirement_state=backup_directory/'mspacmnf.legacy-retirements.json'
    history=json.loads(retirement_state.read_text()) if retirement_state.exists() else []
    if retired:
        history.append({'retired_utc':now(),'items':retired})
        write(retirement_state,history)
    return {'status':'passed','deployed_utc':now(),'archive':str(destination),'driver':driver_for_archive(archive),
            'archive_sha256':digest,'first_deployment_record':str(state),
            'backup':record.get('backup'),'retired_legacy_sets':retired,
            'legacy_retirement_record':str(retirement_state) if history else None}


def assemble_act6_overlay(asm,output,assembler):
    """Compile readable decoded source; caller verifies physical U7 agreement."""
    target=output/'act6-overlay.bin';target.unlink(missing_ok=True)
    run=subprocess.run([str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"act6-overlay.lst"}',f'--sym={output/"act6-overlay.sym"}',str(asm/'act6-overlay.asm')],capture_output=True,text=True)
    write(output/'act6-overlay.log',run.stdout+run.stderr)
    if run.returncode:raise ValueError('Act6 overlay assembly failed: '+run.stdout+run.stderr)
    data=target.read_bytes()
    expected=json.loads((asm/'manifest.json').read_text())['act6']['overlay']['size']
    if len(data)!=expected:raise ValueError('Decoded U7 overlay size differs from manifest')
    return data


def build(args):
    tree=ROOT/'src'/args.tree
    asm=tree/'asm'
    output=tree/'build'
    output.mkdir(parents=True,exist_ok=True)
    # A failed build cannot leave a previous package looking current.
    archive=None
    game_archive=output/'mame-roms/mspacman.7z'
    game_archive.unlink(missing_ok=True)
    report=output/'verification.json'
    # Remove packages left by an earlier target choice as well.
    for previous in (output/'roms').glob('*.zip'):
        previous.unlink()
    write(report,{'status':'running' ,'created_utc':now(),'tree':args.tree})
    try:
        manifest=json.loads((asm/'manifest.json').read_text(encoding='utf-8-sig'))
        hybrid_data=None
        if manifest.get('hybrid_maze_cycle'):
            module_path=Path(__file__).with_name('generate_hybrid_mazes.py')
            specification=importlib.util.spec_from_file_location('hybrid_source_generation',module_path)
            hybrid=importlib.util.module_from_spec(specification);specification.loader.exec_module(hybrid)
            hybrid_data,hybrid_bins,hybrid_art=hybrid.generate(asm)
            hybrid.emit(hybrid_data,hybrid_bins,hybrid_art,False,asm=asm,root=ROOT,check_tests=False)
        driver=manifest.get('driver','mspacman')
        if driver not in ('mspacman','mspacmnf'):
            raise ValueError('Unreviewed MAME target: '+driver)
        archive=output/('roms/'+driver+'.zip')
        check_layout(manifest)
        assembler=resolve(args.assembler or config()['assembler'])
        if not assembler.is_file():
            raise ValueError('Assembler missing; run tools/Get-Sjasmplus.ps1 or pass --assembler')
        chips={}
        decoded_sources={}
        for chip in manifest['chips']:
            name=chip['name']
            decoded_u6=chip.get('source_encoding')=='u6-decoded'
            decoded_u5=chip.get('source_encoding')=='u5-decoded'
            check_source_layout(asm/chip['source'],0x8800 if decoded_u6 else chip['loader_origin'])
            binary=output/'chips'/(name+'.decoded' if decoded_u6 or decoded_u5 else name)
            binary.parent.mkdir(parents=True,exist_ok=True)
            # A new raw file and listing are generated from each independent chip.
            binary.unlink(missing_ok=True)
            compensation=manifest.get('checksum_compensation',{}).get(name)
            definitions={}
            if compensation:
                if compensation['offset']!=chip['size']-2 or len(compensation['defines'])!=2:
                    raise ValueError('Only reviewed final even/odd checksum slots are supported')
                definitions={key:0 for key in compensation['defines']}
            def assemble(pass_number):
                command=[str(assembler),'--nologo','--syntax=abf',f'--raw={binary}',
                         f'--lst={output/(name+".lst")}',f'--sym={output/(name+".sym")}']
                command += [f'-D{key}={value}' for key,value in definitions.items()]
                command.append(chip['source'])
                result=subprocess.run(command,cwd=asm,text=True,capture_output=True)
                write(output/(name+f'.pass{pass_number}.assembly.log'),result.stdout+result.stderr)
                if result.returncode:
                    raise ValueError(f'Assembler failed for {name}: {result.stdout}{result.stderr}')
                return binary.read_bytes()
            data=assemble(1)
            if compensation:
                for lane,key in enumerate(compensation['defines']):
                    definitions[key]=(-sum(data[lane:-2:2]))&255
                data=assemble(2)
                if list(data[-2:])!=list(definitions.values()):
                    raise ValueError('Final listing/image compensation mismatch')
                write(output/(name+'.checksum.json'),{'passes':2,'definitions':definitions,
                      'even_sum':sum(data[0::2])&255,'odd_sum':sum(data[1::2])&255})
            chips[name]=encode_u6(data) if decoded_u6 else encode_u5(data) if decoded_u5 else data
            if decoded_u6 or decoded_u5:
                decoded_sources[name]=data
                (output/'chips'/name).write_bytes(chips[name])
        character_patch=None
        character_settings=manifest.get('character_patch')
        if character_settings:
            offset=character_settings['offset']
            expected_size=character_settings['size']
            if (offset,expected_size)!=(0x160,144):
                raise ValueError('Only reviewed blank glyphs 16-1E are assigned to custom intermissions')
            source=asm/character_settings['source']
            check_source_layout(source,offset)
            target=output/'assets/missy-glyphs.bin'
            target.parent.mkdir(exist_ok=True)
            target.unlink(missing_ok=True)
            command=[str(assembler),'--nologo','--syntax=abf',f'--raw={target}',
                     f'--lst={output/"missy-glyphs.lst"}',str(source)]
            assembled=subprocess.run(command,cwd=asm,text=True,capture_output=True)
            write(output/'missy-glyphs.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:
                raise ValueError('Missy character assembly failed: '+assembled.stdout+assembled.stderr)
            character_patch=target.read_bytes()
            if len(character_patch)!=expected_size:
                raise ValueError('Character source must assemble to exactly nine 16-byte glyphs')
        palette_patch=None
        palette_settings=manifest.get('palette_patch')
        if palette_settings:
            if (palette_settings['offset'],palette_settings['size'])!=(8,4):
                raise ValueError('Only unused palette02 is assigned to Surprise')
            source=asm/palette_settings['source']
            check_source_layout(source,8)
            target=output/'assets/surprise-palette.bin'
            target.parent.mkdir(exist_ok=True)
            target.unlink(missing_ok=True)
            command=[str(assembler),'--nologo','--syntax=abf',f'--raw={target}',
                     f'--lst={output/"surprise-palette.lst"}',str(source)]
            assembled=subprocess.run(command,cwd=asm,text=True,capture_output=True)
            write(output/'surprise-palette.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:
                raise ValueError('Surprise palette assembly failed: '+assembled.stdout+assembled.stderr)
            palette_patch=target.read_bytes()
            if palette_patch!=bytes((0,5,7,9)):
                raise ValueError('Surprise palette must retain transparent0 and existing cyan/orange/yellow colors')
        risk_palette_patch=None
        risk_settings=manifest.get('risk_palette_patch')
        if risk_settings:
            if (risk_settings['offset'],risk_settings['size'])!=(0x4c,4):raise ValueError('Only reserved palette13 may color the Galaxian question corner')
            source=asm/risk_settings['source'];check_source_layout(source,0x4c)
            target=output/'assets/risk-palette.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            command=[str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"risk-palette.lst"}',str(source)]
            assembled=subprocess.run(command,cwd=asm,text=True,capture_output=True)
            write(output/'risk-palette.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Risk palette assembly failed: '+assembled.stdout+assembled.stderr)
            risk_palette_patch=target.read_bytes()
            if risk_palette_patch!=bytes((0,1,9,15)):raise ValueError('Risk palette must preserve native red/yellow and add stock white')
        blink_patch=None
        blink_settings=manifest.get('ghost_blink_graphics')
        if blink_settings:
            source=asm/blink_settings['source'];check_source_layout(source,0xe40)
            target=output/'assets/ghost-blink.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            command=[str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"ghost-blink.lst"}',str(source)]
            assembled=subprocess.run(command,cwd=asm,text=True,capture_output=True)
            write(output/'ghost-blink.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Ghost blink assembly failed: '+assembled.stdout+assembled.stderr)
            blink_patch=target.read_bytes()
            if len(blink_patch)!=128:raise ValueError('Ghost blink sprite strip must be128 bytes')
        if manifest.get('stock_color_proms') and any(manifest.get(k) for k in ('palette_patch','risk_palette_patch','ghost_blink_colors')):
            raise ValueError('Stock color PROMs cannot be combined with color PROM patches')
        if manifest.get('stock_color_proms'):
            for retired in ('surprise-palette.bin','risk-palette.bin','ghost-blink-colors.bin'):
                (output/'assets'/retired).unlink(missing_ok=True)
        blink_colors=None
        color_settings=manifest.get('ghost_blink_colors')
        if color_settings:
            source=asm/color_settings['source'];check_source_layout(source,0)
            target=output/'assets/ghost-blink-colors.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            command=[str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"ghost-blink-colors.lst"}',str(source)]
            assembled=subprocess.run(command,cwd=asm,text=True,capture_output=True)
            write(output/'ghost-blink-colors.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Blink color assembly failed: '+assembled.stdout+assembled.stderr)
            blink_colors=target.read_bytes()
            if blink_colors!=GHOST_BLINK_COLORS:raise ValueError('Blink colors must use reviewed deeper bodies and contrasting eyelid colors')
        hud_patch=None
        hud_settings=manifest.get('hud_meter_graphics')
        if hud_settings:
            source=asm/hud_settings['source'];check_source_layout(source,0)
            target=output/'assets/hud-meters.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            command=[str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"hud-meters.lst"}',str(source)]
            assembled=subprocess.run(command,cwd=asm,text=True,capture_output=True)
            write(output/'hud-meters.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('HUD meter assembly failed: '+assembled.stdout+assembled.stderr)
            hud_patch=target.read_bytes()
            if len(hud_patch)!=112:raise ValueError('HUD meter source must emit seven16-byte glyphs')
        centered_hud=None
        if manifest.get('centered_hud_graphics'):
            settings=manifest['centered_hud_graphics'];source=asm/settings['source'];check_source_layout(source,0)
            target=output/'assets/hud-centered.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            assembled=subprocess.run([str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"hud-centered.lst"}',str(source)],cwd=asm,text=True,capture_output=True)
            write(output/'hud-centered.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Centered HUD assembly failed: '+assembled.stdout+assembled.stderr)
            centered_hud=target.read_bytes()
            if len(centered_hud)!=224:raise ValueError('Centered HUD must emit fourteen exact tiles')
        clearing_graphics=None
        if manifest.get('clearing_bonus_graphics'):
            settings=manifest['clearing_bonus_graphics'];source=asm/settings['source'];check_source_layout(source,0)
            target=output/'assets/clearing-bonus.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            assembled=subprocess.run([str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"clearing-bonus.lst"}',str(source)],cwd=asm,text=True,capture_output=True)
            write(output/'clearing-bonus.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Clearing readout assembly failed: '+assembled.stdout+assembled.stderr)
            clearing_graphics=target.read_bytes()
            if len(clearing_graphics)!=112:raise ValueError('Clearing readout must emit seven exact tiles')
        help_scores=None
        if manifest.get('help_score_graphics'):
            settings=manifest['help_score_graphics']
            source=asm/settings['source'];check_source_layout(source,0)
            target=output/'assets/help-scores.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            assembled=subprocess.run([str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"help-scores.lst"}',str(source)],cwd=asm,text=True,capture_output=True)
            write(output/'help-scores.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Help score assembly failed: '+assembled.stdout+assembled.stderr)
            help_scores=target.read_bytes()
            if len(help_scores)!=336 or settings['size']!=336:raise ValueError('Help artwork must emit21 exact character tiles')
        challenge_graphics=None
        if manifest.get('attract_challenge_graphics'):
            settings=manifest['attract_challenge_graphics']
            if (settings['offset'],settings['size'])!=(0x260,16):
                raise ValueError('Attract question mark must use only reviewed glyph26')
            source=asm/settings['source'];check_source_layout(source,0x260)
            target=output/'assets/attract-question.bin';target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            assembled=subprocess.run([str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"attract-question.lst"}',str(source)],cwd=asm,text=True,capture_output=True)
            write(output/'attract-question.assembly.log',assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Attract question mark assembly failed: '+assembled.stdout+assembled.stderr)
            challenge_graphics=target.read_bytes()
            if len(challenge_graphics)!=16:raise ValueError('Attract question mark must emit16 source-built bytes')
        hybrid_graphics=[]
        for settings in manifest.get('hybrid_wall_graphics',[]):
            if (settings['offset'],settings['size'])not in ((0xc80,96),(0xf60,64)):
                raise ValueError('Unreviewed hybrid wall graphics allocation')
            source=asm/settings['source'];check_source_layout(source,settings['offset'])
            name=source.stem;target=output/'assets'/(name+'.bin');target.parent.mkdir(exist_ok=True)
            assembled=subprocess.run([str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/(name+".lst")}',str(source)],cwd=asm,text=True,capture_output=True)
            write(output/(name+'.assembly.log'),assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Hybrid wall artwork assembly failed: '+assembled.stdout+assembled.stderr)
            data=target.read_bytes()
            if len(data)!=settings['size']:raise ValueError('Hybrid wall artwork capacity mismatch')
            hybrid_graphics.append((settings,data))
        bonus_patches=[]
        for settings in manifest.get('bonus_graphics',[]):
            source=asm/settings['source'];check_source_layout(source,settings['offset'])
            name=settings['name'];target=output/'assets'/(name+'.bin')
            target.parent.mkdir(exist_ok=True);target.unlink(missing_ok=True)
            command=[str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/(name+".lst")}',str(source)]
            assembled=subprocess.run(command,cwd=asm,text=True,capture_output=True)
            write(output/(name+'.assembly.log'),assembled.stdout+assembled.stderr)
            if assembled.returncode:raise ValueError('Bonus graphic assembly failed: '+assembled.stdout+assembled.stderr)
            data=target.read_bytes()
            if len(data)!=settings['size']:raise ValueError('Bonus source capacity mismatch: '+name)
            bonus_patches.append((settings,data))
        act6_overlay=None
        act6_graphics=None
        if manifest.get('act6'):
            check_source_layout(asm/'act6-overlay.asm',0x3818)
            act6_overlay=assemble_act6_overlay(asm,output,assembler)
            settings=manifest['act6_graphics']
            if [g['glyph'] for g in settings['glyphs']]!=[0x27,0x11,0x1f,0x2f,0x77,0x8f] or settings['size']!=96:
                raise ValueError('Act6 art must occupy only six audited zero-write glyphs')
            source=asm/settings['source'];check_source_layout(source,0)
            target=output/'assets/act6-glyphs.bin';target.unlink(missing_ok=True)
            run=subprocess.run([str(assembler),'--nologo','--syntax=abf',f'--raw={target}',f'--lst={output/"act6-glyphs.lst"}',str(source)],capture_output=True,text=True)
            write(output/'act6-glyphs.log',run.stdout+run.stderr)
            if run.returncode:raise ValueError('Act6 art assembly failed: '+run.stdout+run.stderr)
            act6_graphics=target.read_bytes()
            if len(act6_graphics)!=96:raise ValueError('Act6 art must emit six exact16-byte glyphs')
        if manifest.get('startup_grid_graphics'):
            grid=manifest['startup_grid_graphics']
            if [e['glyph']for e in grid['glyphs']]!=list(range(0x3c,0x40)):
                raise ValueError('Preserve every native startup grid glyph3C-3F')
        disabled,enabled=decode(chips)
        checks=structural(chips,disabled,enabled)
        if manifest.get('high_scores'):
            import high_scores
            checks.append(high_scores.verify(asm,output,assembler,chips,enabled))
            hss_helpers=json.loads((output/'high-scores-structure.json').read_text())['helpers']
        if manifest.get('attract_challenge'):
            if enabled[0x3e86:0x3e88]!=bytes.fromhex('1a3b') or enabled[0x3497:0x349c]!=bytes.fromhex('0e54c39c34'):
                raise ValueError('Attract challenge must hook only stage0F and preserve native Ms.Pac-Man animation')
            if enabled[0x3b1a:0x3b2a]!=bytes.fromhex('3a094dfe71c29734cd9734c3f43c0000') or enabled[0x3cf4:0x3d00]!=bytes.fromhex('21083bcd622c21e03cc3622c'):
                raise ValueError('Attract challenge must draw once on the native X113->114 stop')
            if enabled[0x3cde:0x3ce0]!=bytes(2):raise ValueError('Retain live empty sound stream terminators3CDE/3CDF')
            for line in manifest['attract_challenge']['lines']:
                x,y=line['x'],line['y'];header=((29-x//8)*32+y//8-2).to_bytes(2,'little')
                text=bytes(0x40 if c==' ' else 0x26 if c=='?' else ord(c) for c in line['text'])
                expected=header+text+bytes.fromhex('2f8f2f80');start=line['record']
                if enabled[start:start+len(expected)]!=expected:raise ValueError('Attract challenge text/position metadata mismatch')
            checks.append('Attract challenge: stage0F only; native3497 unchanged; draw once at X113->114; two native white lines centered at x128,y184/200; no new RAM/I/O; retired U7 history3B08-29 and empty padding3CE0-FF; live3CDE/DF terminators retained; source-built guarded glyph26 question mark')
        if manifest.get('act6'):
            finale=manifest['act6']
            if (finale['completed_board'],finale['bonus_points'],finale['native_award_points'],finale['award_frames'],finale['music_ticks'])!=(54,100000,5000,20,1280):
                raise ValueError('Act6 must finish board54 with twenty native5000 awards and normal1280-tick Chase')
            for address,expected in ((0x0706,'f204'),(0x0a6d,'5805'),(0x0558,'3ace4fb7ca8bb7fa2ab3'),(0xb789,'180c3a134efe35c26f0ac30fb300'),
                                     (0x04f2,'3ace4fe640ca7c0acd18b4c31ebe'),(0x0456,'3e0632044ec90000' if manifest.get('high_scores') else '3e0632044ec34009'),
                                     (0xb30f,'3e8032ce4f0e0ccd1f36219038cdde943e0632ac423e1632ac46c9'),
                                     (0xb418,'c3bc38' if manifest.get('high_scores') else 'c3bc380000000000'),(0xbe1e,'32144ec349be'),(0xbe49,'32154ec35604'),
                                     (0xbcf9,'110050c3652a'),(0x21fa,'32cc4ec3fa2f'),(0x2ffa,'32dc4ec9'),
                                     (0x2d62,'c37016'),(0x1670,'3ace4fb7ca4e3605c50602dfc1c3722d'),
                                     (0x2dc6,'cdb095'),(0x95b0,'c54f3ace4fb779280187dd770cc1c9'),
                                     (0x97e3,'20012203240526072d091909'),(0xb374,'3a024fe63ffe203802ee3f'),
                                     (0xb3da,'3a094eb711fd4328021eea217a4206081acdbdb71b10f9c9' if manifest.get('high_scores') else '3a094eb711fc4328021ee9215a4206061acdbdb71b10f9c9')):
                expected=bytes.fromhex(expected)
                if enabled[address:address+len(expected)]!=expected:raise ValueError(f'Act6 hook/allocation mismatch at{address:04X}')
            # The adjacent direction tables are LIVE in service/attract. Only
            # the independently audited physical6J330F-33FF copy is reclaimed.
            if chips['pacman.6j'][0x2ff:0x30f]!=bytes.fromhex('00ff01000001ff0000ff01000001ff00'):
                raise ValueError('Retain live physical6J32FF-330E direction tables')
            if enabled[0x3818:0x3818+len(act6_overlay)]!=act6_overlay:
                raise ValueError('Act6 physical U7 differs from readable decoded overlay; regenerate source')
            if enabled[0x38bc:0x38d6]!=bytes.fromhex('af32ce4f32004fcd7526cd0024214c380600cd622ccddab3afc9'):
                raise ValueError('Act6 game over must retire/hide actors, clear old tiles, redraw only final score and return zero for lives')
            checks.append('Act6 game-over cleanup: B418->38BC in separately audited U7 tail38BC-38DB; retire4FCE/4F00 before native2675/2400, draw only FINAL SCORE record384C and copy winning score viaB3DA, return A0 for existing life retirement; native0940 owns GAME OVER/credits/opponent continuation; no new RAM/I/O/graphics or decoder-trap access')
            if enabled[0xb32a:0xb343]!=bytes.fromhex('2a0c4f7dfe8b200423220c4ffe94ca43b3fe93caf2b3c3a334'):
                raise ValueError('Act6 must run native six-channel clapper and skip only F7 title erase')
            if enabled[0xb3ab:0xb3da]!=bytes.fromhex('3a024fc614e67f1e27fe203805fe6038082f0f0f0fe603180c0f0f0fe60321b438d75f3e0316402152420e18cd9c38'):raise ValueError('Act6 baby must rise, hold for two spins, then descend upright')
            cursor=0x3818
            for line in finale['lines']:
                x,y,text=line['x'],line['y'],line['text']
                if x<0 or x+len(text)*8>224 or y%8 or not 32<=y<=264:raise ValueError('Act6 text exceeds visible playfield')
                header=(((232-x)//8)*32+(y-16)//8).to_bytes(2,'little')
                data=bytes(0x40 if c==' ' else int(c) if c.isdigit() else {'.':0x25,'!':0x5b,',':0x77,':':0x8f}.get(c,ord(c)) for c in text)
                record=header+data+bytes.fromhex('2f8f')
                if enabled[cursor:cursor+len(record)]!=record:raise ValueError('Act6 text metadata differs from native-font source')
                cursor+=len(record)
            if cursor!=0x388f or enabled[cursor]!=0:raise ValueError('Act6 text overlaps intro/animation helper')
            for address,expected in ((0xbde0,'fe12d8110a00fe24'),(0xbe2f,'fe12'),(0xbe35,'fe24')):
                if enabled[address:address+len(bytes.fromhex(expected))]!=bytes.fromhex(expected):raise ValueError('Speed/HUD tiers must change at boards19 and37')
            checks.append('Act6: native six-channel ACT6/THE END clapper; shared natural/rack board54 owner4FCE,20x5000 native BCD awards,1280-tick normal Chase; current-player final score below9-character cast (eight digits with HSS); all four family jump, baby rises upright32 frames, holds24px high for64 frames completing two spins, then descends upright32 frames in128-frame cycles; native2195/0940 winner-only handoff; bounded high6J330F-33FF and audited unused U7 text3818-38BB; six retired5E glyphs27/11/1F/2F/77/8F; native startup grid3C-3F retained; live32FF tables/decoder traps retained')
        if args.tree=='mspac-is-back':
            if enabled[0x0837:0x083a]!=bytes.fromhex('c34021') or enabled[0x0e62:0x0e65]!=bytes.fromhex('c33021') or enabled[0x2130:0x2145]!=bytes.fromhex('f53a044efe03cc00bcf1210101c3650eedb0c305bc'):
                raise ValueError('Reversals require fixed opening setup and recurring random selection after timed matches')
            if enabled[0x2108:0x210b]!=bytes.fromhex('c33534') or enabled[0x2120:0x2128]!=bytes.fromhex('0f3c32a04d32b74d'):
                raise ValueError('Random reversal helper must retain enabled ActI bypass and2120 decoder trap')
            if enabled[0x2195:0x219e]!=bytes.fromhex('f745000021044e34c9'):
                raise ValueError('Random reversal helper overlaps shared intermission finish2195')
            if enabled[0xbc00:0xbc50]!=bytes.fromhex('f53e011802f5afc547d5e53a004efe03203921a40110283a134e215406fe053811217404fe09380a21d002fe123803212c01ed5fe607113c002804471910fd22864d22884d21000022c24de1d1c1f1c9'):
                raise ValueError('Reversal setup must install420 ticks; recurring picker must retain board-tier ranges')
            if enabled[0x0e46:0x0e49]!=bytes.fromhex('cd50bc') or enabled[0xbc50:0xbc70]!=bytes.fromhex('22c24df57cb720167dfef020113a004efe03200a3ac14db720043c32c14df1c9') or (not manifest.get('freeplay_attract') and enabled[0xbc70:0xbc80]!=bytes(16)):
                raise ValueError('Pursuit must begin with the opening warning at240 unpaused game ticks')
            if enabled[0x0779:0x077c]!=bytes.fromhex('cdf0bd') or enabled[0x97e0:0x97e3]!=bytes.fromhex('c3c0bd'):
                raise ValueError('Board duration and exact16-bit cadence must use reviewed HIGH6J helpers')
            if enabled[0xbdf0:0xbe1e]!=bytes.fromhex('f5d53a134e210100fe1b301c1178006bfe12301419fe09300f19fe05300a19fe03300519b720011922bd4dd1f1c9'):
                raise ValueError('Board energizers must retain6/5/4/3/2/1 seconds through27 and reverse-only sentinel from28')
            checks.append('Board table:0779 calls BDF0 for6/5/4/3/2/1sec on1/2-3/4-5/6-9/10-18/19-27 and native sentinel1 from28; compact120-unit additions preserve AF/DE and fixedBDF0-BE1D allocation;97D0 uses16-bit4FC0/1 phase and4FC2 board;BDC0-BE4E helpers disjoint from maze pool ending BDBF; Elroy/native movement masks retained')
            checks.append('Reversals: HIGH BC05 sets opening420-tick deadlines after native LDIR2140;0E46->BC50 starts pursuit at240 unpaused ticks; mixed-speed warning starts at324, without reversing/rerolling; every timed match2130 uses BC00 for27..34sec on1..5,19..26 on6..9,12..19 on10..18,5..12 on19+; native reversal flags retained, no new RAM;2120 trap/2195 finish and low U7 music retained; HIGH-only helper ends before BC80')
        if manifest.get('stage_hud'):
            expected={'fruit_slots':1,'stage_label':'STAGE','meter_cells':4,'speed_track_pixels':21,'energy_track_pixels':24,'overlay_start':0x38d6,'overlay_end':0x390a}
            if manifest['stage_hud']!=expected:raise ValueError('Stage HUD metadata differs from the approved fixed layout')
            for address,value in ((0x1a70,'cdd638'),(0x38d6,'c5ef1b00c1c3e881'),(0x81e8,'2abd4dc9'),(0x38de,'3a134efe09da3e803de60311ed38c97c147d177e167f09'),(0x38f5,'21064001e93c110f050a03cd68b61520f8c3b081'),(0x81b0,'3a134e3ccd442c4f0f0f0f0fc36887'),(0x8768,'e60f2e25c37080'),(0x8043,'e60fc368b6'),(0x8070,'cd68b679c34380'),(0xb668,'77cbd473cb942dc9'),(0x2c13,'c3f538')):
                raw=bytes.fromhex(value)
                if enabled[address:address+len(raw)]!=raw:raise ValueError(f'Stage HUD helper mismatch at{address:04X}')
            for address,value in ((0x2170,3),(0x228b,24),(0xb644,0x2b),(0xbe28,8),(0xbe2e,13),(0xbe34,18),(0xbe3a,21),(0xbfef,30)):
                if enabled[address]!=value:raise ValueError(f'Wider meter constant mismatch at{address:04X}')
            checks.append('Stage HUD:one full-size stage bonus with question-mark maxima from10 atx160..175;STAGE01-54 atx184..223/two rows;overall4E13;energizer38D6 queues existing1B and81E8 restores native HL duration;38DE selects fixed8060 or marked38ED pairs without touching gameplay RAM;no new RAM or per-frame polling;21/24px tracks atx88..151 with8px outer/6px internal gaps;live390A diagnostics and all decoder traps retained')
        if manifest.get('freeplay_attract'):
            for address,value in ((0x0401,'cdcdba'),(0xbacd,'3a6b4eb7200b3a4050e660ee60c8c370bc3a6e4ec9'),(0xbc70,'e121034e3601cd7526cd2c06c30704')):
                raw=bytes.fromhex(value)
                if enabled[address:address+len(raw)]!=raw:raise ValueError(f'Free-play attract gate mismatch at{address:04X}')
            if enabled[0x0404:0x0416]!=bytes.fromhex('a7280caf32044e32024e21004e34c9c35c3e'):
                raise ValueError('Free-play must retain native paid-credit transition/attract entry')
            checks.append('Free play:0401->HIGH BACD returns zero while Start bits5/6 are released, retaining native enabled0413 attract; pressed Start enters HIGH BC70 then native062C/0407, hides demo actors and uses mode2/state2 new-game setup without credit page05F3; paid credits/coins/continues/high score unchanged; only audited HIGH6J BACD-BAE1/BC70-BC7E padding, no new RAM or decode-trap fetches')
        if manifest.get('continue_screen'):
            expected={'seconds':10,'frames_per_second':60,'init':0xb92a,'tick':0xb957,'coin':0xba80,'ram_start':0x4fcf,'ram_end':0x4fd2,'high_spans':[[0xb92a,0xb9d2],[0xba4f,0xbae2]]}
            if manifest['continue_screen']!=expected:raise ValueError('Continue metadata differs from the reviewed physical allocation')
            for address,value in ((0x02df,'cd80ba'),(0x06cc,'57b9'),(0x0919,'3a004efe03c23e093a144eb7c23e09c33409cd00243e0632044ec9cd7526af32d04fc90000'),(0xb92a,('cd7526cd0024cd00053a094ec60347cd5e2c0605cd5e2ccd'+hss_helpers['CONTINUE_SCREEN'].to_bytes(2,'little').hex()+'3a4050e66032d14f210a3c22cf4f3e0ac3'+hss_helpers['CONTINUE_DIGITS'].to_bytes(2,'little').hex()) if manifest.get('high_scores') else 'cd7526cd0024cd00053a094ec60347cd5e2c0605cd5e2ccd4fba3a4050e66032d14f210a3c22cf4f3e0ac36aba'),(0xb957,'3ad04fb7ca2ab9cda12b'),(0xb992,'afcdb7b9'),(0xb9b7,'32cf4fcd'+hss_helpers['CONTINUE_SAVE'].to_bytes(2,'little').hex()+'cd0b2baf0604cfc3ec2a' if manifest.get('high_scores') else '32cf4fcd0b2baf7723772377ebc3af2a'),(hss_helpers['CONTINUE_DIGITS'] if manifest.get('high_scores') else 0xba6a,'cd442c213642'),(0xba80,'3a004efe0320153a044efe05200e3acf4fb72808e5210a3c22cf4fe13a6b4ec9')):
                raw=bytes.fromhex(value)
                if enabled[address:address+len(raw)]!=raw:raise ValueError(f'Continue helper mismatch at{address:04X}')
            checks.append('Continue: real last-life0919 gate; next-frame screen via state5/B957;10x60 video ticks; accepted debounced coin02DF resets count/divider only during offer; matching Start press edge spends one native BCD credit or free play; B9B7 clears only the accepting player BCD score selected by native2B0B (four bytes with HSS), saves qualifying runs with three blank initials before clearing and redraws both headers via native2AEC with HSS (native builds redraw via2AAF), keeping the separate HSS life flags; high score/opponent/extra-life flags/stage/timer/saved dots retained; configured lives restored/current-player state9 redraw; stage54 victory bypasses gate; three RAM bytes4FCF-D1 above stack; audited HIGH6J B92A-B9D1/BA4F-BAE1 only, LOW U7 diagnostics/Easter egg and physical startup stack table unchanged')
            if enabled[0xb8b6:0xb8bb]!=bytes.fromhex('c3c7b90000') or enabled[0xb9c7:0xb9d1]!=bytes.fromhex('3e40323340f1ef0001c9'):
                raise ValueError('Saved-maze redraw must blank only credit gap4033, restore AF and retain native task00/01')
            checks.append('Continue HUD: B8B6 tail-jumps B9C7 in existing audited padding; blank native credit ones digit4033 before saved-maze redraw for accepted continues and player handoffs; restore all registers/native task00/01; no score/credit/gameplay RAM changes; native life redraw replaces credit tens4034')
            if enabled[0x1aa1:0x1ab1]!=bytes.fromhex('c5d5cd7dbe47cd4b15d1c10000000000') or disabled[0x1aa1:0x1ab1]!=enabled[0x1aa1:0x1ab1]:
                raise ValueError('Energizers must refresh state-aware ghost frames before same-slice contact can pause rendering; preserve BC/DE, cabinet art and native palettes')
            checks.append('Returning eyes:1AA1-1AB0 reuses native154B state-aware frames during energizer pickup before1047 contact; existing returning ghosts retain20..27 instead of frightened1C during another ghost score popup; BC/DE preserved, no new ROM/RAM/assets, native0BD6 eye palette and house/speed paths retained')
        if hud_patch is not None:
            if enabled[0x0792:0x0795]!=bytes.fromhex('cdfd22') or enabled[0xbfe9:0xbfec]!=bytes.fromhex('2abd4d'):
                raise ValueError('HUD meters require loaded-difficulty hook and safe high-mirror duration helper')
            screen_clear=(enabled[0x0674:0x0677]==bytes.fromhex('cd9bbe') and enabled[0xbe9b:0xbea6]==bytes.fromhex('af21c34f0619cfef0000c9'if manifest.get('high_scores')else'af21c34f060fcfef0000c9'if manifest.get('continue_screen')else'af21c34f060ccfef0000c9')) if manifest.get('clearing_bonus') else enabled[0x0676]==0
            if enabled[0x2bfd:0x2bff]!=bytes.fromhex('0e01') or enabled[0x2b4b]!=0x1c or enabled[0x2b73]!=0x14 or enabled[0x2c00]!=8 or enabled[0x23de:0x23e0]!=bytes.fromhex('fd22') or not screen_clear:
                raise ValueError('HUD meters must keep five lives at left and one current bonus at right')
            if enabled[0x2110:0x2113]!=bytes.fromhex('211240') or enabled[0x1680:0x1683]!=bytes.fromhex('210e40'):
                raise ValueError('Keep the64px HUD group at x88..151 with8px margins beside lives and the current bonus')
            if enabled[0x2306:0x2309]!=bytes.fromhex('c32e2c') or enabled[0x2c2e:0x2c38]!=bytes.fromhex('3a044ed61ffe05d26d16') or enabled[0x2bf4:0x2bf7]!=bytes.fromhex('c39387'):
                raise ValueError('Cutscene HUD gate must suppress1F..23 in bypassed seven-fruit tail2C2E; retain enabled8793 history redirect')
            checks.append('HUD meters: cached approximate steps for33/50/60/70% boosts on21px speed track (8/13/18/21 filled;70% full);6sec reference on24px energy track (floor(full4DBD/30)); fixed64px group/8px outer margins/6px gap; initial READY; intermission1F..23 clear/24 restore; five lives/one live bonus/STAGE01-54;21px speed/24px energy tracks; no new RAM or per-frame polling')
        if manifest.get('clearing_bonus'):
            if manifest['clearing_bonus']!={'maximum_points':7500,'deadline_frames':4500,'step_points':100,'step_frames':60,'ram':'4FC3-4FCD','flash_half_period_frames':30}:
                raise ValueError('Clearing bonus metadata must match the reviewed assembly/timer allocation')
            for address,expected in ((0x06be,'cd13b7'),(0x08e5,'cd19b7'),(0x09e8,'0e020601cd16b7'),(0x09d9,'42'),(0x09f0,'45'),(0x24f3,'cd2004'),(0x0a90,'cdb0be'),(0x2d2e,'cde9b8'),(0xb8ff,'3a9c4ee6013dc83acd4fc9'),(0xbcf9,'110050c3652a'),(0xbb88,'4204030600030c00'),(0xbba0,'4120ff86fe1c0fff'),(0xb8bb,'219411b7ed523004210000c9113b00190e3ccddcb8545d2919292929192929c900')):
                if enabled[address:address+len(bytes.fromhex(expected))]!=bytes.fromhex(expected):
                    raise ValueError(f'Clearing bonus hook/data mismatch at {address:04X}')
            if enabled[0xbe9b:0xbebc]!=bytes.fromhex(('af21c34f0619'if manifest.get('high_scores')else'af21c34f060f'if manifest.get('continue_screen')else'af21c34f060c')+'cfef0000c93a094e87c6c36f264fc9cda6be360023360021134ec9'):
                raise ValueError('Clearing bonus must reset both players at a new game and only the clearing player on the next board')
            checks.append('Clearing bonus: 60Hz once/frame hook06BE, excluding4DA4 ghost-eaten pause/4DA5 death and non-active states; P1/P2 saturated16-bit clocks4FC3-6; natural-clear latch4FC7; scratch4FC8-CC/sound owner4FCD above downward4FC0 stack; whole100-point steps from7500 to0 at75 completed game seconds, matching the displayed floor(frames/60); 17sec always5800,18sec5700; fixedB8BB-B8DB allocation/sharedB8DC divide retained; native BCD/high-score/extra-life path; two upright rows with lowercase sec/pts!,240-tick flash hold; positive=three complete ORIGINAL Pac-Man dot sweeps via high BB8D repeat count3, zero=ORIGINAL Pac-Man death via preserved HIGH6J BB80; clear-only B8FF selector gives the original extra-life jingle priority over the clearing cue; ordinary Ms. Pac-Man sounds retained')
            checks.append('Clearing bonus allocations: high physical6J B713-B7CA audited duplicated text, B54E-B57F/B8BB-B909/BE9B-BEBD prior padding; BCF9-BCFF Act6 native5000 award in audited post-fruit padding; low6E051F-057B retired Pac-Man attract code; generated maze engine ends38BB; native U7 text, raw36A5 pointer table, diagnostics, sound streams and decoder traps retained')
        if centered_hud is not None:
            if enabled[0x21f7:0x21fa]!=bytes.fromhex('c350b6') or enabled[0x211a:0x211d]!=bytes.fromhex('c341b6'):
                raise ValueError('Centered HUD requires the reviewed two-row cell and speed-cap helpers')
            if enabled[0x0952:0x0955]!=bytes.fromhex('cd0005') or enabled[0x0500:0x0505]!=bytes.fromhex('2102400611') or enabled[0x2ba1:0x2ba6]!=bytes.fromhex('3a6e4efeff'):
                raise ValueError('Final game-over must clear bonus/stage/meters before the unchanged credit/free-play writer')
            checks.append('Centered HUD: exact8px art at y276..283 inside16px HUD;4px upper/lower padding;14 guarded legacy glyphs; bounded7-entry high-mirror mapper; original instruction art unchanged;0952 calls0500 once before native CREDIT/FREE PLAY, clearing34 video+34 color cells; READY restores both rows')
        if blink_patch is not None:
            if enabled[0x15b4:0x15bd]!=bytes.fromhex('cde615000000000000'):
                raise ValueError('Ghost blink publication hook missing')
            if enabled[0x1600:0x1608]!=bytes.fromhex('0afe043804161018'):
                raise ValueError('Ghost blink must preserve and skip decoder trap bytes1600-1607')
            if enabled[0x1633:0x1642]!=bytes.fromhex('2d3e5f95382dfe40380187e6102024') or disabled[0x1633:0x1642]!=enabled[0x1633:0x1642]:
                raise ValueError('Reversal warning must last96 ticks with two16/16 cycles then two8/8 cycles; pursuit and reversal deadlines stay unchanged')
            for address,frame in ((0x1317,0x34),(0x131f,0x35),(0x1327,0x36),(0x134c,0x36)):
                if enabled[address]!=frame:raise ValueError('Death animation must use native original frames, never bonus/blink aliases')
            checks.append('Ghost blink: source-built two-phase5F bodies with two3x2 eyelid bars; renderer-only helper skips1600-1607 traps; 96-tick warning: two16/16 then two8/8 cycles; reversal deadlines retained')
        if blink_colors is not None:
            if enabled[0x00e0:0x00e4]!=bytes.fromhex('cd452100') or enabled[0x2145:0x216b]!=bytes.fromhex('dd21204cf5c5e521224c06047ee63fd639fe023009233e049087c604772b232310eae1c1f1c9'):
                raise ValueError('Blink palettes require native sprite-buffer copy hook at00E0 and helper2145')
            checks.append('Blink colors: spare palettes04/06/08/0A retain native red/pink/cyan/orange bodies; cyan/red/blue/violet eyelids only for copied frames39/3A; one unused RGB04 becomes violet; game color shadows/normal eyes and all other PROM entries retained')
        if manifest.get('stock_color_proms'):
            for address,expected in ((0x2145,'dd21204cf5c5e521224c06047ee63fd639fe023009233e049087c601772b232310eae1c1f1c9'),(0x227e,'011802'),(0xb3d5,'0e18'),(0xb437,'3e09323a47'),(0x817a,'2c36092dc9')):
                if enabled[address:address+len(bytes.fromhex(expected))]!=bytes.fromhex(expected):
                    raise ValueError(f'Stock palette selection changed at{address:04X}')
            checks.append('Stock color PROMs: retain supplied4A and7F exactly; white blink eyelids/native01/03/05/07 bodies, baby Galaga native18 cyan/pink/yellow, Galaxian question native09 yellow with red/yellow fruit preserved; no new code/RAM/timing or game-rule changes')
        if bonus_patches:
            if enabled[0x875f:0x8768]!=bytes.fromhex('cd0495cd3380c37087') or enabled[0x87b2:0x87b5]!=bytes((0x38,9,13)):
                raise ValueError('Energizer bonus selector/table differs from reviewed mapping')
            if enabled[0x2b31:0x2b33]!=bytes((0x50,0x76)) or enabled[0x8833:0x8836]!=bytes((0xcd,0x30,0x80)):
                raise ValueError('7650 BCD award or collection frame hook missing')
            if enabled[0x2c03:0x2c06]!=bytes((0xcd,0xf0,0x80)) or enabled[0x2c13:0x2c16]!=bytes.fromhex('c3f538'):
                raise ValueError('Current bonus and stage display hooks missing')
            if enabled[0x2c0c:0x2c0f]!=bytes((0xcd,8,0x81)):
                raise ValueError('Risk corner palette hook missing')
            if enabled[0x8784:0x878a]!=bytes.fromhex('cdea04cdcd87') or enabled[0x04ea:0x04f2]!=bytes.fromhex('21bc4ecb96c3e0bc') or enabled[0xbce0:0xbcf9]!=bytes.fromhex('f5c521bf4c06102d7e2dfe05200236002d10f4c1f121f887c9'):
                raise ValueError('Fruit release must retire only task05 across sixteen timer triples before new coordinates878E')
            if enabled[0x19c4:0x19c8]!=bytes.fromhex('f7540500') or enabled[0x3678:0x367f]!=bytes.fromhex('21000022d24dc9') or (hybrid_data is None and enabled[0x8b17]!=0) or enabled[0xbcde:0xbce0]!=bytes(2):
                raise ValueError('Retain native popup duration/cleanup and maze1/empty-sound terminators8B17/3CDE/3CDF')
            checks.append('Fruit lifecycle: release8784 calls8-byte04EA thunk to retire only old pickup-sound bit2 at4EBC, then unchanged BCE0..BCF8 cancels only task05 timer bytes before new position878E;16 bounded slots; native sound descriptors/bounce/other requests/timer54/cleanup/awards/exit retained;35 extra T-states per release; no new RAM or per-frame work; physical chip capacities unchanged')
            checks.append(verify_fruit_collision(disabled,enabled))
            checks.append(verify_ghost_collision(disabled,enabled))
            checks.append('Galaxian: bananas on7/8, fixed Galaxian9, four-stage energizer risk/reward from10;7650 packed-BCD award; nine fixed history pairs; original scene artwork retained')
        if character_patch is not None:
            for address,target in [(0x229a,0x21d0),(0xbfb1,0x21a8)]:
                if enabled[address:address+3]!=bytes([0xc3,target&255,target>>8]):
                    raise ValueError(f'Missing Missy intermission/title hook at {address:04X}')
            if enabled[0x9797:0x979a]!=bytes([0x3a,0x00,0x4f]) or enabled[0x97a9:0x97ac]!=bytes([0xcd,0x00,0x22]):
                raise ValueError('Missing Missy decoration publisher hook')
            checks.append('Custom intermissions: source-assembled 144-byte character patch; physical slots 16-1E only; post-copy publisher hook retained')
        if palette_patch is not None:
            checks.append('Surprise: source-assembled palette02 lookup; four entries only; transparent pen0 retained')
        if manifest.get('attract_instructions'):
            checks.append(verify_attract_instructions(enabled,asm))
        if manifest.get('playfield_rotation'):
            if tuple(enabled[0x2fba:0x2ffa])!=tuple(hybrid_data['rotation_table'] if hybrid_data else WALL_ROTATION):
                raise ValueError('Assembled rotated-wall glyph table differs from reviewed graphics mapping')
            checks.append('Playfield rotation: fixed HUD/margin excluded; exact wall glyph table assembled at 2FBA')
        for name,start,end in [('u5',0x8000,0x8800),('u6',0x8800,0x9800)]:
            if name in decoded_sources:
                if enabled[start:end]!=decoded_sources[name]:
                    raise ValueError('Encoded '+name+' does not decode back to assembled source')
                checks.append(f'{name}: complete decoded source round-trip through physical wiring')
        if manifest.get('playfield_rotation'):
            for address,target in [(0x2419,0xbe5c),(0x2448,0xbe5f),(0x248a,0xbe62),(0x65,0xbe77),(0x14fe,0xbe7a),(0x2c5e,0xbe86)]:
                if enabled[address:address+3]!=bytes([0xc3,target&255,target>>8]):
                    raise ValueError(f'Daughterboard overlay masked rotation hook at {address:04X}')
            for address,target in [(0x253d,0x93dc),(0x869c,0xbe89),(0x86b1,0xbe8c),(0x86c5,0xbe89),(0x86d9,0xbe8c)]:
                if enabled[address:address+3]!=bytes([0xcd,target&255,target>>8]):
                    raise ValueError(f'Missing sprite handoff/animation hook at {address:04X}')
            checks.append('Enabled-bank rotation, color handoff and mouth-phase hooks survive all daughterboard overlays')
        if hybrid_data:
            for allocation in hybrid_data['allocations']:
                a=allocation['address'];data=bytes.fromhex(allocation['data'])
                if enabled[a:a+len(data)]!=data:raise ValueError('Hybrid source allocation mismatch: '+allocation['name'])
            if enabled[0xb7cb]!=0xc3 or enabled[0x94bd]!=0xd5:
                raise ValueError('Hybrid stage/geometry reader ABI missing')
            checks.append('Hybrid cycle:18 stages, nine geometries; exact user graph/pellet counts; source-only generation; bounded depth3 shared wall dictionary;240 packed saved-dot offsets; native house circuit and valid new fruit paths; no new RAM')
        if driver=='mspacmnf':
            if disabled[0x180b]!=1 or enabled[0x180b]!=1:
                raise ValueError('Original fast-chip Pac-Man movement gate was not retained')
            checks.append('Original speedup gate at 180B retained in both CPU banks')
        write(output/'layout.json',{'physical_chips':manifest['chips'],
              'cpu_views':{'ROM_LOW':[0,0x3fff],'ROM_HIGH':[0x8000,0xbfff]},
              'patches':[{'destination':a,'source':b,'length':8} for a,b in patch_pairs()]})
        (output/'cpu-disabled.bin').write_bytes(disabled)
        (output/'cpu-enabled.bin').write_bytes(enabled)
        digest=source_digest(asm)
        result={'status':'passed','tree':args.tree,'created_utc':now(),
                'source_sha256':digest,'checks':checks,'packaged':False,'driver':driver,
                'emulator_validated':False,
                'limitations':'Initial byte reconstruction; structural checks do not validate gameplay or hardware.'}
        if not args.skip_packaging:
            inputs=resolve(config()['rom_inputs'])
            assets={}
            for name,size in ASSETS:
                data=(inputs/name).read_bytes()
                if len(data)!=size:
                    raise ValueError(f'{name}: expected {size} bytes; found {len(data)}')
                assets[name]=data
            if manifest.get('playfield_rotation'):
                assets['5e']=rotated_wall_graphics(assets['5e'])
            if character_patch is not None:
                assets['5e']=apply_character_patch(assets['5e'],character_patch,character_settings['offset'])
            if palette_patch is not None:
                assets['82s126.4a']=apply_palette_patch(assets['82s126.4a'],palette_patch)
            if risk_palette_patch is not None:
                assets['82s126.4a']=apply_risk_palette_patch(assets['82s126.4a'],risk_palette_patch)
            for settings,data in bonus_patches:
                assets[settings['chip']]=apply_bonus_graphic(assets[settings['chip']],data,settings)
            if hybrid_graphics:
                guards=json.loads((asm/'graphics/hybrid-wall-source.json').read_text())['glyphs']
                patched=bytearray(assets['5e'])
                for settings,data in hybrid_graphics:
                    offset=settings['offset']
                    for i in range(settings['size']//16):
                        g=offset//16+i
                        if patched[g*16:g*16+16]!=bytes.fromhex(guards[f'{g:02x}']):raise ValueError('Hybrid wall artwork guard failed: '+hex(g))
                    patched[offset:offset+len(data)]=data
                assets['5e']=bytes(patched)
            (output/'assets').mkdir(exist_ok=True)
            if hud_patch is not None:
                assets['5e']=apply_hud_meter_graphics(assets['5e'],hud_patch)
            if blink_patch is not None:
                assets['5f']=apply_ghost_blink_graphics(assets['5f'],blink_patch)
            if blink_colors is not None:
                assets['82s126.4a'],assets['82s123.7f']=apply_ghost_blink_colors(assets['82s126.4a'],assets['82s123.7f'],blink_colors)
            if help_scores is not None:
                assets['5e']=apply_help_score_graphics(assets['5e'],help_scores,json.loads((asm/'graphics/help-scores.json').read_text()))
            if centered_hud is not None:
                assets['5e']=apply_centered_hud_graphics(assets['5e'],centered_hud,json.loads((asm/'graphics/hud-centered.json').read_text()))
            if clearing_graphics is not None:
                assets['5e']=apply_clearing_bonus_graphics(assets['5e'],clearing_graphics,json.loads((asm/'graphics/clearing-bonus.json').read_text()))
            if challenge_graphics is not None:
                assets['5e']=apply_attract_challenge_graphics(assets['5e'],challenge_graphics)
            if act6_graphics is not None:
                patched=bytearray(assets['5e'])
                for i,entry in enumerate(manifest['act6_graphics']['glyphs']):
                    start=entry['glyph']*16
                    if patched[start:start+16]!=bytes.fromhex(entry['before']):raise ValueError('Act6 legacy glyph guard failed')
                    patched[start:start+16]=act6_graphics[16*i:16*i+16]
                assets['5e']=bytes(patched)
            if manifest.get('high_scores'):
                import high_scores
                assets['5e']=high_scores.apply_arrow(assets['5e'],(output/'high-score-arrow.bin').read_bytes())
            if manifest.get('startup_grid_graphics'):
                for entry in manifest['startup_grid_graphics']['glyphs']:
                    start=entry['glyph']*16
                    if assets['5e'][start:start+16]!=bytes.fromhex(entry['before']):
                        raise ValueError('Native cold-boot/service alignment grid artwork was overwritten')
            for asset_name,data in assets.items():
                (output/'assets'/asset_name).write_bytes(data)
            if manifest.get('stock_color_proms'):
                for name in ('82s126.4a','82s123.7f'):
                    if assets[name]!=(inputs/name).read_bytes():raise ValueError('Stock color PROM modified: '+name)
                result['stock_color_proms_preserved']=True
            deployment_settings=config().get('deployment',{})
            if deployment_settings.get('tree')==args.tree:
                archive,package_report=make_game_archive(chips,assets,manifest.get('package_names',{}),output)
                result.update(package_layout='original merged mspacman.7z layout',package=package_report)
            else:
                archive.parent.mkdir(parents=True,exist_ok=True)
                temporary=archive.with_suffix('.packaging')
                try:
                    with zipfile.ZipFile(temporary,'w',zipfile.ZIP_DEFLATED) as package:
                        for name,data in {**chips,**assets}.items():
                            package.writestr(manifest.get('package_names',{}).get(name,name),data)
                    with zipfile.ZipFile(temporary) as package:
                        if package.testzip() is not None or len(package.namelist())!=13:
                            raise ValueError('Incomplete or corrupt package')
                    temporary.replace(archive)
                finally:
                    temporary.unlink(missing_ok=True)
            result.update(packaged=True,archive=str(archive),archive_sha256=hashlib.sha256(archive.read_bytes()).hexdigest())
        write(report,result)
        write(output/'verification.txt','\n'.join(['PASS: source assembly and structural verification',*checks,
              'Source digest: '+digest,'Packaging: '+str(result['packaged']),
              'MAME/gameplay/hardware: not established by this report'])+'\n')
        if not args.skip_packaging and config().get('deployment',{}).get('tree')==args.tree:
            smoke(args)
            result['startup_smoke_validated']=True
            deployment_archive=archive
            if config()['deployment'].get('format')=='flat-mspacman':
                deployment_archive=make_flat_game_archive(chips,assets,output)
                flat_hash=hashlib.sha256(deployment_archive.read_bytes()).hexdigest()
                smoke(args,archive_path=deployment_archive,driver_override='mspacman',expected_archive_sha256=flat_hash,report_name='flat-mame-smoke')
                result['flat_export']={'archive':str(deployment_archive),'archive_sha256':flat_hash,'driver':'mspacman','entry_count':13,'startup_smoke_validated':True}
            result['deployment']=deploy_game_archive(deployment_archive,config()['deployment'],output)
            write(report,result)
            write(output/'deployment.json',result['deployment'])
            with (output/'verification.txt').open('a',encoding='utf-8') as report_text:
                report_text.write('Merged package: '+str(archive)+' (original structure preserved; archive only)\n')
                report_text.write('Startup/coin/start smoke: passed (not full gameplay validation)\n')
                report_text.write('Deployed: '+result['deployment']['archive']+'\n')
            print('DEPLOYED '+result['deployment']['archive'])
        print(f'PASS {args.tree}: seven source-built CPU chips; structural checks passed; packaged={result["packaged"]}')
    except Exception as error:
        if archive is not None:
            archive.unlink(missing_ok=True)
        write(report,{'status':'failed','created_utc':now(),'error':str(error)})
        game_archive.unlink(missing_ok=True)
        write(output/'verification.txt','FAIL: '+str(error)+'\n')
        write(output/'deployment.json',{'status':'not-deployed','error':str(error)})
        raise


def smoke(args, *, archive_path=None, mame_path=None, report_name="mame-smoke", driver_override=None, expected_archive_sha256=None):
    output=ROOT/'src'/args.tree/'build'
    result_path=output/(report_name+'.json')
    result_path.unlink(missing_ok=True)
    verification=json.loads((output/'verification.json').read_text())
    driver=driver_override or verification.get('driver','mspacman')
    archive=Path(verification.get('archive',str(output/('roms/'+driver+'.zip'))))
    if archive_path is not None: archive=Path(archive_path)
    mame=mame_path or config()['mame']
    if verification['status']!='passed' or not verification['packaged']:
        raise ValueError('Build and package this tree before running MAME')
    if source_digest(ROOT/'src'/args.tree/'asm')!=verification['source_sha256']:
        raise ValueError('Source changed since build; rebuild before running MAME')
    overrides=runtime_overrides(verification)
    for override in overrides:
        override_path=Path(override['path'])
        if not override_path.is_file() or hashlib.sha256(override_path.read_bytes()).hexdigest()!=override['sha256']:
            raise ValueError('Clone chip override changed or is missing; rebuild before testing')
    archive_hash=hashlib.sha256(archive.read_bytes()).hexdigest()
    if archive_hash!=(expected_archive_sha256 or verification['archive_sha256']):
        raise ValueError('Packaged archive changed after structural verification')
    runtime=output/report_name
    runtime.mkdir(parents=True,exist_ok=True)
    evidence=runtime/'smoke-result.json'
    evidence.unlink(missing_ok=True)
    base=[str(resolve(mame)),driver,'-noreadconfig',
          '-rompath',str(archive.parent)]
    # MAME's normal -verifyroms would reject intentionally changed images by
    # catalog hash. Do not use it as the validation of a source modification.
    command=base+['-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo',
          '-seconds_to_run','25','-autoboot_delay','0','-autoboot_script',str(ROOT/'tests/mame-smoke.lua'),
          '-cfg_directory',str(runtime/'cfg'),'-nvram_directory',str(runtime/'nvram'),
          '-snapshot_directory',str(runtime/'snap'),'-state_directory',str(runtime/'sta')]
    try:
        process=subprocess.run(command,cwd=runtime,text=True,capture_output=True,timeout=90)
        write(runtime/'mame.log',process.stdout+process.stderr)
        if process.returncode:
            raise ValueError(f'MAME returned {process.returncode}: {process.stdout}{process.stderr}')
        if not evidence.exists():
            raise ValueError('MAME produced no scripted evidence; inspect mame-smoke/mame.log')
        result=json.loads(evidence.read_text())
        # Check what MAME actually loaded, not merely archive membership. This
        # detects the original shared U6 taking priority in a merged archive.
        source_u6=(output/'cpu-enabled.bin').read_bytes()[0x8800:0x9800]
        expected=0
        for byte in source_u6:
            expected=(expected*33+byte)%2147483647
        result['checks']['source_built_u6_loaded']=result['samples'].get('loaded_u6_checksum')==expected
        result['passed']=result['passed'] and result['checks']['source_built_u6_loaded']
        for override in overrides:
            if hashlib.sha256(Path(override['path']).read_bytes()).hexdigest()!=override['sha256']:
                raise ValueError('Clone chip override changed during MAME test')
        result['clone_overrides']=overrides
        enabled=(output/'cpu-enabled.bin').read_bytes()
        for label,data in [('loaded_base_cpu',enabled[:0x4000]),('loaded_u5',enabled[0x8000:0x8800]),('loaded_6j_mirror',enabled[0xb000:0xc000]),
                           ('loaded_character_graphics',(output/'assets/5e').read_bytes()),
                           ('loaded_sprite_graphics',(output/'assets/5f').read_bytes()),
                           ('loaded_color_lookup',(output/'assets/82s126.4a').read_bytes()),
                           ('loaded_rgb_palette',(output/'assets/82s123.7f').read_bytes())]:
            expected=0
            for byte in data: expected=(expected*33+byte)%2147483647
            result['checks'][label]=result['samples'].get(label)==expected
        result['passed']=result['passed'] and all(result['checks'].values())
        result.update(created_utc=now(),archive_sha256=archive_hash,source_sha256=verification['source_sha256'],
                      mame=str(mame),limits='Scripted startup/attract/coin/start/video checks only; audio disabled; no full gameplay or hardware validation.')
        if hashlib.sha256(archive.read_bytes()).hexdigest()!=archive_hash:
            raise ValueError('Archive changed while MAME was testing it')
        write(result_path,result)
        if not result['passed']:
            raise ValueError('Scripted smoke checks failed: '+str(result['checks']))
        print(f'PASS {args.tree}: exact packaged archive completed MAME startup/attract/coin/start checks')
    except Exception as error:
        if not result_path.exists():
            write(result_path,{'passed':False,'created_utc':now(),'error':str(error),'archive_sha256':archive_hash})
        raise


def fork(args):
    source=ROOT/'src/originals'
    target=ROOT/'src/mspac-is-back'
    if (target/'asm/manifest.json').exists():
        raise ValueError('Variation already exists; refusing to overwrite it')
    verification=json.loads((source/'build/verification.json').read_text())
    smoke_result=json.loads((source/'build/mame-smoke.json').read_text())
    digest=source_digest(source/'asm')
    if verification['status']!='passed' or not smoke_result['passed'] or digest!=smoke_result['source_sha256']:
        raise ValueError('Canonical source must pass assembly and packaged MAME smoke before forking')
    for path in (source/'asm').rglob('*'):
        if path.is_file() and path.suffix in ('.asm','.json'):
            destination=target/'asm'/path.relative_to(source/'asm')
            destination.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(path,destination)
    for name in ('HARDWARE_MAP.md','GAME_RULE_TRACES.md'):
        shutil.copy2(source/name,target/name)
    write(target/'BASELINE.json',{'tree':'originals','source_sha256':digest,'created_utc':now(),
          'structural_verification':verification,'mame_smoke':smoke_result,
          'behavior_changes':[]})
    print('Created mspac-is-back from the source-built, MAME-smoke-checked canonical baseline.')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    sub=parser.add_subparsers(dest='command',required=True)
    sub.add_parser('bootstrap').set_defaults(function=bootstrap)
    build_parser=sub.add_parser('build')
    build_parser.add_argument('--tree',choices=TREES,default='originals')
    build_parser.add_argument('--skip-packaging',action='store_true')
    build_parser.add_argument('--assembler')
    build_parser.set_defaults(function=build)
    smoke_parser=sub.add_parser('smoke')
    smoke_parser.add_argument('--tree',choices=TREES,default='originals')
    smoke_parser.set_defaults(function=smoke)
    sub.add_parser('fork').set_defaults(function=fork)
    args=parser.parse_args()
    try:
        args.function(args)
    except Exception as error:
        print('FAIL: '+str(error),file=sys.stderr)
        return 1
    return 0


if __name__=='__main__':
    raise SystemExit(main())
