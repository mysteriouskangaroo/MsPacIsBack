"""Exact built/installed package: real free-play DIP, attract loops and both starts."""
import argparse, concurrent.futures, hashlib, json, os, subprocess, tempfile
from pathlib import Path
import project, high_scores
from freeplay_test_support import freeplay_offsets
from high_score_test_support import high_score_offsets
from continue_test_support import continue_offsets

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');p.add_argument('--high-score-header',action='store_true',help='Retain a nonzero high score, blank its display and verify native start redraw');args=p.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';base=out/'freeplay-baseline'
    v=json.loads((out/'verification.json').read_text())
    assert v['status']=='passed'and v['packaged']and v['source_sha256']==project.source_digest(project.ROOT/'src/mspac-is-back/asm')
    archive=Path((v['deployment']if args.installed else v)['archive']);sha=project.archive_sha256(v,archive)
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==sha
    differences={}
    for name,_,size in project.CHIPS:
        a=(base/'chips'/name).read_bytes();b=(out/'chips'/name).read_bytes()
        offsets={i for i,(x,y)in enumerate(zip(a,b))if x!=y}
        assert len(a)==len(b)==size and offsets<=(freeplay_offsets(name)|high_score_offsets(name)|continue_offsets(name)),(name,offsets)
        if offsets:differences[name]=sorted(offsets)
    assert set(differences)==({'pacman.6e','pacman.6j'}|{n for n,_,_ in project.CHIPS if high_score_offsets(n)})
    for a in (base/'assets').rglob('*'):
        if a.is_file():high_scores.verify_graphics(a.read_bytes(),(out/'assets'/a.relative_to(base/'assets')).read_bytes(),a.name)
    cases=[('idle',1)]+[(action,players)for action in ('intro','help','demo','paid')for players in (1,2)]
    if args.high_score_header:cases=[c for c in cases if c[0]!='idle']
    test_root=('freeplay-header'if args.high_score_header else'freeplay-attract')+('-installed'if args.installed else'')
    def run(case):
        action,players=case;where=out/test_root/f'{action}-{players}p';where.mkdir(parents=True,exist_ok=True)
        evidence=where/'freeplay-attract-result.json';evidence.unlink(missing_ok=True)
        with tempfile.TemporaryDirectory(prefix='cfg-',dir=where)as cfg:
            cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_archive(archive),'-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','600','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/freeplay-attract.lua'),'-cfg_directory',cfg,'-nvram_directory',str(Path(cfg)/'nvram')]
            r=subprocess.run(cmd,cwd=where,env=dict(os.environ,MSPAC_FREEPLAY_ACTION=action,MSPAC_FREEPLAY_PLAYERS=str(players),MSPAC_TEST_HIGH_SCORE='12345670'if args.high_score_header else'0'),capture_output=True,text=True,timeout=180)
        (where/'mame.log').write_text(r.stdout+r.stderr)
        assert r.returncode==0 and evidence.exists(),r.stdout+r.stderr
        result=json.loads(evidence.read_text());assert result['passed'],result
        assert result['gate_reads']>0
        assert result['start_reads']==(0 if action in ('idle','paid')else 1),result
        if args.high_score_header:assert result['header_checks']>0 and result['retained_high_score']==12345670,result
        print('PASS free-play attract:',action,players,'players;',result['frames'],'frames',flush=True)
        return result
    with concurrent.futures.ThreadPoolExecutor(max_workers=3)as pool:results=list(pool.map(run,cases))
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==sha
    limits='Real Coinage DIP/coins/starts. Header regression seeds retained eight-digit score and blanks only its display before native start; checks redraw in READY/active without exceeding the score.'if args.high_score_header else'Real Coinage DIP, coins and starts from cold boot; no RAM injection.'
    project.write(out/(test_root+'-report.json'),dict(passed=True,archive=str(archive),archive_sha256=sha,source_sha256=v['source_sha256'],changed_cpu_offsets=differences,assets_unchanged=True,cases=results,limits=limits+' Tests the reported attract/start scenarios, not all gameplay or physical timing.'))
if __name__=='__main__':main()
