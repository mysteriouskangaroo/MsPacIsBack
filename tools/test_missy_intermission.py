"""Exact-package MAME checks for the second Act III becoming ACT 4 MISSY."""
from pathlib import Path
import argparse
import array
import hashlib
import json
import os
import subprocess
import project


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--installed',action='store_true')
    args=parser.parse_args()
    reports={}
    for tree in ('speedup-originals','mspac-is-back'):
        output=project.ROOT/'src'/tree/'build'
        v=json.loads((output/'verification.json').read_text())
        installed=args.installed and tree=='mspac-is-back'
        runtime_info=v['deployment'] if installed else v
        archive=Path(runtime_info['archive'])
        digest=hashlib.sha256(archive.read_bytes()).hexdigest()
        if v['status']!='passed' or digest!=v['archive_sha256'] or project.source_digest(project.ROOT/'src'/tree/'asm')!=v['source_sha256']:
            raise ValueError('Rebuild source/package before testing: '+tree)
        overrides=project.runtime_overrides(runtime_info)
        def check():
            assert hashlib.sha256(archive.read_bytes()).hexdigest()==digest
            for entry in overrides:
                assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest()==entry['sha256']
        check()
        runtime=output/('missy-installed' if installed else 'missy')
        runtime.mkdir(exist_ok=True)
        evidence=runtime/'missy-result.json';evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),
                 '-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','300',
                 '-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/missy-intermission.lua'),
                 '-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=90,
                           env=dict(os.environ,MSPAC_MISSY_VARIATION='1' if tree=='mspac-is-back' else '0'))
        (runtime/'mame.log').write_text(run.stdout+run.stderr)
        if run.returncode or not evidence.exists():
            raise ValueError('MAME intermission test failed: '+tree+' '+run.stdout[-2000:]+run.stderr[-2000:])
        check()
        reports[tree]={'archive':str(archive),'archive_sha256':digest,'source_sha256':v['source_sha256'],
                       'clone_overrides':overrides,'runtime':str(runtime),'result':json.loads(evidence.read_text())}
    before=reports['speedup-originals']['result'];after=reports['mspac-is-back']['result']
    assert len(before['scenes'])==len(after['scenes'])==5
    assert before['scenes']==after['scenes'], 'Intermission duration or return state changed'
    assert len(before['frames'])==len(after['frames'])
    checks=[]
    for a,b in zip(before['frames'],after['frames']):
        for key in ('case','elapsed','pointers','counters','sprites','poses','sound'):
            assert a[key]==b[key], f"Animation changed: case {a['case']} frame {a['elapsed']} {key}: {a[key]} -> {b[key]}"
        if a['case']!=4:
            for key in ('number','title','boy','boy_colors','bow','bow_color'):
                assert a[key]==b[key], f"Untargeted scene changed: {a['case']} {a['elapsed']} {key}"
        if a['case']==4 and a['elapsed']==40:
            assert b['number']==4 and b['title']==b'MISSY@@@@@'.hex(), b
        if a['case'] in (3,5) and a['elapsed']==40:
            assert b['number']==3 and b['title']==b'JUNIOR@@@@'.hex(), b
        if a['case']==4 and a['elapsed']==160:
            assert b['boy']=='1617' and b['boy_colors']=='1616' and b['bow']!=0x18, b
        if a['case']==4 and a['elapsed']==400:
            assert b['sprites'][16:18]=='0f' and b['bow']==0x18 and b['bow_color']==9, b
    assert before['outside_scene_writes']==after['outside_scene_writes']==0
    for handoff in after['handoffs']:
        assert handoff['flag']==0 and handoff['colors']=='1,3,5,7,9' and handoff['leaked_glyphs']==0, handoff
    assert len(after['handoffs'])==5
    for a,b in zip(before['samples'],after['samples']):
        assert a==b
        def read(tree):
            pixels=array.array('I')
            pixels.frombytes((Path(reports[tree]['runtime'])/(a['name']+'.rgb')).read_bytes())
            assert len(pixels)==a['width']*a['height']
            return pixels
        p,q=read('speedup-originals'),read('mspac-is-back')
        differences=0
        for raw_y in range(a['height']):
            x=a['height']-1-raw_y
            for y in range(32,256):
                idx=raw_y*a['width']+y
                if p[idx]==q[idx]:continue
                differences+=1
                allowed=(80<=x<160 and 104<=y<112) or (64<=x<72 and 112<=y<120) or (56<=x<64 and 200<=y<216) or (96<=x<104 and 200<=y<208)
                assert a['case']==4 and allowed, f"Unexpected raster change {a['name']} at {x},{y}"
        if a['case']==4 and a['elapsed']==400:
            def pixel(image,x,y):return image[(a['height']-1-x)*a['width']+y]
            for y in range(200,216):
                for x in range(56,64):
                    assert pixel(q,x,y)==pixel(p,158-x,y), 'Boy must mirror the original baby at x56..62, closer to his parents'
            expected_bow={(98,204),(100,204),(98,205),(99,205),(100,205),(98,206),(100,206)}
            for y in range(200,208):
                for x in range(96,104):
                    changed=pixel(p,x,y)!=pixel(q,x,y)
                    assert changed==((x,y) in expected_bow), 'Tiny bow pixel placement changed'
                    if changed:assert pixel(q,x,y)==0xff0000, 'Bow must use the original red palette color'
            assert differences==43, 'Only the 36-pixel boy and 7-pixel bow may differ at reveal'
        checks.append({**a,'changed_pixels':differences})
    output=project.ROOT/'src/mspac-is-back/build'
    report={'passed':True,'installed':args.installed,'scene_frames':len(after['frames']),'scenes':after['scenes'],
            'handoffs':after['handoffs'],'raster_checks':checks,'artifacts':reports,
            'limits':'Board/dots-seeded real intermissions, exact script/sprite/sound-command timing and sampled central raster; not audio playback or physical-board timing validation.'}
    (output/('missy-installed-report.json' if args.installed else 'missy-report.json')).write_text(json.dumps(report,indent=2)+'\n')
    print(f"PASS Missy: five intermissions, {len(after['frames'])} unchanged animation frames, {len(checks)} raster samples; only second Act III title/boy/bow differ; five clean handoffs")
    return 0


if __name__=='__main__':
    raise SystemExit(main())
