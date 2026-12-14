"""Narrow physical-byte scope for the stock-color-PROM conversion."""
import project

def stock_cpu_offsets(name):
    from high_score_test_support import high_score_offsets
    return {'pacman.6h':{0x160,0x27f,0xffe,0xfff},'pacman.6j':{0x3d6,0x438},'u5':{0x53c}}.get(name,set())|high_score_offsets(name)

def stock_asset_offsets(name):
    from high_scores import arrow_offsets
    return {'5e':set(range(0x7f0,0x800)), 'risk-corners.bin':set(range(48,64)),
            '82s126.4a':{9,10,11,17,18,19,25,26,27,33,34,35,41,42,43,77,78,79},
            '82s123.7f':{4,8,10}}.get(name,set())|arrow_offsets(name)

def assert_stock_asset(old,new):
    if old.name in ('surprise-palette.bin','risk-palette.bin','ghost-blink-colors.bin') and not new.exists():return
    a=old.read_bytes();b=new.read_bytes();allowed=stock_asset_offsets(old.name)
    assert len(a)==len(b) and all(x==y or i in allowed for i,(x,y)in enumerate(zip(a,b))),old
    if old.name in ('82s126.4a','82s123.7f'):
        assert b==(project.resolve(project.config()['rom_inputs'])/old.name).read_bytes(),old.name
