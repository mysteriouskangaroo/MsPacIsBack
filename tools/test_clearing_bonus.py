"""Exact-package clearing-bonus checks. All CPU code comes from assembly."""
from pathlib import Path
import argparse,hashlib,json,os,subprocess,tempfile
import project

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
        for x in overrides:assert hashlib.sha256(Path(x['path']).read_bytes()).hexdigest()==x['sha256']
    verify();results={}
    import generate_hybrid_mazes as graphics
    pixels=json.loads((project.ROOT/'src/mspac-is-back/asm/graphics/clearing-bonus.json').read_text())
    emitted=(out/'assets/5e').read_bytes()
    for glyph,rows in zip(pixels['glyphs'],pixels['pixels']):
        expected=tuple(tuple(3 if value=='#' else 0 for value in row)for row in rows)
        assert graphics.wall_pixels(emitted[glyph*16:(glyph+1)*16])==expected,'Wrong compact text pixels/color pen'
    for script in ('clearing-bonus','clearing-bonus-gameplay'):
        where=out/('clearing-bonus-installed' if args.installed else 'clearing-bonus')/script
        where.mkdir(parents=True,exist_ok=True)
        evidence=where/(script+'-result.json');evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','3000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests'/(script+'.lua')),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        with tempfile.TemporaryDirectory(prefix='inputs-',dir=where) as settings:
            command[command.index('-cfg_directory')+1]=str(Path(settings)/'cfg')
            run=subprocess.run(command,cwd=where,env=dict(os.environ,MSPAC_PROJECT_ROOT=str(project.ROOT)),capture_output=True,text=True,timeout=240)
        (where/'mame.log').write_text(run.stdout+run.stderr)
        assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
        result=json.loads(evidence.read_text());assert result['passed'],result
        results[script]=result;verify()
        print('PASS',script,':',result.get('cases'), 'cases',flush=True)
    project.write(out/('clearing-bonus-installed-report.json' if args.installed else 'clearing-bonus-report.json'),dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),clone_overrides=overrides,installed=args.installed,results=results,limits='Seeded routine and real main-loop scenarios in MAME. No ROM patches. Sound-command/register evidence, not listening or physical board timing validation.'))

if __name__=='__main__':main()
