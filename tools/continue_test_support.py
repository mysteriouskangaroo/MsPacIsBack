"""Reviewed continue changes and its separately reproduced returning-eyes fix."""

def continue_offsets(chip):
    if chip=='pacman.6e':
        return {*range(0x2df,0x2e2),*range(0x6cc,0x6ce),*range(0x919,0x93e),0xffe,0xfff}
    if chip=='pacman.6j':
        return {*range(0x8b6,0x8bb),*range(0x92a,0x9d2),*range(0xa4f,0xae2),0xea0}
    if chip=='pacman.6f':
        # Energizer refresh uses native state-aware ghost frames before a
        # same-slice contact can pause rendering; checksum lanes are rebuilt.
        # The later mixed-speed warning has its own exact timing/pixel tests.
        return {*range(0xaa1,0xab1),*range(0x633,0x642),0xffe,0xfff}
    return set()
