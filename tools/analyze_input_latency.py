"""Local measurements of unchanged ROM input/turn/sprite timing; no ROM inputs."""
import argparse, hashlib, json, os, subprocess, tempfile
from collections import Counter
from pathlib import Path
import project


def summarize():
    root=project.ROOT/'src/mspac-is-back/build/input-latency'
    reports={name:json.loads((root/name/'report.json').read_text())for name in ('current','current-control','reference','reference-control','soak')}
    assert all(r['passed']for r in reports.values())
    current=reports['current'];soak=reports['soak']
    assert current['source_sha256']==soak['source_sha256']==reports['current-control']['source_sha256']
    assert project.source_digest(project.ROOT/'src/mspac-is-back/asm')==current['source_sha256']
    assert hashlib.sha256(Path(current['archive']).read_bytes()).hexdigest()==current['archive_sha256']
    comparison={}
    for name in ('current','reference'):
        rows=reports[name]['cases'];eligible=[c for c in rows if c['context']['kind']!='blocked']
        blocked=[c for c in rows if c['context']['kind']=='blocked']
        assert all(c['events']['input']['frame']==c['events']['wanted']['frame']==1 and 'turn'not in c['events']for c in blocked)
        data=dict(cases=len(rows),eligible_turn_cases=len(eligible),blocked_cases=len(rows)-len(eligible),events={})
        for event in ('input','wanted','turn','motion','hardware'):
            values=[c['events'][event]for c in eligible]
            assert len(values)==len(eligible)
            data['events'][event]=dict(frames=dict(Counter(int(e['frame'])for e in values)),minimum_ms=min(e['cycles']for e in values)/3072,maximum_ms=max(e['cycles']for e in values)/3072)
        assert data['events']['turn']['frames']=={1:len(eligible)}
        assert data['events']['hardware']['frames']=={2:len(eligible)}
        data['read_to_turn_ms']=[min(c['events']['turn']['cycles']-c['events']['input']['cycles']for c in eligible)/3072,max(c['events']['turn']['cycles']-c['events']['input']['cycles']for c in eligible)/3072]
        comparison[name]=data
    # Paired runs begin from identical fixture/state/tick values. An eligible
    # input must leave frame1 identical and first alter a sprite-sized area in
    # frame2. Exclude blocked turns, where no player response is expected.
    from test_hud_border import png
    raster=[]
    for name in ('current','reference'):
        for path in sorted((root/name/'snap').glob('case-*-frame-1.png')):
            index=int(path.name.split('-')[1]);case=reports[name]['cases'][index-1]
            if case['context']['kind']=='blocked':continue
            row=dict(build=name,case=index,first_different_frame=2,frames=[])
            for frame in (1,2):
                filename=f'case-{index}-frame-{frame}.png'
                w,h,a=png(root/name/'snap'/filename);bw,bh,b=png(root/(name+'-control')/'snap'/filename)
                assert(w,h)==(bw,bh)==(224,288)
                changed=[(x,y)for y in range(h)for x in range(w)if a[y][x]!=b[y][x]]
                assert bool(changed)==(frame==2),(name,index,frame)
                record=dict(frame=frame,different_pixels=len(changed))
                if changed:
                    bounds=[min(x for x,y in changed),min(y for x,y in changed),max(x for x,y in changed),max(y for x,y in changed)]
                    assert bounds[2]-bounds[0]<24 and bounds[3]-bounds[1]<24
                    record['bounds']=bounds
                row['frames'].append(record)
            raster.append(row)
    over=[e for e in soak['full_irq_overruns']if e['category']=='live']
    intervals=soak['consecutive_live_irq_periods']
    assert len(over)==soak['missed_live_periods']==sum(e>76032 for e in intervals)
    assert soak['full_irq_samples']['live']==soak['irq_samples']['live']
    source_reports={name:dict(path=str((root/name/'report.json').relative_to(project.ROOT)),sha256=hashlib.sha256((root/name/'report.json').read_bytes()).hexdigest())for name in reports}
    result=dict(protocol_checks_passed=True,all_active_irqs_within_budget=False,source_sha256=current['source_sha256'],archive_sha256=current['archive_sha256'],reference_source_sha256=reports['reference']['source_sha256'],reference_archive_sha256=reports['reference']['archive_sha256'],cpu_clock_hz=3072000,frame_budget_cycles=50688,frame_budget_ms=16.5,comparison=comparison,paired_raster_checks=raster,
                soak=dict(boards=soak['boards'],live_frames=soak['live_frames'],measured_live_irqs=soak['full_irq_samples']['live'],native_poll_calls=soak['native_poll_calls'],full_live_irq_max_cycles=soak['full_irq_max_cycles']['live'],full_live_irq_max_ms=soak['full_irq_max_cycles']['live']/3072,live_over_budget_updates=len(over),live_over_budget_percent=100*len(over)/soak['full_irq_samples']['live'],consecutive_live_intervals=len(intervals),missed_refresh_intervals=soak['missed_live_periods'],over_budget_boards=dict(Counter(e['board']for e in over)),all_observed_active_overruns_rotated=all((e['board']-1)%18>=9 for e in over),over_budget_during_continuous_play=all(not e['first_after_pause']for e in over),worst_transition_irq_ms=soak['full_irq_max_cycles']['transition']/3072),
                forced_mask_stress=dict(live_over_budget_masked_sections=sum(e['kind']=='live'for e in current['overruns']),max_live_masked_section_cycles=current['max_irq_cycles']['live'],note='All-one movement masks deliberately force movement opportunities; separate from the native-speed assisted soak.'),source_reports=source_reports,
                conclusion='No added whole-frame input latency relative to the source-built original speedup version. Native next-interrupt sprite staging remains. Rare active-play overruns were reproduced, so this is not an all-frames-fit clearance. Retain input behavior; treat CPU headroom as a separate profiling item.',
                limits='Exact unchanged installed release; emulator joystick/CPU/sprite/raster measurements. Latency matrix uses seeded junctions and all-one speed masks. Soak follows native geometry with a joystick bot,99 lives per board and completion seeded after360 active updates. Not exhaustive human gameplay, physical input-to-photon timing, hardware retention, or a ROM modification.')
    project.write(root/'summary.json',result)
    project.write(project.ROOT/'docs/INPUT_LATENCY_RESULTS.json',result)
    print('PASS input audit protocol:',comparison['current']['cases'],'current cases;',comparison['reference']['cases'],'reference cases;',len(raster),'paired rasters.')
    print('Native-speed assisted soak:',len(over),'/',soak['full_irq_samples']['live'],'over-budget active updates; worst',result['soak']['full_live_irq_max_ms'],'ms. ROM unchanged.')


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--quick',action='store_true')
    p.add_argument('--reference',action='store_true')
    p.add_argument('--control',action='store_true')
    p.add_argument('--soak',action='store_true')
    p.add_argument('--summarize',action='store_true')
    args=p.parse_args()
    if args.summarize:
        assert not(args.quick or args.reference or args.control or args.soak)
        summarize();return
    tree='speedup-originals'if args.reference else'mspac-is-back'
    build=project.ROOT/'src'/tree/'build'
    verification=json.loads((build/'verification.json').read_text())
    assert verification['status']=='passed'
    assert project.source_digest(build.parent/'asm')==verification['source_sha256']
    archive=Path(verification['archive']if args.reference else verification['deployment']['archive'])
    digest=hashlib.sha256(archive.read_bytes()).hexdigest()
    assert digest==project.archive_sha256(verification,archive)
    assert not args.soak or not(args.reference or args.control or args.quick)
    label='soak'if args.soak else ('reference'if args.reference else'current')+('-control'if args.control else'')+('-quick'if args.quick else'')
    out=project.ROOT/'src/mspac-is-back/build/input-latency'/label
    out.mkdir(parents=True,exist_ok=True)
    result=out/('input-soak-result.json'if args.soak else'input-latency-result.json');result.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory(prefix='cfg-',dir=out)as cfg:
        cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),
             '-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle',
             '-skip_gameinfo','-seconds_to_run','3000'if args.soak else'600','-autoboot_delay','0','-autoboot_script',
             str(project.ROOT/'tests'/('input-latency-soak.lua'if args.soak else'input-latency.lua')),'-cfg_directory',cfg,'-nvram_directory',str(out/'nvram'),
             '-snapshot_directory',str(out/'snap')]
        env=dict(os.environ,MSPAC_LATENCY_REFERENCE=str(int(args.reference)),MSPAC_LATENCY_CONTROL=str(int(args.control)),MSPAC_LATENCY_QUICK=str(int(args.quick)))
        run=subprocess.run(cmd,cwd=out,capture_output=True,text=True,timeout=180,env=env)
    (out/'mame.log').write_text(run.stdout+run.stderr,encoding='utf-8')
    assert run.returncode==0 and result.exists(),run.stdout+run.stderr
    data=json.loads(result.read_text())
    if args.soak:
        transitions=json.loads((out/'board-start-colors-result.json').read_text())
        data['passed']=transitions['passed']and data['boards']==54
        data['transition_checks']=transitions
    limits=('Real joystick maze following with native ghost/AI/speed logic on54 boards; host supplies99 lives and completion after360 active updates per board. This is assisted bounded play, not an exhaustive natural-play or hardware test.'if args.soak else 'RAM-seeded real maze junctions and native movement/IRQ/joystick/sprite code. All-one movement masks are a controlled load, not a natural-play benchmark. Frame1 is next completed emulated frame after request. Excludes host devices, monitor latency and physical hardware validation.')
    data.update(source_sha256=verification['source_sha256'],archive=str(archive),archive_sha256=digest,
                cpu_clock_hz=3072000,frame_budget_cycles=50688,
                limits=limits)
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==digest
    project.write(out/'report.json',data)
    if args.soak:
        print(label,data['boards'],'boards;',data['live_frames'],'live frames;',data['max_irq_cycles'],flush=True)
    else:
        print(label,len(data['cases']),'cases; errors:',data['errors'],flush=True)
        for case in data['cases'][:4]:print(case,flush=True)
    assert data['passed'],data.get('errors',data.get('transition_checks'))


if __name__=='__main__':main()
