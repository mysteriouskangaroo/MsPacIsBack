"""Reproduce stale fruit-popup cleanup using only source-built chips and real IRQ timers."""
from pathlib import Path
import argparse,json,hashlib,os,subprocess,zipfile
import project

def package(where,build):
    where.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(where/'mspacmnf.zip','w',zipfile.ZIP_DEFLATED) as z:
        for name,_,_ in project.CHIPS:z.writestr('pacfast.6f' if name=='pacman.6f' else name,(build/'chips'/name).read_bytes())
        for name,_ in project.ASSETS:z.writestr(name,(build/'assets'/name).read_bytes())
    return where

def measure(where,rompath,canonical=False,script="fruit-popup"):
    assert script in ("fruit-popup","fruit-popup-timers","fruit-popup-allocation")
    where.mkdir(parents=True,exist_ok=True);evidence=where/(script+'-result.json');evidence.unlink(missing_ok=True)
    command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(rompath),'-noreadconfig','-rompath',str(rompath),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','3000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests'/(script+'.lua')),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    env=dict(os.environ,MSPAC_FRUIT_CANONICAL='1' if canonical else '0',MSPAC_PROJECT_ROOT=str(project.ROOT))
    p=subprocess.run(command,cwd=where,env=env,capture_output=True,text=True,timeout=180)
    (where/'mame.log').write_text(p.stdout+p.stderr)
    assert p.returncode==0 and evidence.exists(),p.stdout+p.stderr
    r=json.loads(evidence.read_text());assert r['passed'],r['failures']
    return r

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');p.add_argument('--reproduce-only',action='store_true');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';runtime=out/('fruit-popup-installed' if args.installed else 'fruit-popup');runtime.mkdir(exist_ok=True)
    baseline=out/'fruit-popup-baseline'
    if args.reproduce_only:
        r=measure(runtime/'before',package(runtime/'before-roms',baseline))
        native=project.ROOT/'src/speedup-originals/build'
        native_v=json.loads((native/'verification.json').read_text())
        assert native_v['status']=='passed' and native_v['source_sha256']==project.source_digest(project.ROOT/'src/speedup-originals/asm')
        stock=measure(runtime/'canonical',Path(native_v['archive']).parent,True)
        audit=measure(runtime/'allocation-audit',package(runtime/'allocation-roms',baseline),script='fruit-popup-allocation')
        boards=json.loads((runtime/'allocation-audit/board-start-colors-result.json').read_text())
        assert audit['frames']>=10000 and audit['reads']==0 and boards['passed'] and boards['boards']==93
        for name,d in [('variation_before',r),('canonical_speedup',stock)]:
            vanished=[c for c in d['cases'] if c['vanished']]
            print(name,':',len(d['cases']),'cases;',len(vanished),'disappearing fruits; popup lengths',sorted({c['popup_frames'] for c in d['cases'] if c['popup_frames']}),'; spare reads',d['spare_region_reads'])
            assert vanished and all(c['pending_before_spawn']>0 for c in vanished)
            assert d['spare_region_reads']==0 and d['decoder_trap_reads']==0
        project.write(out/'fruit-popup-reproduction.json',dict(passed=True,before_source_sha256=json.loads((baseline/'verification.json').read_text())['source_sha256'],variation_before=r,canonical_speedup=stock,spare_allocation_audit=audit,limits='RAM seeds for thresholds and contacts; releases, collection, awards and delayed callbacks execute actual source-built game code.'))
        return
    v=json.loads((out/'verification.json').read_text());info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    def check():
        assert v['status']=='passed' and v['packaged'] and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    check();r=measure(runtime/'after',archive.parent);timers=measure(runtime/'timer-slots',archive.parent,script='fruit-popup-timers');check()
    assert timers['cases']==642 and timers['decoder_trap_reads']==0
    assert len(r['cases'])==71 and not any(c['vanished'] for c in r['cases'])
    assert r['release_timing_samples']==r['release_irq_samples']==139 and r['release_iff1_nonzero']==0
    assert 0<r['max_release_cycles']<=1022 and 0<r['max_release_irq_cycles']<50688
    assert sum(c['same_irq'] for c in r['cases'])==4
    assert r['decoder_trap_reads']==0
    for c in r['cases']:
        if c['action']=='collect':assert c['second_popup_timers']==1 and 100<=c['popup_frames']<=135,c
        if c['action']=='leave':assert c['second_fruit_frames']>=150,c
    r.update(timer_slot_checks=timers,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),installed=args.installed,clone_overrides=overrides,limits='Seeded thresholds/contacts and parked player; exact installed physical chips, real releases/IRQ timers/awards/natural fruit exits; not full gameplay or hardware timing.')
    project.write(out/('fruit-popup-installed-report.json' if args.installed else 'fruit-popup-report.json'),r)
    print('PASS fruit popup:',len(r['cases']),'real lifecycle cases;642 timer-slot/register/RAM checks; second fruit survives stale timeout and exits naturally; second pickups get a single full-duration popup; scores correct for both players; no decoder traps')
if __name__=='__main__':main()
