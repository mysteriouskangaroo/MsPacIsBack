"""Exact-package HUD meters, life/history spacing, unchanged attract and graphics."""
from pathlib import Path
import argparse,hashlib,json,os,subprocess,zipfile
import project, high_scores
from test_hud_border import png
from test_attract_title import assert_attract_raster


def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--installed',action='store_true');args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text());info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    assert v['status']=='passed' and v['packaged'] and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    def check():
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    check();runtime=out/('hud-meters-installed' if args.installed else 'hud-meters');runtime.mkdir(exist_ok=True)
    def run(script,where,rompath):
        where.mkdir(exist_ok=True)
        cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(rompath),'-noreadconfig','-rompath',str(rompath),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','600','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests'/script),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        p=subprocess.run(cmd,cwd=where,capture_output=True,text=True,timeout=120);(where/'mame.log').write_text(p.stdout+p.stderr)
        assert p.returncode==0,p.stdout+p.stderr
    evidence=runtime/'hud-meters-result.json';evidence.unlink(missing_ok=True);run('hud-meters.lua',runtime,archive.parent)
    r=json.loads(evidence.read_text());assert r['passed'],r['failures'][:20]
    assert len(r['cases'])==540 and r['decoder_trap_reads']==0
    art=json.loads((project.ROOT/'src/mspac-is-back/asm/graphics/hud-meters-pixels.json').read_text())
    colors={'.':(0,0,0),'0':(0,0,0),'1':(222,222,255),'2':(33,33,255),'3':(255,0,0)}
    checks=0
    for c in r['cases']:
        if not c['snapshot']:continue
        w,h,rows=png(runtime/'snap'/c['snapshot']);assert (w,h)==(224,288)
        assert all(rows[y][x]==(0,0,0) for y in range(272,288) for x in range(117,123)), 'missing six-pixel gap between meters'
        assert all(rows[y][x]==(0,0,0) for y in (*range(272,276),*range(284,288)) for x in range(88,152)), 'meters need equal four-pixel vertical padding'
        # Five full16px life slots end at80; the single fruit starts at160.
        assert 88-5*16 == 160-(88+64) == 8
        assert all(rows[y][x]==(0,0,0) for y in range(272,288) for x in (*range(80,88),*range(152,160))), 'missing equal outer padding around centered meters'
        for x,y,icon,fill,palette in ((88,276,'1f',c['speed_pixels'],1),(120,276,'24',c['energy_pixels'],5)):
            cells=[(icon,palette)]
            for i in range(3):
                amount=min(fill,8);cells.append(({2:'2f',3:'77',4:'77',5:'8f'}.get(amount,'15'),palette if amount else 0x19));fill=max(0,fill-8)
            partial_cap=icon=='1f' and c['speed_pixels']==18
            if icon=='1f' and not partial_cap:cells[-1]=('11',cells[-1][1])
            for i,(glyph,pal) in enumerate(cells):
                grid=art[glyph]
                if glyph=='77':grid=['........','11111111','3333....','3333....','3333....','3333....','11111111','........']
                if partial_cap and i==3:
                    grid=['........','11111...','33......','33......','33......','33......','11111...','........']
                for dy,row in enumerate(grid):
                    for dx,pen in enumerate(row):
                        color=((0,0,0) if pal==0x19 else (0,255,255) if pal==5 else colors['3']) if pen=='3' else colors[pen]
                        assert rows[y+dy][x+i*8+dx]==color,(c['board'],glyph,pal,dx,dy)
                        checks+=1
        # Independent filled-column count catches a visually full end cap that
        # a tile-only assertion would miss. Both rails and gap stay in bounds.
        speed_fill=sum(rows[278][x]==(255,0,0) for x in range(96,117))
        energy_fill=sum(rows[278][x]==(0,255,255) for x in range(128,152))
        assert speed_fill==c['speed_pixels'] and energy_fill==c['energy_pixels'],(c['board'],speed_fill,energy_fill)
    # No RAM seeds: actual coin/start must draw correct stats throughout initial READY.
    startup=[]
    for players in (1,2):
        os.environ['MSPAC_HUD_PLAYERS']=str(players)
        where=runtime/('startup-'+str(players));run('hud-meter-startup.lua',where,archive.parent)
        start=json.loads((where/'hud-meter-startup-result.json').read_text());assert start['passed'],start
        assert start['players']==players and start['ready_frames']>=30 and start['meter_frames']==start['first_active']-start['first_ready']+1
        startup.append(start)
    os.environ.pop('MSPAC_HUD_PLAYERS',None)
    endings=[]
    for players,credits in ((1,0),(1,2),(1,255),(2,0)):
        os.environ['MSPAC_HUD_PLAYERS']=str(players);os.environ['MSPAC_HUD_END_CREDITS']=str(credits)
        where=runtime/f'game-over-{players}-{credits}';run('hud-meter-game-over.lua',where,archive.parent)
        end=json.loads((where/'hud-meter-game-over-result.json').read_text());assert end['passed'],end
        endings.append(end)
    os.environ.pop('MSPAC_HUD_PLAYERS',None);os.environ.pop('MSPAC_HUD_END_CREDITS',None)
    # Emit only a previous SOURCE-BUILT baseline; never read original CPU inputs.
    baseline=out/'hud-meter-baseline';rompath=runtime/'baseline-roms';rompath.mkdir(exist_ok=True)
    with zipfile.ZipFile(rompath/'mspacmnf.zip','w',zipfile.ZIP_DEFLATED) as z:
        for name,origin,size in project.CHIPS:z.writestr('pacfast.6f' if name=='pacman.6f' else name,(baseline/'chips'/name).read_bytes())
        for name,size in project.ASSETS:z.writestr(name,(baseline/'assets'/name).read_bytes())
    for name,path in (('baseline',rompath),('modified',archive.parent)):run('hud-meter-attract.lua',runtime/('attract-'+name),path)
    snapshots=0
    for frame in (1000,1500):
        name='attract-'+str(frame)+'.png'
        assert_attract_raster(png(runtime/'attract-baseline/snap'/name),png(runtime/'attract-modified/snap'/name),(out/'assets/5e').read_bytes(),historical_quotes=True)
        snapshots+=1
    for name in ('baseline','modified'):
        audit=json.loads((runtime/('attract-'+name)/'attract-glyph-audit.json').read_text())
        assert audit['frames']==10000 and audit['unsafe_writes']==0
    before=(baseline/'assets/5e').read_bytes();after=(out/'assets/5e').read_bytes();score_slots=json.loads((project.ROOT/'src/mspac-is-back/asm/graphics/help-scores.json').read_text())['glyphs'];allowed={p for g in (*project.HUD_METER_GLYPHS,*project.HUD_CENTER_GLYPHS,*project.CLEAR_BONUS_GLYPHS,0x26,*score_slots,*range(0xc8,0xce),*range(0xf6,0xfa)) for p in range(g*16,(g+1)*16)}
    for e in json.loads((project.ROOT/'src/mspac-is-back/asm/manifest.json').read_text())['act6_graphics']['glyphs']:allowed.update(range(e['glyph']*16,(e['glyph']+1)*16))
    allowed.update(range(0x7f0,0x800))
    allowed.update(range(0x260,0x270)) # Guarded retired quote -> challenge question mark.
    allowed.update(high_scores.arrow_offsets('5e'))
    assert all(x==y for i,(x,y) in enumerate(zip(before,after)) if i not in allowed)
    check();r.update(source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),installed=args.installed,clone_overrides=overrides,
        initial_ready=startup,game_over=endings,horizontal_gap_pixels=6,outer_padding_pixels=8,vertical_padding_pixels=4,visible_y=[276,283],history_slots=1,meter_group_bounds=[88,151],exact_meter_pixels_checked=checks,attract_rasters_checked=snapshots,audited_attract_frames=10000,limits='Source-built call stubs and board/final-life/remaining-credit seeds; real opening/restart READY and native game-over cleanup. Exact displayed HUD pixels and previous source-built introduction comparison. Not complete gameplay or physical timing.')
    (out/('hud-meters-installed-report.json' if args.installed else 'hud-meters-report.json')).write_text(json.dumps(r,indent=2)+'\n')
    print('PASS HUD meters:540 cases/all256 boards/both players/0-5 lives; exact meter pixels',checks,'; real one/two-player initial READY;2 introduction rasters and10000 attract frames with glyph writes limited to exact help-meter cells; no gameplay RAM writes or decoder traps')
if __name__=='__main__':main()
