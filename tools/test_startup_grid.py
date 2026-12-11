"""Exact native alignment-grid pixels at cold boot and after service diagnostics."""
from pathlib import Path
import argparse,concurrent.futures,hashlib,json,os,subprocess,tempfile
import project
from test_hud_border import png

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');p.add_argument('--reproduce-only',action='store_true');args=p.parse_args()
 out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text());base=out/'act6-celebration-baseline';old=json.loads((base/'verification.json').read_text());info=v['deployment']if args.installed else v
 archive=Path(info['archive']);reference=base/'merged-roms/mspacman.7z'
 broken=out/'startup-grid-broken-baseline'
 if args.reproduce_only:v=json.loads((broken/'verification.json').read_text());info=v;archive=broken/'merged-roms/mspacman.7z'
 def verify():
  assert v['status']=='passed'and v['packaged']and project.source_digest(broken/'asm'if args.reproduce_only else project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
  assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
  assert hashlib.sha256(reference.read_bytes()).hexdigest()==old['archive_sha256']
  for e in project.runtime_overrides(info):
   path=archive.parent/'mspacmnf'/Path(e['path']).name if args.reproduce_only else Path(e['path'])
   assert hashlib.sha256(path.read_bytes()).hexdigest()==e['sha256']
 verify();runtime=out/('startup-grid-reproduction'if args.reproduce_only else'startup-grid-installed'if args.installed else'startup-grid')
 def run(item):
  name,path=item;where=runtime/name;where.mkdir(parents=True,exist_ok=True);evidence=where/'startup-grid-result.json';evidence.unlink(missing_ok=True)
  cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(path.parent),'-noreadconfig','-rompath',str(path.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','300','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/startup-grid.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
  with tempfile.TemporaryDirectory(prefix='settings-',dir=where)as settings:
   cmd[cmd.index('-cfg_directory')+1]=str(Path(settings)/'cfg');cmd[cmd.index('-nvram_directory')+1]=str(Path(settings)/'nvram')
   r=subprocess.run(cmd,cwd=where,capture_output=True,text=True,timeout=90)
  (where/'mame.log').write_text(r.stdout+r.stderr);assert r.returncode==0 and evidence.exists(),r.stdout+r.stderr
  result=json.loads(evidence.read_text());assert result['passed']and result['service_seen'],result['failures']
  return name,result
 with concurrent.futures.ThreadPoolExecutor(max_workers=2)as pool:results=dict(pool.map(run,[('baseline',reference),('modified',archive)]))
 checks=[]
 for index in (1,2):
  a,b=results['baseline']['grids'][index-1],results['modified']['grids'][index-1]
  assert a['video']==b['video']and a['colors']==b['colors'],'native grid drawing/state changed'
  before=png(runtime/f'baseline/snap/grid-{index}.png');after=png(runtime/f'modified/snap/grid-{index}.png')
  assert before[:2]==after[:2]==(224,288)
  changed=sum(a!=b for ra,rb in zip(before[2],after[2])for a,b in zip(ra,rb))
  assert (changed>0)if args.reproduce_only else(changed==0),('grid raster mismatch',index,changed)
  checks.append(dict(grid=index,changed_pixels=changed,frame=b['frame']))
 before=(base/'assets/5e').read_bytes();after=(out/'assets/5e').read_bytes()
 if not args.reproduce_only:assert before[0x3c0:0x400]==after[0x3c0:0x400],'preserve all four native grid glyphs'
 verify();project.write(out/('startup-grid-reproduction-report.json'if args.reproduce_only else'startup-grid-installed-report.json'if args.installed else'startup-grid-report.json'),dict(passed=True,reproduced=args.reproduce_only,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),installed=args.installed,checks=checks,results=results,limits='Real cold boot and service switch; read-only native grid/video observations and full224x288 raster comparisons against source-built pre-finale package. Not physical monitor, board I/O or timing validation.'))
 print('PASS '+('reproduced corruption'if args.reproduce_only else'native startup grid')+': cold boot and service exit; exact video/color RAM; '+str(checks),flush=True)
if __name__=='__main__':main()
