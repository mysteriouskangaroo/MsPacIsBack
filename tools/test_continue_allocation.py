"""Audit unused physical6J copies; preserve independent low-U7 diagnostics/Easter egg."""
from pathlib import Path
import concurrent.futures,hashlib,json,os,subprocess,tempfile
import project

def main():
    out=project.ROOT/'src/mspac-is-back/build';base=out/'continue-baseline'
    v=json.loads((base/'verification.json').read_text());archive=base/'mame-roms/mspacman.7z'
    assert project.source_digest(base/'asm')==v['source_sha256']
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
    def run(scenario):
        where=out/'continue-allocation'/scenario;where.mkdir(parents=True,exist_ok=True)
        evidence=where/'continue-allocation.json';evidence.unlink(missing_ok=True)
        with tempfile.TemporaryDirectory(prefix='cfg-',dir=where)as cfg:
            cmd=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','20000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/continue-allocation.lua'),'-cfg_directory',cfg,'-nvram_directory','nvram']
            p=subprocess.run(cmd,cwd=where,capture_output=True,text=True,timeout=600,env=dict(os.environ,MSPAC_PROJECT_ROOT=str(project.ROOT),MSPAC_CONTINUE_AUDIT=scenario,MSPAC_HELP_ACTION='service-hold',MSPAC_RACK_SKIP='0'))
        (where/'mame.log').write_text(p.stdout+p.stderr)
        assert p.returncode==0 and evidence.exists(),p.stdout+p.stderr
        result=json.loads(evidence.read_text());assert not result['reads'],result
        name={'boards':'board-start-colors','fruit':'hybrid-fruit','service':'attract-instructions'}[scenario]
        flow=json.loads((where/(name+'-result.json')).read_text());assert flow.get('passed',not flow.get('failures')),flow
        if scenario!='service':assert result['controls']>0
        print('PASS continue allocation:',scenario,result['frames'],'frames; zero physical-copy reads',flush=True)
        return scenario,dict(allocation=result,flow=flow)
    with concurrent.futures.ThreadPoolExecutor(max_workers=3)as pool:results=dict(pool.map(run,('boards','fruit','service')))
    project.write(out/'continue-allocation-report.json',dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],spans=[[0xb92a,0xb9d1],[0xba4f,0xbae1]],results=results,limits='Bounded cold boot/attract/54-board/all-scene/288-fruit/service audit of high copies and corresponding disabled-bank reads; not every path or physical timing.'))
if __name__=='__main__':main()
