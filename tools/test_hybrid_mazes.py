"""Exact-package hybrid fruit-route and physical artwork checks; no original CPU inputs."""
from pathlib import Path
import argparse,hashlib,json,subprocess
import project
import generate_hybrid_mazes as hybrid

def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('--installed',action='store_true');args=p.parse_args()
 b=project.ROOT/'src/mspac-is-back/build';v=json.loads((b/'verification.json').read_text());info=v['deployment']if args.installed else v
 archive=Path(info['archive']);overrides=project.runtime_overrides(info)
 def check():
  assert v['status']=='passed'and v['source_sha256']==project.source_digest(project.ROOT/'src/mspac-is-back/asm')
  assert hashlib.sha256(archive.read_bytes()).hexdigest()==info['archive_sha256']
  for e in overrides:assert hashlib.sha256(Path(e['path']).read_bytes()).hexdigest()==e['sha256']
 check();r,bins,art=hybrid.generate();hybrid.emit(r,bins,art,False)
 # Verify every output wall glyph's rotation in the actual packaged full5E.
 gfx=(b/'assets/5e').read_bytes();pixels={g:hybrid.wall_pixels(gfx[g*16:g*16+16])for g in range(0xc0,0x100)}
 for g,t in zip(range(0xc0,0x100),r['rotation_table']):assert pixels[t]==tuple(tuple(reversed(row))for row in reversed(pixels[g]))
 # Thin outline-only joins must not expand into adjacent actor artwork.
 expected={0xc8:[0,0,0,24,24,24,24,24],0xc9:[24,24,24,24,24,0,0,0],
           0xca:[24]*8,0xcb:[0,0,0,255,255,0,0,0],
           0xcc:[24,24,24,31,31,0,0,0],0xcd:[24,24,24,248,248,0,0,0],
           0xf6:[0,0,0,31,31,24,24,24],0xf7:[0,0,0,248,248,24,24,24],
           0xf8:[0,0,0,248,248,0,0,0],0xf9:[0,0,0,31,31,0,0,0]}
 for g,rows in expected.items():
  assert pixels[g]==tuple(tuple(3 if mask&(128>>x)else 0 for x in range(8))for mask in rows),hex(g)
 # Retain the separate native tunnel-curl correction.
 definitions=json.loads((hybrid.ASM/'hybrid-mazes.json').read_text())['mazes']
 for mi,definition in enumerate(definitions,4):
  if definition['bottom']!=4:continue
  x=2 if definition['top']==1 else 0
  tiles=r['mazes'][mi]['video_walls']
  assert tiles[hybrid.address(x,15)]==0xea
  assert tiles[hybrid.address(27-x,15)]==0xeb
  for xx in range(x):assert tiles[hybrid.address(xx,15)]==0xdb
 # The four native layouts retain exact original bitmap artwork after aliases.
 source=json.loads((hybrid.ASM/'graphics/hybrid-wall-source.json').read_text())['glyphs']
 for g,alias in hybrid.ALIASES.items():assert hybrid.wall_pixels(bytes.fromhex(source[f'{g:02x}']))==pixels[alias]
 runtime=b/('hybrid-installed'if args.installed else'hybrid');runtime.mkdir(exist_ok=True);evidence=runtime/'hybrid-fruit-result.json';evidence.unlink(missing_ok=True)
 cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','20000','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/hybrid-fruit.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
 proc=subprocess.run(cmd,cwd=runtime,capture_output=True,text=True,timeout=480);(runtime/'mame.log').write_text(proc.stdout+proc.stderr)
 assert proc.returncode==0 and evidence.exists(),proc.stdout+proc.stderr
 result=json.loads(evidence.read_text());assert result['passed'],result['failures']
 assert len(result['cases'])==288 and result['centers']>12000 and result['minimum_sp']>=0x4f60 and result['decoder_trap_reads']==0,result
 assert result['continuous_cases']==160 and result['route_steps']>10000,result
 assert result['tour_cases']==128,result
 assert {(c['stage'],c['entry'],c['exit'])for c in result['cases']}=={(stage,entry,exit)for stage in range(1,19)for entry in range(4)for exit in range(4)}
 check();result.update(source_sha256=v['source_sha256'],archive_sha256=info['archive_sha256'],archive=str(archive),clone_overrides=overrides,installed=args.installed,wall_rotation_bitmaps=64,native_alias_bitmaps=4,limits='RAM-call stubs and controlled choice register exhaust paths; actual native motion runs once per test frame. No ROM patches or runtime dependency. Not complete interactive gameplay or physical hardware validation.')
 project.write(b/('hybrid-installed-report.json'if args.installed else'hybrid-report.json'),result)
 print('PASS hybrid:288 actual fruit lifecycles, nine mazes/both orientations/all16 entrance-exit combinations;',result['centers'],'corridor centers;128 authored mashup tours;160 continuous classic/hybrid routes without reversals; bounded stack; no decoder traps;64 exact rotated wall bitmaps; native artwork preserved')
if __name__=='__main__':main()
