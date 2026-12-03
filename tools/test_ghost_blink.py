"""MAME integration checks for the timed ghost-reversal eye warning."""
from pathlib import Path
import argparse,hashlib,json,subprocess
import project
from test_hud_border import png


def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--installed',action='store_true');args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text());info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    assert v['status']=='passed' and v['packaged'] and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    def check():
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    check();runtime=out/('ghost-blink-installed' if args.installed else 'ghost-blink');runtime.mkdir(exist_ok=True)
    evidence=runtime/'ghost-blink-result.json';evidence.unlink(missing_ok=True)
    command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','600','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/ghost-blink.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=120);(runtime/'mame.log').write_text(run.stdout+run.stderr)
    assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
    r=json.loads(evidence.read_text());assert r['passed'],(len(r['failures']),r['failures'][:16])
    assert len(r['cases'])==2656,len(r['cases'])
    assert r['decoder_trap_reads']==0
    # Count actual rendered closes over the full warning on a fast-tier board.
    # Six complete16-tick pulses fit even a300-tick (five-second) interval.
    by_tick={c['remaining']:c for c in r['cases'] if c['level']==29 and c['slot']==0 and c['kind']=='normal' and 1<=c['remaining']<=180}
    warning=[by_tick[t]for t in sorted(by_tick,reverse=True)]
    assert len(warning)==180
    spans=[]
    for c in warning:
        if (c['frames'][0]&0x3f)in(0x39,0x3a):
            if not spans or spans[-1][-1]!=c['remaining']+1:spans.append([])
            spans[-1].append(c['remaining'])
    assert [(s[0],s[-1],len(s))for s in spans]==[(180,165,16),(148,133,16),(116,101,16),(84,69,16),(52,37,16),(20,5,16)]
    r['complete_warning_pulses']=len(spans)
    r['closed_ticks_per_pulse']=16
    # Completed PNGs catch swapped graphics planes as well as incorrect colors,
    # silhouettes, foot phases, eyes and screen orientation on the real renderer.
    graphics=(out/'assets/5f').read_bytes()
    line_colors=((0,255,255),(255,0,0),(33,33,255),(71,0,255))
    body_colors={1:(255,0,0),3:(255,184,255),5:(0,255,255),7:(255,184,81)}
    pulse_bodies={1:(184,0,0),3:(184,71,174),5:(71,184,174),7:(222,151,81)}
    def normalized(pixels):
        left=min(x for x,y in pixels);top=min(y for x,y in pixels)
        return {(x-left,y-top):rgb for (x,y),rgb in pixels.items()}
    bitmap_checks=0
    for c in r['cases']:
        if not c['snapshot']:continue
        w,h,rows=png(runtime/'snap'/c['snapshot']);assert (w,h)==(224,288)
        remaining={(x,y):rows[y][x] for y in range(h) for x in range(w) if rows[y][x]!=(0,0,0)}
        accounted=set()
        for ghost,palette in enumerate((1,3,5,7)):
            body=pulse_bodies[palette] if c['kind']=='art-closed' else body_colors[palette]
            outline=[p for p,rgb in remaining.items()if rgb==body]
            assert outline,(c['snapshot'],ghost)
            left,right=min(x for x,y in outline),max(x for x,y in outline)
            top,bottom=min(y for x,y in outline),max(y for x,y in outline)
            component={p:rgb for p,rgb in remaining.items()if left<=p[0]<=right and top<=p[1]<=bottom}
            accounted.update(component)
            grid=project.sprite_pixels(graphics,c['frames'][ghost]&0x3f)
            colors={1:line_colors[ghost] if c['kind']=='art-closed' else (222,222,255),2:(33,33,255),3:body}
            expected={(x,y):colors[pen] for y,row in enumerate(grid) for x,pen in enumerate(row) if pen}
            assert normalized(component)==normalized(expected),(c['snapshot'],ghost)
            if c['kind']=='art-closed':
                assert c['palettes'][ghost]==palette+3
                assert sum(rgb==line_colors[ghost] for rgb in component.values())==12
                assert sum(pen==1 for row in grid for pen in row)==12
                assert not any(pen==2 for row in grid for pen in row)
                assert sum(pen==3 for row in grid for pen in row)==(64 if c['foot']==0 else 66)
                native=project.sprite_pixels(graphics,0x20+c['foot'])
                assert grid[12:]==native[12:],'Warning must preserve all three native foot rows'
            bitmap_checks+=1
        assert accounted==set(remaining),'Unexpected pixels outside the four ghosts'
    assert bitmap_checks==32,bitmap_checks
    r['rendered_ghost_bitmap_checks']=bitmap_checks
    live=runtime/'gameplay';live.mkdir(exist_ok=True)
    live_evidence=live/'ghost-blink-gameplay-result.json';live_evidence.unlink(missing_ok=True)
    live_command=command.copy();live_command[live_command.index(str(project.ROOT/'tests/ghost-blink.lua'))]=str(project.ROOT/'tests/ghost-blink-gameplay.lua')
    run=subprocess.run(live_command,cwd=live,capture_output=True,text=True,timeout=90)
    (live/'mame.log').write_text(run.stdout+run.stderr)
    assert run.returncode==0 and live_evidence.exists(),run.stdout+run.stderr
    gameplay=json.loads(live_evidence.read_text());assert gameplay['passed'],gameplay['failures'][:12]
    assert len(gameplay['life_rounds'])==2 and gameplay['first_warning_counter']==gameplay['initial_deadline']-180 and gameplay['decoder_trap_reads']==0
    assert all(life['initial_deadline']==420 and life['first_warning']==life['pursuit_start']==240 for life in gameplay['life_rounds'])
    assert all(1620<=d<=2040 and d%60==0 for life in gameplay['life_rounds'] for d in life['intervals'])
    r['actual_gameplay']=gameplay
    # Run the complete original death state machine in the source-built fast
    # reference and variation, comparing displayed pixels rather than aliases.
    deaths={}
    for tree in ('speedup-originals','mspac-is-back'):
        validation=json.loads((project.ROOT/'src'/tree/'build/verification.json').read_text())
        archive_for_death=Path(validation['archive']) if tree=='speedup-originals' else archive
        where=runtime/('death-'+tree);where.mkdir(exist_ok=True)
        result_file=where/'ghost-blink-death-result.json';result_file.unlink(missing_ok=True)
        death_command=command.copy()
        death_command[death_command.index(str(archive.parent))]=str(archive_for_death.parent)
        death_command[death_command.index(str(project.ROOT/'tests/ghost-blink.lua'))]=str(project.ROOT/'tests/ghost-blink-death.lua')
        run=subprocess.run(death_command,cwd=where,capture_output=True,text=True,timeout=90)
        (where/'mame.log').write_text(run.stdout+run.stderr)
        assert run.returncode==0 and result_file.exists(),run.stdout+run.stderr
        deaths[tree]=(json.loads(result_file.read_text()),where,((project.resolve(project.config()['rom_inputs'])/'5f') if tree=='speedup-originals' else out/'assets/5f').read_bytes())
    native,native_dir,native_gfx=deaths['speedup-originals'];modified,modified_dir,modified_gfx=deaths['mspac-is-back']
    assert len(native['frames'])==len(modified['frames']) and len(native['frames'])>=500
    # Compare through the actual death/life-decrement handoff. Subsequent maze
    # reconstruction already differs from the native fast reference (rotation
    # helpers/HUD), so it is covered separately by real board-transition tests.
    def death_end(records):
        return next(i+1 for i,c in enumerate(records) if c['timer']==440 and c['state']!=3)
    stop=death_end(native['frames']);assert stop==death_end(modified['frames'])==220
    for a,b in zip(native['frames'][:stop],modified['frames'][:stop]):
        assert {k:v for k,v in a.items() if k!='shape'}=={k:v for k,v in b.items() if k!='shape'},(a,b)
        assert project.sprite_pixels(native_gfx,a['shape']&0x3f)==project.sprite_pixels(modified_gfx,b['shape']&0x3f),(a,b)
        if b['dead']:assert (b['shape']&0x3f) not in (0x38,0x39,0x3a,0x3e),b
    assert native['frames'][-1]['state']==modified['frames'][-1]['state']==3
    assert native['frames'][-1]['dead']==modified['frames'][-1]['dead']==0
    assert native['samples']==modified['samples']
    death_rasters=0
    for c in native['samples']:
        if c['elapsed']<91:continue # before this, ghosts have not all cleared.
        nw,nh,nrows=png(native_dir/'snap'/c['name']);mw,mh,mrows=png(modified_dir/'snap'/c['name'])
        assert (nw,nh)==(mw,mh)==(224,288) and nrows[:272]==mrows[:272],c # fixed HUD intentionally differs
        death_rasters+=1
    assert death_rasters==11,death_rasters
    r['native_death_frames_compared']=stop
    r['native_death_rasters_compared']=death_rasters
    r['native_death_raster_region']='Full224x272 playfield/scores; user-requested bottom HUD tested separately by test_hud_meters.py'
    check();r.update(source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],archive=str(archive),installed=args.installed,clone_overrides=overrides,
        limits='RAM-seeded execution of packaged original scheduler/renderer, warning windows and exclusions; not full gameplay or physical timing.')
    (out/('ghost-blink-installed-report.json' if args.installed else 'ghost-blink-report.json')).write_text(json.dumps(r,indent=2)+'\n')
    print('PASS ghost blink:',len(r['cases']),'warning-window/state/direction/foot/cabinet/rotation/scheduler cases; native game state/color shadows preserved; six eye/body pulses, deeper bodies and twelve contrasting eyelid pixels per ghost; no decoder-trap reads')
if __name__=='__main__':main()
