"""Exact-package centered 54-stage challenge: timing, pixels, cleanup and inputs."""
from pathlib import Path
import argparse,hashlib,json,os,subprocess,tempfile,zipfile
import project
from test_hud_border import png
import generate_hybrid_mazes as graphics

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text());info=v['deployment']if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    def check():
        assert v['status']=='passed'and v['packaged']and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
    check();base=out/'attract-challenge-baseline';runtime=out/('attract-challenge-installed'if args.installed else'attract-challenge');runtime.mkdir(exist_ok=True)
    specification=json.loads((project.ROOT/'src/mspac-is-back/asm/manifest.json').read_text())['attract_challenge']
    before=(base/'assets/5e').read_bytes();after=(out/'assets/5e').read_bytes()
    allowed_glyphs={0x26,*[e['glyph']for e in json.loads((project.ROOT/'src/mspac-is-back/asm/manifest.json').read_text())['act6_graphics']['glyphs']]}
    assert all(a==b or i//16 in allowed_glyphs for i,(a,b)in enumerate(zip(before,after)))
    assert graphics.wall_pixels(after[0x260:0x270])==tuple(tuple(3 if c=='#'else 0 for c in row)for row in specification['question_pixels'])
    for name,_,_ in project.CHIPS:
        old=(base/'chips'/name).read_bytes();new=(out/'chips'/name).read_bytes()
        if name=='u7':
            # Act6's separately assembled/guarded overlay includes its game-over wrapper.
            allowed={project.bitswap(a-0x3000,(11,3,7,9,10,8,6,5,4,2,1,0))for a in (*range(0x3b08,0x3b2a),*range(0x3ce0,0x3d00),*range(0x3818,0x38dc),0x3e86,0x3e87)}
            assert all(a==b or i in allowed for i,(a,b)in enumerate(zip(old,new)))
    rompath=runtime/'baseline-roms';rompath.mkdir(exist_ok=True)
    with zipfile.ZipFile(rompath/'mspacmnf.zip','w',zipfile.ZIP_DEFLATED)as z:
        # Preserve other workspace rule edits: isolate this feature by replacing
        # only its U7 program and 5E glyph with the source-built pre-change pair.
        for name,_,_ in project.CHIPS:z.writestr('pacfast.6f'if name=='pacman.6f'else name,((base if name=='u7'else out)/'chips'/name).read_bytes())
        for name,_ in project.ASSETS:z.writestr(name,((base if name=='5e'else out)/'assets'/name).read_bytes())
    def run(name,path,scenario='attract',baseline=False):
        where=runtime/name;where.mkdir(exist_ok=True);evidence=where/'attract-challenge-result.json';evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(path),'-noreadconfig','-rompath',str(path),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','180','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/attract-challenge.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        with tempfile.TemporaryDirectory(prefix='inputs-',dir=where)as settings:
            command[command.index('-cfg_directory')+1]=str(Path(settings)/'cfg')
            r=subprocess.run(command,cwd=where,env=dict(os.environ,MSPAC_CHALLENGE_BASELINE='1'if baseline else'0',MSPAC_CHALLENGE_SCENARIO=scenario),capture_output=True,text=True,timeout=90)
        (where/'mame.log').write_text(r.stdout+r.stderr);assert r.returncode==0 and evidence.exists(),r.stdout+r.stderr
        result=json.loads(evidence.read_text());assert result['passed'],result['failures'];return result
    baseline=run('baseline',rompath,baseline=True);modified=run('modified',archive.parent)
    assert modified['timeline']==baseline['timeline'],'Native first Ms.Pac-Man script timing/state changed'
    pixel_checks=0
    for frame in (1400,1480,1520,1650,2000):
        old=png(runtime/f'baseline/snap/frame-{frame}.png');new=png(runtime/f'modified/snap/frame-{frame}.png')
        assert old[:2]==new[:2]==(224,288)
        for y in range(288):
            for x in range(224):
                permitted=(80<=x<176 and 184<=y<192)or(72<=x<184 and 200<=y<208)
                if not permitted:assert old[2][y][x]==new[2][y][x],('Pixel outside prompt',frame,x,y)
        pixel_checks+=1
    visible=png(runtime/'modified/snap/challenge-visible.png')[2]
    for line in specification['lines']:
        assert line['x']+4*len(line['text'])==128
        for i,c in enumerate(line['text']):
            glyph=0x40 if c==' 'else 0x26 if c=='?'else ord(c)
            pixels=graphics.wall_pixels(after[glyph*16:(glyph+1)*16])
            for y in range(8):
                for x in range(8):
                    expected=(222,222,255)if pixels[y][x]else(0,0,0)
                    assert visible[line['y']+y][line['x']+8*i+x]==expected,('Prompt glyph',c,x,y)
    inputs={scenario:run(scenario,archive.parent,scenario)for scenario in('start','service')}
    check();report=dict(passed=True,installed=args.installed,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),clone_overrides=overrides,text=specification['text'],center_x=128,lines=specification['lines'],natural_attract=modified,input_checks=inputs,exact_raster_samples=pixel_checks,changed_chips=['u7','5e'],limits='Natural attract/coin/start/service flow, exact text pixels and first-animation comparison; no RAM seeds. Not audio playback, full gameplay or physical-board timing validation.')
    project.write(out/('attract-challenge-installed-report.json'if args.installed else'attract-challenge-report.json'),report)
    print('PASS attract challenge: centered exact native-font pixels; once per intro after Ms.Pac-Man centers; repeated cycles/cleanup; unchanged animation and surrounding pixels; coin/start/service; only U7 and5E change')
if __name__=='__main__':main()
