"""Exact-package fruit pickup boundaries, native tunnel movement and item protection."""
from pathlib import Path
import argparse,hashlib,json,os,subprocess,tempfile
import project
from test_ghost_collision import ghost_collision_changes
from stage_hud_test_support import stage_hud_offsets
from continue_test_support import continue_offsets
from freeplay_test_support import freeplay_offsets


def collision_changes(name):
    """Only existing collision instructions/overlay/constants and 6F checksums."""
    if name=='pacman.6f':return set(range(0x98e,0x9b0))|set(range(0x9cd,0x9d2))|{0xffe,0xfff}
    if name=='u5':return {project.bitswap(a-0x8000,(8,7,5,9,10,6,3,4,2,1,0))for a in range(0x80a8,0x80b0)}
    if name=='u6':
        marker=bytearray(4096)
        for a in (0x8820,0x8822,0x8828,0x882a):marker[a-0x8800]=255
        return {i for i,b in enumerate(project.encode_u6(marker))if b}
    return set()


def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');p.add_argument('--reproduce-only',action='store_true');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';baseline=out/'fruit-collision-baseline'
    v=json.loads(((baseline if args.reproduce_only else out)/'verification.json').read_text())
    info=v['deployment']if args.installed and not args.reproduce_only else v
    archive=baseline/'merged-roms/mspacman.7z'if args.reproduce_only else Path(info['archive'])
    def verify():
        assert v['status']=='passed'and v['packaged']
        assert project.source_digest(baseline/'asm'if args.reproduce_only else project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for e in project.runtime_overrides(info):
            path=archive.parent/'mspacmnf'/Path(e['path']).name if args.reproduce_only else Path(e['path'])
            assert hashlib.sha256(path.read_bytes()).hexdigest()==e['sha256']
    verify();changed={}
    if not args.reproduce_only:
        # Keep the original bug predecessor for reproduction; compare later HUD
        # changes with the complete validated source-built pre-HUD package.
        audit_baseline=out/'stage-hud-baseline'if json.loads((project.ROOT/'src/mspac-is-back/asm/manifest.json').read_text()).get('stage_hud')else baseline
        for name,_,size in project.CHIPS:
            old=(audit_baseline/'chips'/name).read_bytes();new=(out/'chips'/name).read_bytes()
            differences={i for i,(a,b)in enumerate(zip(old,new))if a!=b}
            allowed=collision_changes(name)|ghost_collision_changes(name)|stage_hud_offsets(name)|continue_offsets(name)|freeplay_offsets(name)
            assert len(old)==len(new)==size and differences<=allowed,(name,sorted(differences-allowed))
            changed[name]=len(differences)
        for name,_ in project.ASSETS:
            a=(audit_baseline/'assets'/name).read_bytes();b=(out/'assets'/name).read_bytes()
            assert len(a)==len(b)and all(x==y or(name=='5e'and i//16 in(0x2b,0x2c,0xac,0xad))for i,(x,y)in enumerate(zip(a,b))),name
    where=out/('fruit-collision-reproduction'if args.reproduce_only else'fruit-collision-installed'if args.installed else'fruit-collision')
    where.mkdir(exist_ok=True);(where/'fruit-collision-result.json').unlink(missing_ok=True)
    cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','10000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/fruit-collision.lua'),'-cfg_directory','cfg','-nvram_directory','nvram']
    with tempfile.TemporaryDirectory(prefix='inputs-',dir=where)as settings:
        cmd[cmd.index('-cfg_directory')+1]=settings
        r=subprocess.run(cmd,cwd=where,env=dict(os.environ,MSPAC_COLLISION_OLD='1'if args.reproduce_only else'0'),capture_output=True,text=True,timeout=120)
    (where/'mame.log').write_text(r.stdout+r.stderr);assert r.returncode==0,r.stdout+r.stderr
    result=json.loads((where/'fruit-collision-result.json').read_text())
    assert result['passed']and result['cases']==7272 and result['decoder_trap_reads']==0,result
    assert result['edge_pickups']==0 if args.reproduce_only else result['edge_pickups']>0
    verify();result.update(source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),changed_bytes=changed,additional_rom_bytes=0,additional_ram_bytes=0,limits='Seeded coordinates/state and test-only RAM CALL stub; actual native player movement, pickup, award queue, timers and dot/energizer code. Real IRQ lifecycles/sound checked separately; not exhaustive gameplay or physical hardware validation.')
    project.write(out/('fruit-collision-reproduction-report.json'if args.reproduce_only else'fruit-collision-installed-report.json'if args.installed else'fruit-collision-report.json'),result)
    print('PASS fruit collision:',result['cases'],'cases;',result['edge_pickups'],'tunnel pickups;',result['protected_items'],'protected tunnel item cases; max CALL',result['max_call_cycles'],'T-states; chip capacities unchanged')


if __name__=='__main__':main()
