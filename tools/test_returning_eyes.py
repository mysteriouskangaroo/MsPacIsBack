"""Actual continued-game energizers, simultaneous contacts and returning-eye sprites."""
import argparse,concurrent.futures,hashlib,json,os,subprocess,tempfile
from pathlib import Path
import project
from stock_prom_test_support import stock_cpu_offsets, stock_asset_offsets, assert_stock_asset
from freeplay_test_support import freeplay_offsets
from continue_test_support import continue_offsets

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--installed',action='store_true');p.add_argument('--reproduce-only',action='store_true');p.add_argument('--quick',action='store_true');p.add_argument('--control',action='store_true',help='Exercise the same pickups/returns before any continue')
    p.add_argument('--reference',action='store_true',help='Prove the pre-existing bug in the source-built unchanged speedup reference')
    args=p.parse_args();out=project.ROOT/'src/mspac-is-back/build';base=out/'ghost-eyes-baseline'
    if args.reference:
        assert not args.installed
        args.reproduce_only=True;args.control=True;args.quick=True
    source=project.ROOT/'src/speedup-originals/build'if args.reference else base if args.reproduce_only else out
    v=json.loads((source/'verification.json').read_text())
    archive=Path(v['archive'])if args.reference else base/'mame-roms/mspacman.7z'if args.reproduce_only else Path((v['deployment']if args.installed else v)['archive'])
    assert v['status']=='passed'and v['packaged']
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
    asm=project.ROOT/'src/speedup-originals/asm'if args.reference else base/'asm'if args.reproduce_only else project.ROOT/'src/mspac-is-back/asm'
    assert project.source_digest(asm)==v['source_sha256']
    power_pointer=''
    if args.reference:
        for override in project.runtime_overrides(v):assert hashlib.sha256(Path(override['path']).read_bytes()).hexdigest()==override['sha256']
        # Find the native Ms.1 four-word energizer table in source-built banks;
        # old source versions store it at a different address from the hybrids.
        bank=project.decode({name:(source/'chips'/name).read_bytes()for name,_,_ in project.CHIPS})[1]
        power_pointer=bank.find((out/'cpu-enabled.bin').read_bytes()[0x8800:0x8808]);assert power_pointer>=0
    changed={}
    if not args.reproduce_only:
        for name,_,size in project.CHIPS:
            old=(base/'chips'/name).read_bytes();new=(out/'chips'/name).read_bytes()
            differences={i for i,(a,b)in enumerate(zip(old,new))if a!=b}
            # Separately validated mixed-speed warning is confined to1633..1641;
            # returning-eye exclusions and helper entry/exit addresses stay intact.
            allowed={*range(0xaa1,0xab1),*range(0x633,0x642),0xffe,0xfff}if name=='pacman.6f'else set()
            # Separately source-guarded and lifecycle-tested bonus/duration helpers.
            if name=='pacman.6j':allowed.update((*range(0x8bb,0x8dc),*range(0xdf0,0xe1e)))
            # Accept-only score reset in existing continue padding; separately
            # source-guarded and tested for both players/high-score preservation.
            if name=='pacman.6j':allowed.update((*range(0x997,0x99a),*range(0x9b7,0x9c7)))
            # One orphan credit glyph cleared on saved-maze redraw/handoff.
            if name=='pacman.6j':allowed.update((*range(0x8b6,0x8bb),*range(0x9c7,0x9d1)))
            allowed.update(stock_cpu_offsets(name)|freeplay_offsets(name)|continue_offsets(name))
            assert len(old)==len(new)==size and differences<=allowed,(name,sorted(differences))
            changed[name]=len(differences)
        for old in(base/'assets').rglob('*'):
            if old.is_file():assert_stock_asset(old,out/'assets'/old.relative_to(base/'assets'))
    levels=[0]if args.quick else[0,5,6,7,8,9,14,15,16,17,18,26,27,36,53]
    cases=[(g,player,level)for level in levels for player in([0]if args.quick else[0,1])for g in range(4)]
    tag='reference'if args.reference else'reproduction'if args.reproduce_only else'installed'if args.installed else'built'
    if args.control:tag+='-control'
    if args.quick and not args.reference:tag+='-quick'
    def run(case):
        ghost,player,level=case;where=out/f'returning-eyes-{tag}'/f'g{ghost}-p{player}-s{level+1}';where.mkdir(parents=True,exist_ok=True)
        evidence=where/'continue-screen-result.json';evidence.unlink(missing_ok=True)
        with tempfile.TemporaryDirectory(dir=where,prefix='cfg-')as cfg:
            cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','150','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/continue-screen.lua'),'-cfg_directory',cfg]
            r=subprocess.run(cmd,cwd=where,capture_output=True,text=True,timeout=100,env=dict(os.environ,MSPAC_CONTINUE_ACTION='eyes-control'if args.control else'returning-eyes',MSPAC_CONTINUE_PLAYER=str(player),MSPAC_CONTINUE_LEVEL=str(level),MSPAC_CONTINUE_CREDITS='1',MSPAC_EYES_GHOST=str(ghost),MSPAC_EYES_POWER_POINTER=str(power_pointer)))
        (where/'mame.log').write_text(r.stdout+r.stderr)
        assert r.returncode==0 and evidence.exists(),r.stdout+r.stderr
        result=json.loads(evidence.read_text());eyes=result['eyes'];assert eyes, result
        if args.reproduce_only:
            assert not result['passed']and eyes['body_frames']>0 and eyes['same_slice_contact'],result
        else:
            assert result['passed'],result
            assert eyes['body_frames']==0 and eyes['same_slice_contact']and eyes['home_entry']and eyes['regenerated'],result
        return result
    with concurrent.futures.ThreadPoolExecutor(max_workers=3)as pool:results=list(pool.map(run,cases))
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
    project.write(out/f'returning-eyes-{tag}-report.json',dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),cases=results,changed_bytes=changed,limits='Seeded real continued-game placements, native pickups/contacts/score pauses/returns/regeneration, logical and hardware sprite checks. No complete interactive gameplay or physical timing/safety claim.'))
    print('PASS returning eyes:',tag,len(results),'cases;',sum(r['eyes']['return_samples']for r in results),'return frames;',sum(r['eyes']['hardware_samples']for r in results),'hardware samples; max active IRQ',max(r.get('max_eyes_irq_cycles',0)for r in results))
if __name__=='__main__':main()
