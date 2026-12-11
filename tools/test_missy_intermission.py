"""Exact-package MAME checks for Act IV MISSY and Act V SURPRISE."""
from pathlib import Path
import argparse
import array
import hashlib
import json
import os
import subprocess
from collections import Counter
import project


def check_music(before,after):
    checks=[]
    for scene in range(1,6):
        for voice in (1,2):
            old=[n for n in before['notes'] if n['case']==scene and n['voice']==voice]
            new=[n for n in after['notes'] if n['case']==scene and n['voice']==voice]
            assert len(old)==len(new)>0, ('Missing music notes',scene,voice,len(old),len(new))
            scale=2 if scene==2 else 1
            for a,b in zip(old,new):
                for key in ('note','pointer','wave','octave','volume','kind','frequency'):
                    assert a[key]==b[key], ('Music content/pitch changed',scene,voice,key,a,b)
                assert a['duration']==scale*b['duration'], ('Wrong music tempo',a,b)
                assert a['frame']-old[0]['frame']==scale*(b['frame']-new[0]['frame']), ('Music onset timing changed',a,b)
            if scene==2:
                end_before=[n for n in before['ends'] if n['case']==scene and n['voice']==voice]
                end_after=[n for n in after['ends'] if n['case']==scene and n['voice']==voice]
                assert len(end_before)==len(end_after)==1, ('Music did not finish exactly once',scene,voice)
                assert end_before[0]['frame']-old[0]['frame']==1280
                assert end_after[0]['frame']-new[0]['frame']==640
            checks.append(dict(case=scene,voice=voice,notes=len(new),tempo_scale=scale))
    return checks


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
        if v['status']!='passed' or digest!=project.archive_sha256(v,archive) or project.source_digest(project.ROOT/'src'/tree/'asm')!=v['source_sha256']:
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
        command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),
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
                       'clone_overrides':overrides,'runtime':str(runtime),'result':json.loads(evidence.read_text()),
                       'music':json.loads((runtime/'music-result.json').read_text())}
    before=reports['speedup-originals']['result'];after=reports['mspac-is-back']['result']
    def decoded_u7(tree):
        chips={name:bytes(size) for name,_,size in project.CHIPS}
        chips['u7']=(project.ROOT/'src'/tree/'build/chips/u7').read_bytes()
        return project.decode(chips)[1][0x3000:0x4000]
    native=decoded_u7('speedup-originals');modified=decoded_u7('mspac-is-back')
    expected=bytearray(native)
    for start,end in ((0xbdc,0xc35),(0xc60,0xcd6)):
        assert all(0x20<=n<0xf0 for n in native[start:end])
        expected[start:end]=bytes(n-0x20 for n in native[start:end])
    # Existing title-screen changes are checked independently by their own test.
    for address in (*range(0x7ff,0x814),0x7fd,0xd4d):expected[address]=modified[address]
    assert native[0xe88:0xe8a]==bytes.fromhex('c93e')
    assert modified[0xe88:0xe8a]==bytes.fromhex('7104')
    expected[0xe88:0xe8a]=bytes.fromhex('7104')
    assert native[0x70b:0x70d]==bytes.fromhex('953d')
    assert modified[0x70b:0x70d]==bytes.fromhex('30b6')
    expected[0x70b:0x70d]=bytes.fromhex('30b6')
    for lo,hi in ((0x3b08,0x3b2a),(0x3ce0,0x3d00),(0x3e86,0x3e88),(0x3818,0x390a)):
        expected[lo-0x3000:hi-0x3000]=modified[lo-0x3000:hi-0x3000] # U7 view starts at3000.
    assert modified==expected, 'U7 changed outside reviewed music/title/attract allocations'
    music_checks=check_music(reports['speedup-originals']['music'],reports['mspac-is-back']['music'])
    assert len(before['scenes'])==len(after['scenes'])==5
    for a,b in zip(before['scenes'],after['scenes']):
        expected=dict(a)
        if a["case"] in (4,5):expected["board"]+=1
        if a['case']==2:
            assert a['duration']==1275
            expected['duration']=637
        assert b==expected, ('Unexpected intermission duration or return state',a,b)
    assert before['chase_finishes']==after['chase_finishes']==1, 'End timer must be scheduled exactly once'
    assert [t['state'] for t in before['chase_ticks']]==[t['state'] for t in after['chase_ticks']], 'Chase skipped or changed native interpreter ticks'
    assert len(after['chase_ticks'])>=1275
    tick_counts=Counter(t['frame'] for t in after['chase_ticks'])
    assert max(tick_counts.values())==2 and all(n in (1,2) for n in tick_counts.values())
    reference_frames={(f['case'],f['elapsed']):f for f in before['frames']}
    checks=[]
    for b in after['frames']:
        elapsed=2*b['elapsed']+1 if b['case']==2 else b['elapsed']
        a=reference_frames[b['case'],elapsed]
        for key in ('case','pointers','counters','sprites','poses','sound'):
            assert a[key]==b[key], f"Animation changed: case {a['case']} frame {a['elapsed']} {key}: {a[key]} -> {b[key]}"
        if a['case'] not in (4,5):
            for key in ('number','title','boy','boy_colors','bow','bow_color'):
                assert a[key]==b[key], f"Untargeted scene changed: {a['case']} {a['elapsed']} {key}"
        if a['case']==4 and a['elapsed']==40:
            assert b['number']==4 and b['title']==b'MISSY@@@@@'.hex(), b
        if a['case']==3 and a['elapsed']==40:
            assert b['number']==3 and b['title']==b'JUNIOR@@@@'.hex(), b
        published=bytearray.fromhex(a['published'])
        if a['case']==5 and published[8]&0x3f==0x0f and int.from_bytes(bytes.fromhex(a['pointers'])[8:10],'little')>=0x84c5:
            published[9]=0 # The original baby is hidden only in the renderer copy.
        assert b['published']==published.hex(), f"Unexpected published sprite change {a['case']} {a['elapsed']}"
        if a['case']==5 and a['elapsed']==40:
            assert b['number']==5 and b['title']==b'SURPRISE@@'.hex(), b
        if a['case']==5 and a['elapsed'] in (160,400):
            assert b['boy']=='1b1c' and b['boy_colors']=='1616' and b['girl']=='1d1e' and b['girl_colors']=='0909', b
        if a['case']==5 and a['elapsed']==160:
            assert b['alien'][:4]!='191a', b
        if a['case']==5 and a['elapsed']==400:
            assert b['alien'][:4]=='191a' and b['alien_colors'][:4]=='1818', b
        if a['case']==4 and a['elapsed']==160:
            assert b['boy']=='1617' and b['boy_colors']=='1616' and b['bow']!=0x18, b
        if a['case']==4 and a['elapsed']==400:
            assert b['sprites'][16:18]=='0f' and b['bow']==0x18 and b['bow_color']==9, b
    assert before['outside_scene_writes']==after['outside_scene_writes']==0
    assert not after['hud_failures'] and after['hud_hidden_frames']>=len(after['frames']) and after['hud_restored']==5, after['hud_failures']
    for handoff in after['handoffs']:
        assert handoff['flag']==0 and handoff['colors']=='1,3,5,7,9' and handoff['leaked_glyphs']==0, handoff
    assert len(after['handoffs'])==5
    # The ordinary timer runs on wall-clock vblanks, so accelerated completion
    # may enter it in a different phase. Compare non-Chase closing pauses exactly.
    before_tails=[t for t in before['tails'] if t['case']!=2]
    after_tails=[t for t in after['tails'] if t['case']!=2]
    assert len(before_tails)==len(after_tails)
    chase_tail=[t for t in after['tails'] if t['case']==2]
    assert chase_tail[0]['state']==0x21 and chase_tail[-1]['state']==3
    assert {t['state'] for t in chase_tail}<={0x21,0x22,0x23,0x24,3}
    assert abs(len(chase_tail)-sum(t['case']==2 for t in before['tails']))<=3
    closing=0
    for a,b in zip(before_tails,after_tails):
        for key in ('case','elapsed','state','level'):
            expected=a[key]+(1 if key=='level' and a['case']in(4,5)else 0)
            assert expected==b[key], ('Closing timing changed',a,b)
        if b['case']==5 and b['alien']==0x19:
            closing+=1
            assert b['published']=='0f00' and b['buffer']=='3c00' and b['hardware']=='3c00', ('Original baby reappeared during closing pause',b)
    assert closing>=30, 'Must cover the closing pause and board increment before scene clear'
    baby_rows=['.YYYY...','YYYYYY..','.YYYYYY.','...YYYY.','.YYYYYY.','YYYYYY..','.YYYY...']
    baby_rows=[row[:7][::-1]+row[7:] for row in baby_rows] # Face away from parents, toward delivery.
    assert len(before['samples'])==len(after['samples'])==29
    for a,b in zip(before['samples'],after['samples']):
        expected=dict(b)
        if a['case']==2:expected['elapsed']=2*b['elapsed']-1
        assert a==expected
        def read(tree):
            pixels=array.array('I')
            pixels.frombytes((Path(reports[tree]['runtime'])/(a['name']+'.rgb')).read_bytes())
            assert len(pixels)==a['width']*a['height']
            return pixels
        p,q=read('speedup-originals'),read('mspac-is-back')
        assert all(q[(a['height']-1-x)*a['width']+y]==0 for x in range(80,224) for y in range(272,288)), 'Fruit/meters visible in cutscene raster '+a['name']
        differences=0
        for raw_y in range(a['height']):
            x=a['height']-1-raw_y
            for y in range(32,256):
                idx=raw_y*a['width']+y
                if p[idx]==q[idx]:continue
                differences+=1
                allowed=(80<=x<160 and 104<=y<112) or (64<=x<72 and 112<=y<120) or (56<=x<64 and 200<=y<216) or (96<=x<104 and 200<=y<208)
                assert (a['case']==4 and allowed) or (a['case']==5 and ((80<=x<160 and 104<=y<112) or (64<=x<72 and 112<=y<120) or (96<=x<112 and 200<=y<216) or (56<=x<72 and 200<=y<216))), f"Unexpected raster change {a['name']} at {x},{y}"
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
        if a['case']==5 and (a['elapsed']==400 or '-tail-' in a['name']):
            def pixel(image,x,y):return image[(a['height']-1-x)*a['width']+y]
            reference=json.loads((project.ROOT/'src/mspac-is-back/asm/graphics/surprise-pixels.json').read_text())
            colors={'.':0,'C':0x00ffff,'P':0xffb8ff,'Y':0xffff00}
            expected={(reference['origin'][0]+dx,reference['origin'][1]+dy):colors[symbol] for dy,row in enumerate(reference['rows']) for dx,symbol in enumerate(row)}
            assert len(reference['rows'])==8 and sum(any(c!='.' for c in row) for row in reference['rows'])==8
            for y in range(200,216):
                for x in range(96,112):
                    assert pixel(q,x,y)==expected.get((x,y),0), f'Galaga or native-baby overlap at {x},{y} during {a["name"]}'
            for origin in (56,64):
                for y in range(200,216):
                    for dx in range(8):
                        target=0xffff00 if 207<=y<214 and baby_rows[y-207][dx]=='Y' else 0
                        if origin==64 and (origin+dx,y) in {(66,204),(68,204),(66,205),(67,205),(68,205),(66,206),(68,206)}:target=0xff0000
                        assert pixel(q,origin+dx,y)==target, f'Child must face outward beside Ms Pac-Man at {origin+dx},{y}'
        checks.append({**a,'changed_pixels':differences})
    output=project.ROOT/'src/mspac-is-back/build'
    report={'passed':True,'installed':args.installed,'scene_frames':len(after['frames']),'scenes':after['scenes'],
            'music_checks':music_checks,'chase_music_ticks_per_voice':640,
            'chase_native_ticks_verified':len(after['chase_ticks']),'chase_max_ticks_per_frame':max(tick_counts.values()),'chase_finish_calls':after['chase_finishes'],
            'handoffs':after['handoffs'],'hud_hidden_frames':after['hud_hidden_frames'],'hud_restored':after['hud_restored'],'closing_pause_frames_verified':closing,'raster_checks':checks,'artifacts':reports,
            'limits':'Board/dots-seeded real intermissions; complete native Act II animation at 2x and both music voices at 2x tempo with identical notes/computed pitch. Other scenes retain native timing. Sampled central raster and clean handoffs; audio disabled, not listening or physical-board timing validation.'}
    (output/('missy-installed-report.json' if args.installed else 'missy-report.json')).write_text(json.dumps(report,indent=2)+'\n')
    print(f"PASS intermissions: Chase 1275 -> 637 frames, {len(after['chase_ticks'])} identical native ticks at 2x; both music voices 1280 -> 640 ticks with identical melody/pitch; other scenes unchanged; {len(checks)} raster samples, five clean handoffs/HUD restores")
    return 0


if __name__=='__main__':
    raise SystemExit(main())
