"""Separate, source-guarded free-play patch scope for historical regressions."""

def freeplay_offsets(name):
    return {'pacman.6e':{*range(0x401,0x404),0xffe,0xfff},
            'pacman.6j':{*range(0xacd,0xae2),*range(0xc70,0xc7f)}}.get(name,set())
