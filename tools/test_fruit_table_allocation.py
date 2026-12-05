"""Audit superseded geometry words on the saved source-built pre-tour package."""
from pathlib import Path
import concurrent.futures,hashlib,json,os,subprocess,tempfile
import project
import generate_hybrid_mazes as hybrid

def main():
    out=project.ROOT/'src/mspac-is-back/build';base=out/'scenic-fruit-baseline'
    v=json.loads((base/'verification.json').read_text());archive=base/'merged-roms/mspacman.7z'
    assert v['status']=='passed'and project.source_digest(base/'asm')==v['source_sha256']
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
    assert not project.runtime_overrides(v),'baseline must be the complete merged archive'
    fixture=base/'tests/hybrid-maze-support.lua';fixture.parent.mkdir(exist_ok=True)
    fixture.write_text(hybrid.test_support(json.loads((base/'asm/hybrid-generated.json').read_text())))
    def run(scenario):
        where=out/'fruit-table-allocation'/scenario;where.mkdir(parents=True,exist_ok=True)
        result_file=where/'fruit-table-allocation.json';result_file.unlink(missing_ok=True)
        with tempfile.TemporaryDirectory(prefix='cfg-',dir=where)as cfg:
            command=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','20000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/fruit-table-allocation.lua'),'-cfg_directory',cfg,'-nvram_directory','nvram']
            proc=subprocess.run(command,cwd=where,capture_output=True,text=True,timeout=600,env=dict(os.environ,MSPAC_PROJECT_ROOT=str(project.ROOT),MSPAC_FRUIT_TABLE_AUDIT=scenario,MSPAC_HELP_ACTION='service-hold',MSPAC_RACK_SKIP='0'))
        (where/'mame.log').write_text(proc.stdout+proc.stderr)
        assert proc.returncode==0 and result_file.exists(),proc.stdout+proc.stderr
        result=json.loads(result_file.read_text());assert not result['reads'],result
        if scenario!='service':assert result['controls']>0,result
        flow=json.loads((where/({'boards':'board-start-colors','fruit':'hybrid-fruit','service':'attract-instructions'}[scenario]+'-result.json')).read_text())
        assert flow.get('passed',not flow.get('failures')),flow
        if scenario=='boards':assert flow['boards']==54 and flow['cutscene_boards']==[2,5,9,14,18,54]
        if scenario=='fruit':assert len(flow['cases'])==288
        if scenario=='service':assert flow['service_seen']and flow['intro_exit']>0
        print('PASS retired-table allocation:',scenario,result['frames'],'frames; zero candidate reads;',result['controls'],'live selector reads',flush=True)
        return scenario,dict(allocation=result,flow=flow)
    with concurrent.futures.ThreadPoolExecutor(max_workers=2)as pool:results=dict(pool.map(run,('boards','fruit','service')))
    project.write(out/'fruit-table-allocation-report.json',dict(passed=True,source_sha256=v['source_sha256'],archive_sha256=v['archive_sha256'],spans=[[0x8800,0x8807],[0x9474,0x947b],[0x9499,0x94a0],[0x94b5,0x94bc],[0x951c,0x9523],[0x9578,0x957f],[0x95df,0x95e2]],results=results,limits='Source trace plus bounded read-only MAME audit, including cold boot/attract, all54 starts/scenes,288 fruit paths and service entry/exit. Not proof of every possible state or physical timing.'))
if __name__=='__main__':main()
