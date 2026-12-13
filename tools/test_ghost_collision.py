"""Source-built exact-package tile-swap reproduction and post-player contact checks."""
from pathlib import Path
import argparse,hashlib,json,os,subprocess,tempfile
import project
from continue_test_support import continue_offsets
from freeplay_test_support import freeplay_offsets


def ghost_collision_changes(name):
    return set(range(0x47,0x53))|{0xffe,0xfff}if name=='pacman.6f'else set()


def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');p.add_argument('--reproduce-only',action='store_true');p.add_argument('--small',action='store_true');p.add_argument('--gameplay',action='store_true');p.add_argument('--lifecycle-control',action='store_true');args=p.parse_args()
    assert not args.lifecycle_control or args.gameplay
    out=project.ROOT/'src/mspac-is-back/build';baseline=out/'ghost-collision-baseline'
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
        # The retained continue predecessor already contains the independently
        # source-guarded ghost checkpoint. Prove this feature changes no ghost
        # movement/contact code rather than allow unrelated historical edits.
        comparison=out/'continue-baseline'if(out/'continue-baseline').exists()else baseline
        for name,_,size in project.CHIPS:
            old=(comparison/'chips'/name).read_bytes();new=(out/'chips'/name).read_bytes();differences={i for i,(a,b)in enumerate(zip(old,new))if a!=b}
            assert len(old)==len(new)==size and differences<=((continue_offsets(name)if comparison!=baseline else ghost_collision_changes(name))|freeplay_offsets(name)),(name,sorted(differences))
            changed[name]=len(differences)
        for name,_ in project.ASSETS:assert(comparison/'assets'/name).read_bytes()==(out/'assets'/name).read_bytes(),name
    suffix='reproduction'if args.reproduce_only else'installed'if args.installed else'built'
    tag=('-gameplay'if args.gameplay else'')+('-control'if args.lifecycle_control else'')+('-small'if args.small else'')
    script='ghost-collision-gameplay'if args.gameplay else'ghost-collision'
    where=out/('ghost-collision-'+suffix+tag);where.mkdir(exist_ok=True)
    (where/(script+'-result.json')).unlink(missing_ok=True)
    cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','20000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests'/(script+'.lua')),'-cfg_directory','cfg','-nvram_directory','nvram']
    with tempfile.TemporaryDirectory(prefix='inputs-',dir=where)as settings:
        cmd[cmd.index('-cfg_directory')+1]=settings
        r=subprocess.run(cmd,cwd=where,env=dict(os.environ,MSPAC_GHOST_COLLISION_OLD='1'if args.reproduce_only else'0',MSPAC_GHOST_COLLISION_SMALL='1'if args.small else'0',MSPAC_GHOST_COLLISION_LIFECYCLE_CONTROL='1'if args.lifecycle_control else'0'),capture_output=True,text=True,timeout=180)
    (where/'mame.log').write_text(r.stdout+r.stderr);assert r.returncode==0,r.stdout+r.stderr
    result=json.loads((where/(script+'-result.json')).read_text());assert result['passed'],result['failures']
    assert result['cases']==(64 if args.gameplay else 448 if args.small else 11648),result['cases']
    if args.gameplay:
        assert result['max_active_irq_cycles']<50688 and result['checkpoint_iff1_nonzero']==0
        assert len(result['records'])==64
        for case in result['records']:
            if case['stress']:assert case['score']==0 and case['lives']==3
            elif case['mode']=='normal':assert case['score']==0 and case['lives']==2 and case['frames']>100
            else:assert case['score']==200 and case['lives']==3 and case['frames']>=20
    else:assert result['missed_swaps']>0 if args.reproduce_only else result['missed_swaps']==0
    limits='RAM-seeded real IRQ/main-loop deaths, respawns, edible pauses/eyes and active-play timing stress after coin/start; all-state redraw timing retained separately. Not physical hardware, exhaustive timing or human gameplay validation.'if args.gameplay else'RAM-seeded calls to actual1017 and native player/ghost movement, contact/score/pause handlers. No ROM patches. Separate real-IRQ scenarios required for frame timing and gameplay handoffs; not physical hardware or human gameplay validation.'
    verify();result.update(source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),changed_bytes=changed,additional_ram_bytes=0,additional_chip_capacity_bytes=0,padding_bytes_used=0 if args.reproduce_only else 8,padding_bytes_remaining=9 if args.reproduce_only else 1,limits=limits)
    project.write(out/('ghost-collision-'+suffix+tag+'-report.json'),result)
    if args.gameplay:print('PASS real-IRQ ghost gameplay:',result['cases'],'cases; max active IRQ',result['max_active_irq_cycles'],'/50688 T-states; max all-state interval',result['max_irq_cycles'],'T-states; native deaths/respawns/eaten pauses; zero traps')
    else:print('PASS ghost collision:',result['cases'],'cases;',result['missed_swaps'],'missed swaps;',result['blue_awards'],'single blue awards; max CALL',result['max_call_cycles'],'T-states')


if __name__=='__main__':main()
