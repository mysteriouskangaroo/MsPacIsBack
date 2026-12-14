"""Act6: exact-package natural completion, final scores, music and player endings."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import subprocess
import tempfile
import project, high_scores
from stock_prom_test_support import stock_cpu_offsets, stock_asset_offsets, assert_stock_asset
from test_fruit_collision import collision_changes
from test_ghost_collision import ghost_collision_changes
from maze_test_support import maze_data_offsets
from stage_hud_test_support import stage_hud_offsets
from continue_test_support import continue_offsets
from freeplay_test_support import freeplay_offsets


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--installed',action='store_true')
    args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build'
    v=json.loads((out/'verification.json').read_text())
    info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    def verify():
        assert v['status']=='passed' and v['packaged']
        assert project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    verify();results={}
    # All art comes from the pre-change source-built package. Preserve every
    # unrelated glyph, including diagnostic digits and border tiles.
    import generate_hybrid_mazes as art
    manifest=json.loads((project.ROOT/'src/mspac-is-back/asm/manifest.json').read_text())
    predecessor=out/'act6-gameover-baseline'
    for name,_,_ in project.CHIPS:
        old=(predecessor/'chips'/name).read_bytes();new=(out/'chips'/name).read_bytes()
        allowed=set(range(0x418,0x420))if name=='pacman.6j'else{project.bitswap(a-0x3000,(11,3,7,9,10,8,6,5,4,2,1,0))for a in range(0x38bc,0x38dc)}if name=='u7'else set()
        if name=='pacman.6j':
            # Independently pixel-checked instruction spacing and its moved
            # Galaxian color corner; no finale code/data occupies these bytes.
            allowed.update((0x43a,0x50e,0x512,0x516,0x51a,0x5ca,0x5e1,0x5f6,0x609))
            # The saved predecessor also predates the fruit/time-bonus record
            # reorder. Build metadata and the instruction pixel test pin all
            # four records; their fixed B5C9-B624 allocation contains no code.
            allowed.update(range(0x5c9,0x625))
            allowed.update(range(0x5a0,0x5a4)) # Equal-length EYES->FACE help text; exact instruction-pixel test.
        if name=='pacman.6e':
            allowed.update((*range(0x4ea,0x4f2),0xffe,0xfff)) # Separately tested fruit-sound release wrapper.
        if name=='u5':
            allowed.update(project.bitswap(a-0x8000,(8,7,5,9,10,6,3,4,2,1,0))for a in range(0x8784,0x8787))
        # Independently guarded shared reversal picker and setup hook.
        if name=='pacman.6e':allowed.update((*range(0x837,0x83a),*range(0xe0,0xe4)))
        if name=='pacman.6h':allowed.update((*range(0x130,0x16b),0xffe,0xfff))
        if name=='pacman.6j':allowed.update(range(0xc00,0xc50))
        # The saved game-over predecessor predates the separately guarded
        # pursuit warning and updated speed fractions. Keep the code allowance
        # narrow; source build pins these existing helper instructions.
        if name=='pacman.6e':allowed.update(range(0xe46,0xe49))
        if name=='pacman.6j':
            allowed.update(range(0xc50,0xc80))
            # Independently checked7500/75sec bonus and19-36 one-second duration.
            allowed.update((*range(0x8bb,0x8dc),*range(0xdf0,0xe1e)))
            allowed.update((0xde4,0xdea,0xded))
            # Only LD HL operand words in the unchanged hybrid helper body.
            allowed.update((*range(0x819,0x81b),*range(0x852,0x854),*range(0x86a,0x86c)))
        if name=='u6':
            # LD DE's directory operand at94BF/C0; the opcode/selector stay exact.
            allowed.update(project.bitswap(a-0x9000,(3,7,9,10,8,6,5,4,2,1,0))for a in (0x94bf,0x94c0))
        allowed.update(maze_data_offsets(name))
        allowed.update(stage_hud_offsets(name)|continue_offsets(name)) # Independently checked counter/bonus and wider meter spans.
        if name=='pacman.6f':allowed.update((0x63d,0xffe,0xfff)) # Independently pixel/timer-checked six-pulse warning.
        allowed.update(stock_cpu_offsets(name)|freeplay_offsets(name))
        allowed.update(collision_changes(name)) # Separately verified pickup instructions/overlay/constants.
        allowed.update(ghost_collision_changes(name)) # Independently checked post-player contact guard.
        assert len(old)==len(new)and all(a==b or i in allowed for i,(a,b)in enumerate(zip(old,new))),('Unexpected game-over CPU change',name)
    for name,_ in project.ASSETS:
        old=(predecessor/'assets'/name).read_bytes();new=(out/'assets'/name).read_bytes()
        assert all(a==b or i in (project.GHOST_BLINK_ASSET_OFFSETS.get(name,set())|stock_asset_offsets(name)|high_scores.arrow_offsets(name)) or (name=='5e'and i//16 in (0x2b,0x2c,0xac,0xad))for i,(a,b)in enumerate(zip(old,new))),('Game-over cleanup must preserve other graphics/PROM',name)
    before=(out/'act6-celebration-baseline/assets/5e').read_bytes();after=(out/'assets/5e').read_bytes()
    changed={0x7f,high_scores.ARROW_GLYPH}|{e['glyph'] for e in manifest['act6_graphics']['glyphs']}|{0x2b,0x2c,0xac,0xad}
    assert all(a==b or i//16 in changed for i,(a,b)in enumerate(zip(before,after)))
    baby=[row for g in (0x19,0x1a)for row in art.wall_pixels(before[g*16:g*16+16])]
    first=next(i for i,row in enumerate(baby)if any(row));pixels=tuple(baby[first:first+8])
    for g in (0x27,0x11,0x1f,0x2f):
        assert art.wall_pixels(after[g*16:g*16+16])==pixels
        pixels=tuple(tuple(pixels[7-x][y]for x in range(8))for y in range(8))
    runtime=out/('act6-installed' if args.installed else 'act6')
    for case in ('one','rack','p1','p2','both'):
        where=runtime/case;where.mkdir(parents=True,exist_ok=True)
        evidence=where/'act6-gameplay-result.json';evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig',
                 '-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle',
                 '-skip_gameinfo','-seconds_to_run','3000','-autoboot_delay','0',
                 '-autoboot_script',str(project.ROOT/'tests/act6-gameplay.lua'),
                 '-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        with tempfile.TemporaryDirectory(prefix='inputs-',dir=where) as settings:
            command[command.index('-cfg_directory')+1]=str(Path(settings)/'cfg')
            run=subprocess.run(command,cwd=where,capture_output=True,text=True,timeout=90,
                               env=dict(os.environ,MSPAC_ACT6_CASE=case))
        (where/'mame.log').write_text(run.stdout+run.stderr)
        assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
        r=json.loads(evidence.read_text());assert r['passed'],r['failures']
        assert r['awards']==20*len(r['scenes'])
        for scene in r['scenes']:
            animation=scene['animation'];assert len(animation)==128
            assert {f['baby_phase']for f in animation}==set(range(128))
            # Every full cycle has distinct ascent, fixed-height spinning, descent.
            for stage,count in (('up',32),('spin',64),('down',32)):
                frames=[f for f in animation if f['baby_stage']==stage];assert len(frames)==count
                if stage=='spin':
                    assert {f['baby_row']for f in frames}=={0}
                    ordered=sorted(frames,key=lambda f:-f['baby_phase'])
                    assert [f['baby']for f in ordered[::8]]==[0x2f,0x1f,0x11,0x27]*2
                else:
                    assert {f['baby']for f in frames}=={0x27}
                    assert {f['baby_row']for f in frames}=={0,1,2,3}

        if case in ('one','rack','both'):
            from test_hud_border import png
            winner=r['scenes'][-1];assert winner['gameover_frames']>=30
            samples=[]
            for sample in (4,30):
                rows=png(where/f"snap/gameover-player-{winner['player']+1}-{sample}.png")[2]
                for y in range(288):
                    for x in range(224):
                        allowed=(72<=x<152 and 160<=y<168)or(64<=x<160 and 208<=y<216)or(80<=x<144 and 224<=y<232)or(0<=x<112 and 280<=y<288)
                        if not allowed:assert rows[y][x]==(0,0,0),('Leftover game-over pixel',case,sample,x,y)
                # Stable snapshots prove no cast/frame remains animated behind the text.
                samples.append(rows)
            assert samples[0]==samples[1],'Game-over screen must remain static'

        # Source-built canonical Chase note/pitch stream is also exercised by
        # test_missy_intermission.py. Finale must restore its exact 1280 ticks.
        for scene in range(1,len(r['scenes'])+1):
            for voice in (1,2):
                notes=[n for n in r['notes'] if n['scene']==scene and n['voice']==voice]
                ends=[n for n in r['ends'] if n['scene']==scene and n['voice']==voice]
                assert len(notes)==(89 if voice==1 else 118),(case,scene,voice,len(notes))
                assert sum(n['duration'] for n in notes)==1280
                assert len(ends)==1 and ends[0]['frame']-notes[0]['frame']==1280
                reference=project.ROOT/'src/speedup-originals/build/missy/music-result.json'
                if reference.exists():
                    old=[n for n in json.loads(reference.read_text())['notes'] if n['case']==2 and n['voice']==voice]
                    assert len(old)==len(notes)
                    for a,b in zip(old,notes):
                        for key in ('note','duration','pointer','wave','octave','volume','kind','frequency'):
                            assert a[key]==b[key],(case,scene,voice,key,a,b)
                        assert a['frame']-old[0]['frame']==b['frame']-notes[0]['frame']
        if case=='one':
            from test_hud_border import png
            old=png(out/'missy/snap/case-1-frame-40.png')[2]
            new=png(where/'snap/act6-clapper-40.png')[2]
            for y in range(88,128):
                for x in range(40,80):
                    if not(64<=x<72 and 112<=y<120):assert old[y][x]==new[y][x],('native clapper pixels',x,y)
        results[case]=r;verify()
        print('PASS Act6',case,':',len(r['scenes']),'wins;',r['awards'],'native awards;',r['max_scene_irq_cycles'],'max Act6 IRQ cycles',flush=True)
    project.write(out/('act6-installed-report.json' if args.installed else 'act6-report.json'),dict(
        passed=True,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),
        archive=str(archive),clone_overrides=overrides,installed=args.installed,results=results,
        limits='RAM-seeded completion/scores/deaths after real coin/start. Actual native IRQ/scoring/music/closing/handoffs/new games. Not interactive gameplay, listening or physical hardware timing validation.'))


if __name__=='__main__':main()
