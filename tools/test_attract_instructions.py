"""Exact-package attract sheet: real reveals, interruptions, and native artwork."""
from pathlib import Path
import argparse, hashlib, json, os, subprocess, tempfile
import project, high_scores
from stock_prom_test_support import stock_cpu_offsets, stock_asset_offsets, assert_stock_asset
from stage_hud_test_support import stage_hud_offsets
from continue_test_support import continue_offsets
from freeplay_test_support import freeplay_offsets
from maze_test_support import maze_data_offsets
from test_fruit_collision import collision_changes
from test_ghost_collision import ghost_collision_changes
from test_hud_border import png
from test_attract_title import assert_attract_raster


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--installed',action='store_true')
    args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build'
    asm=project.ROOT/'src/mspac-is-back/asm'
    v=json.loads((out/'verification.json').read_text())
    info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    assert v['status']=='passed' and project.source_digest(asm)==v['source_sha256']
    def check():
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for entry in overrides:
            assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest()==entry['sha256']
    check()
    runtime=out/('attract-instructions-installed' if args.installed else 'attract-instructions')
    spec=json.loads((asm/'attract-instructions.json').read_text())
    top=min(item['y'] for item in spec['lines'])
    bottom=max(*(item['y']+16 for item in spec['risk_icons']),
               *(item['y']+8 for item in spec['lines']))
    assert top==32 and bottom==264 and top-16==16 and 272-bottom==8
    for key in ('fruit_icons','score_icons'):
        assert [item['x'] for item in spec[key]]==list(range(16,185,24))
    assert all(fruit['x']==score['x'] for fruit,score in zip(spec['fruit_icons'],spec['score_icons']))
    baseline=out/'attract-instructions-baseline'
    # Source-built before/after CPU comparison: no supplied original CPU inputs.
    allowed={'pacman.6e':set(range(0x471,0x57c))|set(range(0x952,0x955))|{0xffe,0xfff},
             'pacman.6h':set(range(0x110,0x120))|set(range(0x1f7,0x1ff))|{0xffe,0xfff},
             'pacman.6j':set(range(0x400,0x6a5))|set(range(0xce0,0xcf9))|set(range(0x7cb,0x90a))|set(range(0x9d2,0xa4f))|set(range(0xd00,0xe4f))|set(range(0xe5c,0xffa)),
             # Independent fruit-popup retirement: only the reviewed release CALL.
             'u5':{project.bitswap(a-0x8000,(8,7,5,9,10,6,3,4,2,1,0)) for a in range(0x8784,0x8787)},
             'u7':{project.bitswap(a,(11,3,7,9,10,8,6,5,4,2,1,0)) for a in (0xe88,0xe89,0x70b,0x70c)}}
    allowed['pacman.6e']|=set(range(0xf3c,0xffe))|set(range(0x988,0x98b))|set(range(0xa45,0xa6f))
    allowed['pacman.6h']|=set(range(0xfba,0xffa))|set(range(0x1a8,0x297))|set(range(0x2c9,0x2e3))
    # This source-built baseline also predates the separately tested clearing
    # bonus, centered HUD, later reversal helper and longer eye warning.
    for start,end in ((0x420,0x45f),(0x674,0x677),(0x6be,0x6c1),(0x779,0x77c),(0x8e5,0x8e8),(0x9ec,0x9ef),(0xa90,0xa93)):
        allowed['pacman.6e'].update(range(start,end))
    allowed['pacman.6e'].update((0x9d9,0x9f0))
    allowed['pacman.6f']={0x63d,0x63f,0xffe,0xfff}|set(range(0x66d,0x680))|set(range(0xf9a,0xffe))
    allowed['pacman.6h']|=set(range(0x128,0x195))|set(range(0x4f3,0x4f6))|set(range(0xd2e,0xd31))
    allowed['pacman.6e'].update((*range(0x837,0x83a),*range(0xe0,0xe4)))
    allowed['pacman.6j']|=set(range(0xc00,0xc50))|set(range(0x713,0x7cb))|set(range(0xcf9,0xcfe))|set(range(0xb08,0xb30))|{0xb8d}
    # The saved pre-instruction image also predates the separately reviewed
    # four-second pursuit hook; it is gameplay-gated and leaves attract native.
    allowed['pacman.6e'].update(range(0xe46,0xe49))
    allowed['pacman.6j'].update(range(0xc50,0xc80))
    for start,end in ((0x81dd,0x81e0),(0x8030,0x8048),(0x8060,0x8080),(0x80b0,0x80c0),(0x80f0,0x8100),(0x8108,0x8110),(0x8128,0x8140),(0x8150,0x8160),(0x8170,0x8180),(0x81b0,0x81c0),(0x81e8,0x81f0),(0x875f,0x8770),(0x8793,0x879d),(0x87b2,0x87b5),(0x8058,0x805b),(0x8082,0x8085)):
        allowed['u5'].update(project.bitswap(a-0x8000,(8,7,5,9,10,6,3,4,2,1,0)) for a in range(start,end))
    # Encode a decoded-address allocation mask through the real U6 wiring.
    fake={name:bytes(size)for name,_,size in project.CHIPS}
    mask=bytearray(4096)
    for start,end in ((0x88c1,0x946a),(0x94bd,0x94ec),(0x9590,0x95c3),(0x95c8,0x95c9),(0x97c4,0x9800),
                      (0x8800,0x8808),(0x9474,0x947c),(0x9499,0x94a1),(0x94b5,0x94bd),(0x951c,0x9524),(0x9578,0x9580),(0x95df,0x95e3)):
        for a in range(start,end):mask[a-0x8800]=255
    physical=project.encode_u6(bytes(mask))
    allowed['u6']={i for i,v in enumerate(physical)if v}
    # Independently guarded Act6 additions; the instruction scene stays exact.
    allowed['pacman.6e']|={0x706,0x707}
    allowed['pacman.6h']|=set(range(0xdc6,0xdc9))
    allowed['pacman.6j']|=set(range(0x30f,0x400))|{0xcfe}
    allowed['u5']|={project.bitswap(a-0x8000,(8,7,5,9,10,6,3,4,2,1,0)) for a in range(0x8162,0x8165)}
    # Source-built attract challenge has its own structural/graphics guards.
    allowed['u7']|={project.bitswap(a-0x3000,(11,3,7,9,10,8,6,5,4,2,1,0)) for lo,hi in ((0x3b08,0x3b2a),(0x3ce0,0x3d00),(0x3e86,0x3e88),(0x3818,0x38dc)) for a in range(lo,hi)}
    # Independent board54 finale handoff; source build pins the exact stub.
    allowed['pacman.6h'].update(range(0xffa,0xffe))
    # Independent centered challenge uses only these audited low-U7 allocations.
    allowed['u7'].update(project.bitswap(a-0x3000,(11,3,7,9,10,8,6,5,4,2,1,0))for a in (*range(0x3b08,0x3b2a),*range(0x3ce0,0x3d00),0x3e86,0x3e87))
    for name,_,_ in project.CHIPS:
        allowed.setdefault(name,set()).update(collision_changes(name)) # Separately tested collision body/overlay/constants.
        allowed[name].update(stage_hud_offsets(name)|continue_offsets(name)|stock_cpu_offsets(name)|freeplay_offsets(name))
        allowed[name].update(maze_data_offsets(name))
        allowed[name].update(ghost_collision_changes(name)) # Separately tested movement checkpoint.
        before=(baseline/'chips'/name).read_bytes();after=(out/'chips'/name).read_bytes()
        assert all(a==b for i,(a,b) in enumerate(zip(before,after)) if i not in allowed.get(name,set())),name
    art=json.loads((asm/'graphics/help-scores.json').read_text())
    changed={i for g in (*art['glyphs'],*project.HUD_CENTER_GLYPHS,*project.CLEAR_BONUS_GLYPHS,0x26,*range(0xc8,0xce),*range(0xf6,0xfa)) for i in range(g*16,(g+1)*16)}
    for e in json.loads((asm/'manifest.json').read_text())['act6_graphics']['glyphs']:changed.update(range(e['glyph']*16,(e['glyph']+1)*16))
    changed.update(range(0x260,0x270)) # Guarded unused quote -> question mark.
    changed.update(high_scores.arrow_offsets('5e'))
    for name,_ in project.ASSETS:
        before=(baseline/'assets'/name).read_bytes();after=(out/'assets'/name).read_bytes()
        assert all(a==b for i,(a,b) in enumerate(zip(before,after)) if i not in (project.GHOST_BLINK_ASSET_OFFSETS.get(name,set())|stock_asset_offsets(name)) and (name!='5e' or i not in changed)),name
    def run(action,rompath,reference=False):
        where=runtime/('baseline' if reference else action);where.mkdir(parents=True,exist_ok=True)
        evidence=where/'attract-instructions-result.json';evidence.unlink(missing_ok=True)
        env=os.environ.copy();env['MSPAC_HELP_ACTION']=action;env['MSPAC_HELP_BASELINE']='1' if reference else '0'
        command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(rompath),'-noreadconfig','-rompath',str(rompath),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','600','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/attract-instructions.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        # Service is a saved toggle in MAME's per-game CFG. Every scenario must
        # start with fresh input settings, including on repeated test runs.
        with tempfile.TemporaryDirectory(prefix='inputs-',dir=where) as settings:
            command[command.index('-cfg_directory')+1]=str(Path(settings)/'cfg')
            command[command.index('-nvram_directory')+1]=str(Path(settings)/'nvram')
            p=subprocess.run(command,cwd=where,env=env,capture_output=True,text=True,timeout=90)
        (where/'mame.log').write_text(p.stdout+p.stderr)
        assert p.returncode==0 and evidence.exists(),p.stdout+p.stderr
        result=json.loads(evidence.read_text())
        assert not result['failures'] and result['forbidden_reads']==0,result
        return result,where
    reference,refwhere=run('cycles',baseline/'merged-roms',True)
    result,where=run('cycles',archive.parent)
    assert result['cycles']==2 and result['seen_demo'] and result['intro_exit']==reference['intro_exit']
    assert len(result['pages'])==2 and all(p['hold']==900 for p in result['pages'])
    assert result['irq_samples']>2000 and 0<result['max_irq_cycles']<50688,result
    for cycle in (1,2):
        reveals=[r for r in result['reveals'] if r['cycle']==cycle]
        assert [r['pointer'] for r in reveals]==[line['record'] for line in spec['lines']]+[spec['data_end']-1,0]
        assert [b['frame']-a['frame'] for a,b in zip(reveals,reveals[1:])]==[30]+[45]*len(spec['lines'])
    for frame in (500,1000,1500):
        assert_attract_raster(png(refwhere/'snap'/f'intro-{frame}.png'),png(where/'snap'/f'intro-{frame}.png'),(out/'assets/5e').read_bytes(),historical_quotes=True)
    # Decode each packaged character and its actual PROM colors independently of
    # the renderer; compare every pixel of all native icons and score sprites.
    glyphs=(out/'assets/5e').read_bytes();sprites=(out/'assets/5f').read_bytes()
    lookup=(out/'assets/82s126.4a').read_bytes();palette=(out/'assets/82s123.7f').read_bytes()
    def tile(g):
        def bit(n):return (glyphs[n//8]>>(7-n%8))&1
        return tuple(tuple(2*bit(g*128+(7-x)*8+(64,65,66,67,0,1,2,3)[y])+bit(g*128+(7-x)*8+(64,65,66,67,0,1,2,3)[y]+4) for x in range(8)) for y in range(8))
    def color(pal,pen):
        value=palette[lookup[(pal&31)*4+pen]&15]
        return (sum(w*((value>>i)&1) for i,w in enumerate((33,71,151))),
                sum(w*((value>>(i+3))&1) for i,w in enumerate((33,71,151))),
                81*((value>>6)&1)+174*((value>>7)&1))
    rows=png(where/'snap/cycle-1-page-1.png')[2];pixels=0
    def assert_tile(x,y,g,pal):
        nonlocal pixels
        grid=tile(g)
        for dy in range(8):
            for dx in range(8):
                assert rows[y+dy][x+dx]==color(pal,grid[dy][dx]),(x,y,g,pal,dx,dy)
                pixels+=1
    # Verify every displayed instruction, including both new time-bonus rows,
    # against the packaged native font and its actual palette.
    for line in spec['lines']:
        for i,c in enumerate(line['text']):
            g=0x40 if c==' ' else 0x27 if c=="'" else 0x5b if c=='!' else ord(c)
            assert_tile(line['x']+8*i,line['y'],g,line['color'])
    for item in spec['fruit_icons']+spec['risk_icons']:
        x,y,b,p=item['x'],item['y'],item['base'],item['color']
        base={0x7c:0xa0,0x7d:0xa4,0x7e:0xa8,0x7f:0x78}.get(b,b)
        for dx,dy,g in ((0,0,b if b in range(0x7c,0x80) else b+1),(8,0,base),(0,8,base+3),(8,8,base+2)):
            assert_tile(x+dx,y+dy,g,p)
    for item in spec['score_icons']:
        x,y=item['x'],item['y'];native=project.sprite_pixels(sprites,item['sprite'])
        for g,(dx,dy) in zip(item['glyphs'],((8,0),(0,0),(8,8),(0,8))):
            assert tile(g)==tuple(tuple(row[dx:dx+8]) for row in native[dy:dy+8])
            assert_tile(x+dx,y+dy,g,1)
    for x,y,cells in ((16,104,((0x74,1),(0x75,1),(0x76,1))),
                      (16,128,((0x24,5),(0x15,5),(0x15,25)))):
        for i,(g,p) in enumerate(cells):assert_tile(x+i*8,y,g,p)
    native=json.loads((asm/'graphics/hud-meters-pixels.json').read_text())
    for dy in range(8):
        original=native['1f'][dy]+native['15'][dy]+native['11'][dy]
        expected=[color(1,0)]*3+[color(25 if x>=16 else 1,int(pen) if pen!='.' else 0) for x,pen in enumerate(original[:21])]
        assert rows[104+dy][16:40]==expected,'Speed example must translate native RGB pixels exactly3px right'
    # Visible outer edges of both meter examples now line up at x19..39.
    for y in (104,128):
        lit=[x for x in range(16,40) if any(rows[y+dy][x]!=(0,0,0) for dy in range(8))]
        assert (min(lit),max(lit))==(19,39),(y,lit)
    opened=png(where/'snap/eyes-open.png')[2];closed=png(where/'snap/eyes-closed.png')[2]
    differences={(x,y) for y in range(288) for x in range(224) if opened[y][x]!=closed[y][x]}
    assert differences and all(16<=x<32 and 160<=y<176 for x,y in differences),differences
    interruptions={}
    for action in ('coin_reveal','coin_hold','service_reveal','service_hold'):
        interruptions[action]=run(action,archive.parent)[0]
    check()
    project.write(out/('attract-instructions-installed-report.json' if args.installed else 'attract-instructions-report.json'),dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),installed=args.installed,cycles=result,exact_pixels=pixels,interruptions=interruptions,limits='Real attract/input/service flows and exact raster pixels; audio disabled. Does not establish physical-board timing or hardware readiness.'))
    print('PASS attract instructions:2 real cycles,9 paced reveals including time-bonus message,15-second hold,native intro/demo,coin/start and service during reveal/hold; exact text/fruit/score/meter pixels and blinking ghost')


if __name__=='__main__':main()
