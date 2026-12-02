"""Read-only pre-change evidence for Act6 U7/text and six glyph allocations."""
from pathlib import Path
import argparse,concurrent.futures,hashlib,json,os,subprocess,tempfile
import project

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--gameover',action='store_true');args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';base=out/('act6-gameover-baseline'if args.gameover else'act6-celebration-baseline')
    v=json.loads((base/'verification.json').read_text());archive=base/'merged-roms/mspacman.7z'
    assert v['status']=='passed'and v['packaged']
    assert project.source_digest(base/'asm')==v['source_sha256']
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
    for entry in project.runtime_overrides(v):
        path=archive.parent/'mspacmnf'/Path(entry['path']).name
        assert hashlib.sha256(path.read_bytes()).hexdigest()==entry['sha256']
    def run(scenario):
        where=out/('act6-gameover-allocation'if args.gameover else'act6-allocation')/scenario;where.mkdir(parents=True,exist_ok=True)
        evidence=where/'celebration-allocation.json';evidence.unlink(missing_ok=True)
        command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','3000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/act6-allocation.lua'),'-cfg_directory','cfg','-nvram_directory','nvram']
        with tempfile.TemporaryDirectory(prefix='inputs-',dir=where)as cfg:
            command[command.index('-cfg_directory')+1]=cfg
            r=subprocess.run(command,cwd=where,capture_output=True,text=True,timeout=180,env=dict(os.environ,MSPAC_PROJECT_ROOT=str(project.ROOT),MSPAC_GAMEOVER_AUDIT='1'if args.gameover else'0',MSPAC_CELEBRATION_AUDIT=scenario,MSPAC_HELP_ACTION='service-hold',MSPAC_FRUIT_CANONICAL='0',MSPAC_RACK_SKIP='0'))
        (where/'mame.log').write_text(r.stdout+r.stderr)
        assert r.returncode==0 and evidence.exists(),r.stdout+r.stderr
        result=json.loads(evidence.read_text());assert result['reads']=={}and result['glyph_writes']=={}and result['grid_controls']>0,result
        name={'boards':'board-start-colors','fruit':'fruit-popup','service':'attract-instructions'}[scenario]
        flow=json.loads((where/(name+'-result.json')).read_text())
        assert flow.get('passed',not flow.get('failures')),flow
        if scenario=='boards':assert flow['boards']==54 and flow['cutscene_boards']==[2,5,9,14,18,54]and result['controls']>0
        if scenario=='service':assert flow['service_seen']and flow['intro_exit']>0
        print('PASS Act6 allocation:',scenario,result['frames'],'frames; zero candidate reads/glyph writes',flush=True)
        return scenario,dict(allocation=result,flow=flow)
    with concurrent.futures.ThreadPoolExecutor(max_workers=3)as pool:results=dict(pool.map(run,('boards','fruit','service')))
    project.write(out/('act6-gameover-allocation-report.json'if args.gameover else'act6-allocation-report.json'),dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],archive=str(archive),glyphs=[]if args.gameover else[0x27,0x11,0x1f,0x2f,0x77,0x8f],decoded_u7=[0x38bc,0x38db]if args.gameover else[0x3818,0x38bb],results=results,limits='Read-only taps on retained source-built pre-change complete package; does not prove every possible path or physical hardware timing.'))
if __name__=='__main__':main()
