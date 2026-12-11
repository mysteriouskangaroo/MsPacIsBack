"""Verify the single-file mspacman.7z package in isolated and installed ROM paths."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
from types import SimpleNamespace
import project


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mame',action='append',help='MAME executable; repeat to test multiple versions')
    parser.add_argument('--installed',action='store_true')
    args=parser.parse_args()
    output=project.ROOT/'src/mspac-is-back/build'
    verification=json.loads((output/'verification.json').read_text())
    assert verification['status']=='passed' and verification['packaged']
    assert verification['package']['entry_count']==verification['package']['template_entry_count']
    assert verification['package']['original_structure_preserved']
    assert not verification['package']['loose_files_required']
    assert project.source_digest(project.ROOT/'src/mspac-is-back/asm')==verification['source_sha256']
    archive=Path(verification['archive'])
    assert archive.name=='mspacman.7z'
    digest=verification['archive_sha256']
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==digest
    runtimes=output/'package-validation'
    runtimes.mkdir(exist_ok=True)
    report_path=output/'mame-package-report.json'
    report_path.unlink(missing_ok=True)
    results=[]
    with tempfile.TemporaryDirectory(prefix='only-one-archive-',dir=runtimes) as directory:
        isolated=Path(directory)/'mspacman.7z'
        shutil.copyfile(archive,isolated)
        assert list(isolated.parent.iterdir())==[isolated]
        cases=[('isolated',isolated)]
        if args.installed:
            installed=Path(verification['deployment']['archive'])
            assert hashlib.sha256(installed.read_bytes()).hexdigest()==verification['deployment']['archive_sha256']
            for name in ('mspacman.zip','mspacman.7z','mspacmnf.zip','mspacmnf.7z','mspacman','mspacmnf'):
                if name==installed.name:continue
                assert not (installed.parent/name).exists(),'Shadowing installed ROM set: '+name
            cases.append(('installed',installed))
        for index,mame in enumerate(args.mame or [project.config()['mame']]):
            executable=project.resolve(mame)
            version=subprocess.run([str(executable),'-help'],capture_output=True,text=True,check=True).stdout.splitlines()[0]
            for label,path in cases:
                name=f'package-validation/mame-{index}-{label}'
                selected_digest=hashlib.sha256(path.read_bytes()).hexdigest()
                selected_driver=project.driver_for_archive(path)
                project.smoke(SimpleNamespace(tree='mspac-is-back'),archive_path=path,mame_path=mame,report_name=name,driver_override=selected_driver,expected_archive_sha256=selected_digest)
                smoke=json.loads((output/(name+'.json')).read_text())
                runtime=runtimes/f'mame-{index}-{label}-service'
                runtime.mkdir(exist_ok=True)
                evidence=runtime/'startup-grid-result.json'
                evidence.unlink(missing_ok=True)
                with tempfile.TemporaryDirectory(prefix='clean-settings-',dir=runtime) as settings:
                    command=[str(executable),selected_driver,'-noreadconfig','-rompath',str(path.parent),
                             '-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','300',
                             '-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/startup-grid.lua'),
                             '-cfg_directory',str(Path(settings)/'cfg'),'-nvram_directory',str(Path(settings)/'nvram'),
                             '-snapshot_directory',str(runtime/'snap')]
                    run=subprocess.run(command,cwd=runtime,capture_output=True,text=True,timeout=90)
                project.write(runtime/'mame.log',run.stdout+run.stderr)
                assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
                service=json.loads(evidence.read_text())
                assert service['passed'] and service['service_seen'],service.get('failures')
                assert hashlib.sha256(path.read_bytes()).hexdigest()==selected_digest
                results.append(dict(version=version,rompath=label,smoke_checks=smoke['checks'],
                                    service_enter_exit=True,archive_sha256=selected_digest,driver=selected_driver))
                print('PASS '+version+': '+label+' archive only; exact ROMs, startup/coin/start, service enter/exit',flush=True)
    project.write(report_path,dict(passed=True,archive=str(archive),archive_sha256=digest,
                                  source_sha256=verification['source_sha256'],results=results,
                                  limits='Scripted startup, loaded ROM regions, coin/start and real service switch only; audio disabled. Not full gameplay or physical-board validation.'))


if __name__=='__main__':
    main()
