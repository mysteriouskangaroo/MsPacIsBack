"""Assemble readable Act6 U7 overlay and emit physical pin-order source bytes."""
from pathlib import Path
import argparse,re,subprocess
import project

assemble=project.assemble_act6_overlay

def emit(asm,data):
    # Raw U7 source is already in physical address/pin order. Replace declarations
    # only at the196 reviewed addresses; preserve every other source byte.
    updates={0xb000+project.bitswap(i,(11,3,7,9,10,8,6,5,4,2,1,0)):(0x3000+i,v)for i,v in enumerate(data,0x818)}
    p=asm/'chips/u7.asm';lines=p.read_text().splitlines(True);result=[];active=False;address=0
    for line in lines:
        if re.match(r'    ORG \$B000',line):active=True;address=0xb000
        match=re.match(r'    DB (.*?)(?:\s*;.*)?$',line.rstrip())if active else None
        if match:
            tokens=match[1].split(',');n=len(tokens)
            if any(address+i in updates for i in range(n)):
                for i,token in enumerate(tokens):
                    if address+i in updates:
                        cpu,value=updates[address+i]
                        result.append(f'    U7_DECODED_BYTE ${value:02X} ; Act6 CPU {cpu:04X}; decoded source act6-overlay.asm.\n')
                    else:result.append('    DB '+token.strip()+'\n')
            else:result.append(line)
            address+=n
        else:
            if active and address in updates and re.match(r'    U7_DECODED_BYTE ',line):
                cpu,value=updates[address]
                result.append(f'    U7_DECODED_BYTE ${value:02X} ; Act6 CPU {cpu:04X}; decoded source act6-overlay.asm.\n')
            else:result.append(line)
            if active and re.match(r'    (U7_DECODED_BYTE|CHASE_NOTE) ',line):address+=1
    assert address==0xc000,hex(address)
    p.write_text(''.join(result))

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--write',action='store_true');args=p.parse_args()
    asm=project.ROOT/'src/mspac-is-back/asm';output=asm.parent/'build'
    data=assemble(asm,output,project.resolve(project.config()['assembler']))
    if args.write:emit(asm,data)
    else:
        chips={n:bytes(s)for n,_,s in project.CHIPS};chips['u7']=(output/'chips/u7').read_bytes()
        assert project.decode(chips)[1][0x3818:0x3818+len(data)]==data,'Stale physical U7 Act6 declarations'
    print('Act6/stage U7 overlay:242 decoded bytes, exact physical pin order')
if __name__=='__main__':main()
