"""Verify stock color PROMs, exact physical change scope and nine-chip outputs."""
from pathlib import Path
import hashlib,json,shutil,subprocess,tempfile
import project
from stock_prom_test_support import stock_cpu_offsets,stock_asset_offsets
from freeplay_test_support import freeplay_offsets

def main():
    out=project.ROOT/'src/mspac-is-back/build';base=out/'stock-prom-baseline'
    v=json.loads((out/'verification.json').read_text())
    assert v['status']=='passed'and v['packaged']and v['stock_color_proms_preserved']
    assert v['source_sha256']==project.source_digest(project.ROOT/'src/mspac-is-back/asm')
    for archive in (v['archive'],v['deployment']['archive']):
        assert hashlib.sha256(Path(archive).read_bytes()).hexdigest()==project.archive_sha256(v,archive)
    changes={}
    for name,_,size in project.CHIPS:
        a=(base/'chips'/name).read_bytes();b=(out/'chips'/name).read_bytes()
        differences={i for i,(x,y)in enumerate(zip(a,b))if x!=y}
        # Preserve the exact conversion audit against its source-built pre-freeplay
        # image; the new gate has its own narrow byte-scope and gameplay tests.
        before_freeplay=(out/'freeplay-baseline/chips'/name).read_bytes()
        conversion={i for i,(x,y)in enumerate(zip(a,before_freeplay))if x!=y}
        later={i for i,(x,y)in enumerate(zip(before_freeplay,b))if x!=y}
        assert len(a)==len(before_freeplay)==len(b)==size and conversion==stock_cpu_offsets(name),(name,conversion)
        assert later<=freeplay_offsets(name),(name,later)
        if differences:changes[name]=sorted(differences)
    for name,_ in project.ASSETS:
        a=(base/'assets'/name).read_bytes();b=(out/'assets'/name).read_bytes()
        differences={i for i,(x,y)in enumerate(zip(a,b))if x!=y}
        assert differences<=stock_asset_offsets(name),(name,differences)
        if name in ('82s126.4a','82s123.7f'):
            assert b==(project.resolve(project.config()['rom_inputs'])/name).read_bytes()
        elif differences:changes[name]=sorted(differences)
    assert set(changes)=={'pacman.6e','pacman.6h','pacman.6j','u5','5e'},changes
    prom_audit={}
    for name,socket,size in (('82s126.4a','4a',256),('82s123.7f','7f',32)):
        original=project.resolve(project.config()['rom_inputs'])/name
        native=original.read_bytes();assert len(native)==size
        packaged=subprocess.run([str(project.resolve(project.config()['seven_zip'])),'x','-so',v['archive'],name],capture_output=True,check=True).stdout
        assert packaged==native==(out/'assets'/name).read_bytes(),name
        prom_audit[socket]=dict(original=str(original),size=size,original_sha256=hashlib.sha256(native).hexdigest(),output_equal=True,packaged_equal=True,loaded_equal={})
    for label,archive in (('built',v['archive']),('installed',v['deployment']['archive'])):
        where=out/'stock-prom-loaded-audit'/label;where.mkdir(parents=True,exist_ok=True)
        for socket in ('4a','7f'):(where/f'loaded-{socket}.bin').unlink(missing_ok=True)
        with tempfile.TemporaryDirectory(prefix='cfg-',dir=where)as cfg:
            run=subprocess.run([str(project.resolve(project.config()['mame'])),project.driver_for_archive(archive),'-noreadconfig','-rompath',str(Path(archive).parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','30','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/stock-color-proms.lua'),'-cfg_directory',cfg],cwd=where,capture_output=True,text=True,timeout=60)
        (where/'mame.log').write_text(run.stdout+run.stderr)
        assert run.returncode==0,run.stdout+run.stderr
        for name,socket in (('82s126.4a','4a'),('82s123.7f','7f')):
            assert (where/f'loaded-{socket}.bin').read_bytes()==Path(prom_audit[socket]['original']).read_bytes(),(label,name)
            prom_audit[socket]['loaded_equal'][label]=True
    target=project.ROOT/'build/stock-prom-chips';target.mkdir(exist_ok=True)
    images={}
    for name,source,socket in [(n,out/'chips'/n,n.removeprefix('pacman.'))for n,_,_ in project.CHIPS]+[(n,out/'assets'/n,n)for n in ('5e','5f')]:
        destination=target/f'mspac-is-back-{socket}-stock-prom.bin'
        shutil.copyfile(source,destination);assert destination.read_bytes()==source.read_bytes()
        images[destination.name]=dict(size=source.stat().st_size,sha256=hashlib.sha256(source.read_bytes()).hexdigest())
    assert len(list(target.iterdir()))==9
    project.write(out/'stock-color-proms-report.json',dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],changed_images=changes,stock_color_proms_preserved=['82s126.4a','82s123.7f'],prom_audit=prom_audit,replacement_images=images,output_directory=str(target),limits='Source-built physical images; exact byte-for-byte original/output/package/actual MAME-loaded PROM comparisons, built and installed. Full gameplay and real-board timing are established only to the extent of separate test reports.'))
    print('PASS stock4A/7F exact; conversion plus separately audited free-play6E/6J; nine verified images in build/stock-prom-chips')

if __name__=='__main__':main()
