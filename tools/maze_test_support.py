"""Reviewed physical data offsets for cumulative source-build byte guards.

These ranges contain generated data only. Build validation independently
checks each assembled object; runtime wall/fruit tests verify its behavior.
Never extend this allowlist over helper code, the decode trap, or U7 text.
"""
import project


def maze_data_offsets(chip):
    ranges={
        'u5':[(0x87f8,0x8800)],
        'u6':[(0x8800,0x8808),(0x88c1,0x93dc),(0x93f9,0x946a),
              (0x9474,0x947c),(0x9499,0x94a1),(0x94b5,0x94bd),
              (0x951c,0x9524),(0x9578,0x9580),(0x95df,0x95e3),
              (0x97f8,0x9800)],
        'pacman.6j':[(0xb9d2,0xba4f),(0xbd00,0xbdc0),(0xbe4f,0xbe5c)],
    }
    offsets=set()
    for start,end in ranges.get(chip,[]):
        for address in range(start,end):
            if chip=='u5':offset=project.bitswap(address-0x8000,(8,7,5,9,10,6,3,4,2,1,0))
            elif chip=='u6':
                index=address-(0x8800 if address<0x9000 else 0x9000)
                offset=project.bitswap(index,(3,7,9,10,8,6,5,4,2,1,0))+(0x800 if address<0x9000 else 0)
            else:offset=address-0xb000
            offsets.add(offset)
    return offsets
