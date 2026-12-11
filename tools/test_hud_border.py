"""Raster differential: fruit history must not change any existing maze pixel."""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess,zlib
import project

def png(path):
    """Decode completed MAME PNG snapshots using only the standard library."""
    data=path.read_bytes();assert data[:8]==b'\x89PNG\r\n\x1a\n'
    pos=8;stream=b'';palette=None
    while pos<len(data):
        n,kind=struct.unpack_from('>I4s',data,pos)
        block=data[pos+8:pos+8+n];pos+=n+12
        if kind==b'IHDR':w,h,depth,typ,_,_,interlace=struct.unpack('>IIBBBBB',block)
        elif kind==b'PLTE':palette=[tuple(block[i:i+3]) for i in range(0,len(block),3)]
        elif kind==b'IDAT':stream+=block
    assert depth==8 and not interlace
    bpp={2:3,3:1,6:4}[typ];raw=zlib.decompress(stream);rows=[];prev=bytearray(w*bpp)
    for y in range(h):
        f=raw[y*(w*bpp+1)];row=bytearray(raw[y*(w*bpp+1)+1:(y+1)*(w*bpp+1)])
        assert 0<=f<=4
        for i in range(len(row)):
            a=row[i-bpp] if i>=bpp else 0;b=prev[i];c=prev[i-bpp] if i>=bpp else 0
            if f==1:p=a
            elif f==2:p=b
            elif f==3:p=(a+b)//2
            elif f==4:
                v=a+b-c;da,db,dc=abs(v-a),abs(v-b),abs(v-c)
                p=a if da<=db and da<=dc else b if db<=dc else c
            else:p=0
            row[i]=(row[i]+p)&255
        rows.append([palette[v] for v in row] if typ==3 else [tuple(row[i:i+3]) for i in range(0,len(row),bpp)])
        prev=row
    return w,h,rows

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--installed',action='store_true');args=parser.parse_args()
    out=project.ROOT/'src/mspac-is-back/build';v=json.loads((out/'verification.json').read_text());info=v['deployment'] if args.installed else v
    archive=Path(info['archive']);overrides=project.runtime_overrides(info)
    assert v['status']=='passed' and project.source_digest(project.ROOT/'src/mspac-is-back/asm')==v['source_sha256']
    def check():
        assert hashlib.sha256(archive.read_bytes()).hexdigest()==project.archive_sha256(v,archive)
        for entry in overrides:assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest()==entry['sha256']
    check();runtime=out/('hud-border-installed' if args.installed else 'hud-border');runtime.mkdir(exist_ok=True)
    evidence=runtime/'hud-border-result.json';evidence.unlink(missing_ok=True)
    cmd=[str(project.resolve(project.config()['mame'])),project.driver_for_rompath(archive.parent),'-noreadconfig','-rompath',str(archive.parent),'-window','-video','none','-sound','none','-nothrottle','-skip_gameinfo','-seconds_to_run','120','-autoboot_delay','0','-autoboot_script',str(project.ROOT/'tests/hud-border.lua'),'-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
    run=subprocess.run(cmd,cwd=runtime,capture_output=True,text=True,timeout=90);(runtime/'mame.log').write_text(run.stdout+run.stderr)
    assert run.returncode==0 and evidence.exists(),run.stdout+run.stderr
    r=json.loads(evidence.read_text());assert len(r['cases'])==40
    allowed=set(range(0x4002,0x400c))|set(range(0x4022,0x402c));allowed|={a+0x400 for a in allowed}
    for c in r['cases']:
        assert set(c['changed_addresses'])<=allowed,c
        w,h,before=png(runtime/'snap'/(c['name']+'-before.png'))
        aw,ah,after=png(runtime/'snap'/(c['name']+'-after.png'))
        assert (w,h)==(aw,ah)==(224,288)
        outside=[(x,y) for y in range(272) for x in range(w) if before[y][x]!=after[y][x]]
        c['maze_pixels_changed']=len(outside);assert not outside,(c['name'],outside[:16])
        if c['maze']==4:
            y=24 if c['rotated'] else 271
            border=before[y][103]
            assert all(before[y][x]==border for x in range(104,120)),c['name']+' perimeter gap'
            assert all(after[y][x]==border for x in range(104,120)),c['name']+' HUD clipped perimeter'
            c['closed_border_pixels']=16
    check();r.update(passed=True,source_sha256=v['source_sha256'],archive_sha256=project.archive_sha256(v,archive),archive=str(archive),installed=args.installed,clone_overrides=overrides,limits='Source-built RAM-seeded wall/HUD calls, all4 mazes/both orientations/5 original color choices; not complete gameplay or physical timing.')
    (out/('hud-border-installed-report.json' if args.installed else 'hud-border-report.json')).write_text(json.dumps(r,indent=2)+'\n')
    print('PASS HUD border:40 full-raster comparisons; closed maze4 perimeter; no maze pixels or non-HUD video/color addresses changed')
if __name__=='__main__':main()
