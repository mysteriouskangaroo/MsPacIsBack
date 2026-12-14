"""Readable HSS overlay assembly and exact generated physical-source checks.

No supplied CPU ROM is read. The optional source emitter uses the current
source-built listing/chips solely to retain neighboring source declarations.
"""
import argparse, json, re, subprocess
from pathlib import Path
import project

# Enabled LOW text is U7; HIGH Bxxx is the independent physical 6J.
POOLS=[(926, 944), (952, 968), (1408, 1413), (1427, 1509), (5776, 5808), (5816, 5846), (5856, 5879), (5888, 5917), (9527, 9533), (14279, 14333), (14802, 14927), (15668, 15676), (15701, 15719), (15734, 15750), (15765, 15781), (1140, 1145), (47920, 48000), (48016, 48032), (46073, 46080), (48048, 48128), (48256, 48350), (10889, 10919), (10927, 10942), (11059, 11068), (47543, 47559), (14755, 14768), (15951, 15964), (47695, 47744), (47776, 47821), (47539, 47543), (46107, 46112), (46626, 46630)]

ARROW_GLYPH=0x85
ARROW_BEFORE=bytes.fromhex('0000cccc0000000000000c0c00000000')
ARROW_PIXELS=('........','...##...','..##....','.#######','.#######','..##....','...##...','........')

def assemble_arrow(asm,output,assembler):
    """Build the one permitted graphics change, including in ROM-free CI."""
    source=asm/'graphics/high-score-arrow.asm'
    project.check_source_layout(source,0)
    target=output/'high-score-arrow.bin'
    result=subprocess.run([str(assembler),'--nologo',f'--raw={target}',str(source)],capture_output=True,text=True)
    (output/'high-score-arrow.log').write_text(result.stdout+result.stderr)
    if result.returncode:raise ValueError('Back-arrow assembly failed: '+result.stdout+result.stderr)
    raw=target.read_bytes()
    assert len(raw)==16,'Arrow must fit one8x8 character'
    for y,row in enumerate(ARROW_PIXELS):
        for x,c in enumerate(row):
            n=(7-x)*8+(64,65,66,67,0,1,2,3)[y]
            pen=sum(((raw[(n+p)//8]>>(7-(n+p)%8))&1)<<i for i,p in enumerate((0,4)))
            assert pen==(3 if c=='#'else 0),('Back arrow pixels',x,y)
    return raw

def apply_arrow(original,raw):
    start=ARROW_GLYPH*16
    assert len(original)==4096 and len(raw)==16
    assert original[start:start+16]==ARROW_BEFORE,'Back-arrow allocation guard failed'
    return original[:start]+raw+original[start+16:]

def arrow_offsets(name):
    return set(range(ARROW_GLYPH*16,(ARROW_GLYPH+1)*16))if name=='5e'else set()

def verify_graphics(before,after,name):
    """Permit only the source-built arrow;5F/PROMs/sound stay exact."""
    if name=='5e':
        raw=(project.ROOT/'src/mspac-is-back/build/high-score-arrow.bin').read_bytes()
        assert after==apply_arrow(before,raw),'Unexpected graphics changes outside back arrow'
    else:assert before==after,name

def assemble(asm, output, assembler):
    output.mkdir(parents=True,exist_ok=True)
    source=asm/'high-scores.asm'
    names=re.findall(r'^; @hss-block (\w+)$',source.read_text(),re.M)
    assert names and len(names)==len(set(names))
    # Source alone specifies every instruction; binary inputs are forbidden.
    assert not re.search(r'^\s*(INCBIN|INCLUDE|DEVICE|OUTPUT|SAVEBIN|DISP)\b',source.read_text(),re.M|re.I)
    binary=output/'high-scores.bin'
    p=subprocess.run([str(assembler),'--nologo',f'--raw={binary}',f'--sym={output/"high-scores.sym"}',f'--lst={output/"high-scores.lst"}',str(source)],capture_output=True,text=True)
    (output/'high-scores.log').write_text(p.stdout+p.stderr)
    if p.returncode:raise ValueError('HSS assembly failed: '+p.stdout+p.stderr)
    sym={m[1]:int(m[2],16)for m in re.finditer(r'(\w+): EQU 0x([0-9a-f]+)',(output/'high-scores.sym').read_text(),re.I)}
    data=binary.read_bytes();cursor=0;values={};spans=[]
    for name in names:
        a,z=sym['HS_BEGIN_'+name],sym['HS_END_'+name]
        assert any(lo<=a<z<=hi for lo,hi in POOLS),(name,hex(a),hex(z))
        spans.append(dict(name=name,start=a,end=z))
        for address,value in zip(range(a,z),data[cursor:cursor+z-a]):
            assert address not in values,'Overlapping HSS sections'
            values[address]=value
        cursor+=z-a
    assert cursor==len(data)
    # Reserve/zero the unused remainder of these audited islands. This makes
    # regeneration independent of any older layout's discarded instructions.
    for lo,hi in POOLS:
        for address in range(lo,hi):values.setdefault(address,0)
    def patch(a,values2):
        for i,v in enumerate(values2):
            assert a+i not in values
            values[a+i]=v
    def jump(a,opcode,label):patch(a,bytes([opcode])+sym[label].to_bytes(2,'little'))
    patch(0x039d,b'\xc9')        # Native Pac-Man-only large-actor helper.
    jump(0x2376,0xcd,'BOOT')      # After native RAM diagnostics/clears; kick watchdog.
    jump(0x2ae2,0xcd,'HEADER')    # Redraw saved native high score with its label.
    patch(0x06ce,sym['FINISH'].to_bytes(2,'little')) # State6: final/no-continue only.
    patch(0x045b,b'\xc9\0\0')   # Defer state6 until next IRQ after Act6 cleanup.
    jump(0x0471,0xc3,'HELP_GATE') # Preserve help's native0479 continuation.
    patch(0x04df+1,b'\xfe')      # Help completion, before attract table.
    jump(0x04e7,0xc3,'ATTRACT_START')
    # Retain native fixed entries while extending all score consumers to4 BCD bytes.
    jump(0x2a78,0xcd,'SCORE_CARRY')
    patch(0x2aa7,bytes.fromhex('010704'))
    patch(0x2aaa,bytes.fromhex('21f343')) # High-score digits one character left.
    patch(0x2aec,bytes.fromhex('010704'))
    patch(0x2aef,bytes.fromhex('11834e'))
    patch(0x2af2,bytes.fromhex('21fd43')) # Initial P1 draw matches PLAYER_DRAW8.
    patch(0x2af8,bytes.fromhex('010704'))
    patch(0x2afb,bytes.fromhex('11874e'))
    patch(0x2afe,bytes.fromhex('21ea43')) # Initial P2 draw matches PLAYER_DRAW8.
    patch(0x2b07,bytes.fromhex('0e08'))
    jump(0xb980,0xcd,'CONTINUE_CANCEL')
    jump(0xb941,0xcd,'CONTINUE_SCREEN')
    jump(0xb954,0xc3,'CONTINUE_DIGITS')
    jump(0xb964,0xcd,'CONTINUE_DIGITS')
    patch(0xbea0,bytes([25]))       # New-game clear includes UI and two life flags.
    patch(0xb3e5,bytes.fromhex('217a42')) # Center eight final-score glyphs.
    patch(0xb3df,bytes.fromhex('fd43')) # Read the inset player header in Act6.
    patch(0xb3e4,bytes([0xea]))
    patch(0xb3e8,bytes.fromhex('0608'))
    # Keep enabled daughterboard operands identical to their low-ROM hooks.
    for destination,source in project.patch_pairs():
        for offset in range(8):
            if destination+offset in values:
                assert source+offset not in values
                values[source+offset]=values[destination+offset]
    return values,sym,spans

def physical(values):
    result={}
    for a,v in values.items():
        if 0x8000<=a<0x8800:
            name='u5';offset=project.bitswap(a-0x8000,(8,7,5,9,10,6,3,4,2,1,0))
            v=project.bitswap(v,(4,3,5,6,2,1,0,7))
        elif 0x3000<=a<0x4000:
            name='u7';offset=project.bitswap(a-0x3000,(11,3,7,9,10,8,6,5,4,2,1,0))
            v=((v&0x18)<<3)|(v&0x20)|((v&0x40)>>2)|((v&7)<<1)|((v&0x80)>>7)
        elif 0xb000<=a<0xc000:name,offset='pacman.6j',a-0xb000
        else:
            name,origin,_=project.CHIPS[a//0x1000]
            offset=a-origin
        result.setdefault(name,{})[offset]=v
    return result

def verify(asm,output,assembler,chips,enabled):
    values,sym,spans=assemble(asm,output,assembler)
    assemble_arrow(asm,output,assembler)
    # Native marquee odd/even phases only emit these light shapes; each
    # DEC(HL) follows its odd-phase initializer once. The stock final writer
    # uses83, leaving85 unused. A future marquee fix must reserve another tile.
    for address,glyph in ((0x3eee,0x87),(0x3ef6,0x87),(0x3efe,0x8a),
                          (0x3f06,0x81),(0x3f0e,0x81),(0x3f16,0x84),
                          (0x3f31,0x88),(0x3f40,0x88),(0x3f4f,0x8b),
                          (0x3f5e,0x82),(0x3f6d,0x82),(0x3f7c,0x83)):
        assert enabled[address:address+2]==bytes((0x36,glyph)),('Marquee arrow-allocation guard',hex(address))
    for address in (0x3f2a,0x3f39,0x3f48,0x3f57,0x3f66,0x3f75):
        assert enabled[address]==0x35,('Marquee light decrement guard',hex(address))
    for a,v in values.items():
        if enabled[a]!=v:raise ValueError(f'HSS generated source stale or masked by a daughterboard overlay at {a:04X}')
    for name,patch in physical(values).items():
        for offset,v in patch.items():assert chips[name][offset]==v,(name,offset)
    report=dict(status='passed',bytes=sum(s['end']-s['start']for s in spans),spans=spans,
                table_ram='4C44-4C66',scratch_ram='4C67-4C6E',ui_ram='4FD2-4FDC',nvram='4B00-4B26',
                helpers={k:sym[k]for k in ('BOOT','FINISH','INPUT','SAVE','DRAW','HELP_GATE','ATTRACT_START','CONTINUE_CLEAR','CONTINUE_SAVE','PERSIST','CONTINUE_SCREEN','CONTINUE_DIGITS')},
                input_repeat={'initial_delay_frames':sym['HOLD_DELAY_FRAMES'],'period_frames':sym['HOLD_REPEAT_FRAMES'],'counter_ram':sym['REPEAT'],'previous_start_ram':sym['BUTTON']},
                physical_chips=sorted(physical(values)),arrow_glyph=ARROW_GLYPH,arrow_graphics_chip='5e',
                limitations='Structure/source equivalence only. Stock MAME lacks the optional Dallas SRAM window; hardware persistence needs a separate adapter model and physical confirmation.')
    project.write(output/'high-scores-structure.json',report)
    return 'Top-five HSS: exact readable/generated source, bounded audited pools, 35 table bytes, 8 formatting bytes and 11 UI/life-flag/repeat bytes; optional4B00 SRAM signature/checksum; single8x8 arrow in5E glyph85; original4A/7F preserved'

def emit(asm,output,assembler):
    values,sym,spans=assemble(asm,output,assembler)
    replacements=physical(values)
    if 'u5' in replacements:
        replacements['u5']={a-0x8000:v for a,v in values.items()if 0x8000<=a<0x8800}
    pending=[]
    for name,patch in replacements.items():
        _,origin,size=next(c for c in project.CHIPS if c[0]==name)
        source=asm/next(c['source']for c in json.loads((asm/'manifest.json').read_text())['chips']if c['name']==name)
        lines=source.read_text().splitlines(True)
        # Each emitted listing line names its original source line and address.
        emitted={}
        for line in (output/(name+'.lst')).read_text().splitlines():
            m=re.match(r'^\s*(\d+)\s+([0-9A-F]{4})\s+((?:[0-9A-F]{2} )*[0-9A-F]{2})(?:\s|$)',line)
            if m and int(m[1])not in emitted:
                emitted[int(m[1])]=(int(m[2],16),len(m[3].split()))
        built=(output/'chips'/name).read_bytes()
        if name=='u5':
            all_chips={n:(output/'chips'/n).read_bytes()for n,_,_ in project.CHIPS}
            built=project.decode(all_chips)[1][0x8000:0x8800]
        result=[];covered=set()
        for n,line in enumerate(lines,1):
            entry=emitted.get(n)
            if not entry:result.append(line);continue
            address,count=entry;offset=address-origin
            code=line.split(';',1)[0].strip()
            literal=None
            if re.match(r'DB\s',code,re.I):
                # DB listing wraps after four bytes; retain all literal data.
                tokens=code[2:].strip().split(',')
                if all(re.fullmatch(r'\$[0-9A-Fa-f]{2}',t.strip())for t in tokens):
                    count=len(tokens)
                    literal=bytes(int(t.strip()[1:],16)for t in tokens)
            if re.match(r'DS\s',code,re.I):
                # Reviewed constant padding can be wider than the listing's
                # abbreviated three-byte display. Expand only bounded literals.
                padding=re.fullmatch(r'DS\s+(?:(\$[0-9a-f]+)-\$|(\d+)),\s*(\$[0-9a-f]+|\d+)',code,re.I)
                if not padding:raise ValueError('Unsupported padding expression: '+code)
                count=int(padding[1][1:],16)-address if padding[1] else int(padding[2])
                fill=int(padding[3][1:],16)if padding[3].startswith('$')else int(padding[3])
                assert 0<=count<=size and 0<=fill<=255
                literal=bytes([fill])*count
            affected=[i for i in range(offset,offset+count)if i in patch]
            if not affected:result.append(line);continue
            assert offset>=0 and offset+count<=size
            data=bytes(patch.get(i,literal[i-offset] if literal is not None else built[i])for i in range(offset,offset+count))
            result.append('    DB '+','.join(f'${v:02X}'for v in data)+f' ; HSS generated physical {name}+{offset:03X}; high-scores.asm.\n')
            covered.update(affected)
        assert covered==set(patch),(name,sorted(set(patch)-covered))
        pending.append((source,''.join(result)))
    for source,text in pending:source.write_text(text)
    return values,sym,spans

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--write',action='store_true');args=p.parse_args()
    asm=project.ROOT/'src/mspac-is-back/asm';out=asm.parent/'build';assembler=project.resolve(project.config()['assembler'])
    if args.write:emit(asm,out,assembler)
    else:
        chips={n:(out/'chips'/n).read_bytes()for n,_,_ in project.CHIPS}
        verify(asm,out,assembler,chips,project.decode(chips)[1])
if __name__=='__main__':main()
