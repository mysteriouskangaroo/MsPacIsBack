"""One stage-bonus icon with later question marks, overall stage01-54 and native energizer HUD refresh."""
from pathlib import Path
import argparse,hashlib,json,subprocess
import project

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text())
    archive=Path((v['deployment']if args.installed else v)['archive'])
    assert v['packaged']and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
    runtime=out/('stage-hud-installed'if args.installed else'stage-hud');runtime.mkdir(exist_ok=True)
    target=runtime/'stage-hud-result.json';target.unlink(missing_ok=True)
    cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','600','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/stage-hud.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    result=subprocess.run(cmd,cwd=runtime,capture_output=True,text=True,timeout=180);(runtime/'mame.log').write_text(result.stdout+result.stderr)
    assert result.returncode==0,result.stdout+result.stderr
    r=json.loads(target.read_text());assert r['passed'],r
    assert r['cases']==1728 and r['energizer_refresh_cases']==108 and r['decoder_trap_reads']==0
    r.update(later_question_mark_cases=45*2*16,question_mark_energizer_refresh_cases=45*2,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),installed=args.installed,limits='Seeded native HUD/energizer calls; all54 stages, both players,16 live energizer masks and native queued refresh. Does not establish complete gameplay or physical timing.')
    (out/('stage-hud-installed-report.json'if args.installed else'stage-hud-report.json')).write_text(json.dumps(r,indent=2)+'\n')
    print('PASS stage HUD:1728 stage/player/live-mask cases;108 native energizer refreshes; exact labels/stage bonus/question marks/spacing; gameplay RAM and active fruit preserved; no decoder traps')
if __name__=='__main__':main()
