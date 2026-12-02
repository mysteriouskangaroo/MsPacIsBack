"""Read-only physical-ROM capacity audit; only verified source-built CPU images.

Writes measurements under build/, never assembles, patches, packages or deploys.
--runtime also observes the exact packaged set using existing local MAME scenarios.
Compression prototypes verify byte-for-byte round trips; no Z80 decoder is shipped.
"""
from pathlib import Path
import argparse, collections, hashlib, json, os, re, subprocess, tempfile
import project

BUILD=project.ROOT/'src/mspac-is-back/build'
ASM=project.ROOT/'src/mspac-is-back/asm'
OUT=BUILD/'rom-space-audit'
CANDIDATES=[(0x37cb,0x390a,'legacy attract texts'),
            (0x39d2,0x3a4f,'legacy Japanese names'),
            (0x3d00,0x3e4f,'legacy character/title texts')]

def verified(tree):
    b=project.ROOT/'src'/tree/'build'
    v=json.loads((b/'verification.json').read_text())
    assert v['status']=='passed'
    assert v['source_sha256']==project.source_digest(project.ROOT/'src'/tree/'asm')
    return b,v

def nibbles(data):
    codes=[]
    for v in data: codes.extend([v] if v<15 else [15,v>>4,v&15])
    packed=bytes((codes[i]<<4)|(codes[i+1] if i+1<len(codes) else 0) for i in range(0,len(codes),2))
    it=iter(n for v in packed for n in (v>>4,v&15));out=[]
    while len(out)<len(data):
        v=next(it);out.append((next(it)<<4)|next(it) if v==15 else v)
    assert bytes(out)==data
    return len(packed)

def three_bits(data,common):
    bits=''.join(format(common.index(v),'03b') if v in common else '111'+format(v,'08b') for v in data)
    packed=int(bits+'0'*((-len(bits))%8),2).to_bytes((len(bits)+7)//8,'big')
    bits=''.join(format(v,'08b') for v in packed);out=[];cursor=0
    while len(out)<len(data):
        key=int(bits[cursor:cursor+3],2);cursor+=3
        if key==7:out.append(int(bits[cursor:cursor+8],2));cursor+=8
        else:out.append(common[key])
    assert bytes(out)==data
    return len(packed)

def pair_dictionary(original,limit):
    used=set(b''.join(original));tokens=[v for v in range(0x40,0x80)if v not in used]
    streams=list(original);dictionary={}
    for token in tokens[:limit]:
        counts=collections.Counter()
        for stream in streams:
            for i in range(len(stream)-1):
                pair=stream[i:i+2]
                if all(v not in dictionary for v in pair):counts[pair]+=1
        if not counts:break
        pair,n=counts.most_common(1)[0]
        if n<=2:break
        dictionary[token]=pair
        streams=[stream.replace(pair,bytes([token])) for stream in streams]
    for stream,source in zip(streams,original):
        assert b''.join(dictionary.get(v,bytes([v]))for v in stream)==source
    return dict(entries=len(dictionary),dictionary_bytes=2*len(dictionary),
                token_base=min(dictionary),stream_bytes=list(map(len,streams)),
                original_bytes=sum(map(len,original)),
                stored_bytes=sum(map(len,streams))+2*len(dictionary),
                savings_before_decoder=sum(map(len,original))-sum(map(len,streams))-2*len(dictionary))

def archive_check(v):
    archive=Path(v['archive']);assert hashlib.sha256(archive.read_bytes()).hexdigest()==v['archive_sha256']
    for entry in project.runtime_overrides(v):assert hashlib.sha256(Path(entry['path']).read_bytes()).hexdigest()==entry['sha256']
    return archive

def runtime(v):
    archive=archive_check(v);runs={}
    for scenario in ['boards','service','fruit']:
        where=OUT/scenario;where.mkdir(parents=True,exist_ok=True)
        evidence=where/'rom-space-reads.json';evidence.unlink(missing_ok=True)
        env=dict(os.environ,MSPAC_PROJECT_ROOT=str(project.ROOT),MSPAC_SPACE_SCENARIO=scenario,
                 MSPAC_HELP_ACTION='service-hold',MSPAC_HELP_BASELINE='0',MSPAC_FRUIT_CANONICAL='0',
                 MSPAC_SPACE_HYBRID='1'if json.loads((ASM/'manifest.json').read_text()).get('hybrid_maze_cycle')else'0')
        cmd=[str(project.resolve(project.config()['mame'])),'mspacmnf','-noreadconfig',
             '-rompath',str(archive.parent),'-video','none','-sound','none','-nothrottle',
             '-skip_gameinfo','-seconds_to_run','3000','-autoboot_delay','0',
             '-autoboot_script',str(project.ROOT/'tests/rom-space-audit.lua'),
             '-cfg_directory','cfg','-nvram_directory','nvram','-snapshot_directory','snap']
        with tempfile.TemporaryDirectory(prefix='inputs-',dir=where)as settings:
            cmd[cmd.index('-cfg_directory')+1]=str(Path(settings)/'cfg')
            cmd[cmd.index('-nvram_directory')+1]=str(Path(settings)/'nvram')
            p=subprocess.run(cmd,cwd=where,env=env,capture_output=True,text=True,timeout=200)
        (where/'mame.log').write_text(p.stdout+p.stderr)
        assert p.returncode==0 and evidence.exists(),p.stdout+p.stderr
        r=json.loads(evidence.read_text())
        name={'boards':'board-start-colors','service':'attract-instructions','fruit':'fruit-popup'}[scenario]
        checks=json.loads((where/(name+'-result.json')).read_text());assert not checks['failures'],checks['failures']
        if scenario=='boards':assert checks['boards']==93 and r['frames']>10000
        if scenario=='service':assert checks['service_seen']
        if scenario=='fruit':assert checks['passed'] and len(checks['cases'])==71 and r['controls']['fruit_helper']==139 and r['controls']['fruit_release']==139
        elif scenario=='service' or env['MSPAC_SPACE_HYBRID']!='1':assert r['controls']['help_text']>0,r
        hits={int(a):h for a,h in r['physical_6j_reads'].items()}
        r['candidate_reads']=[dict(start=hex(a),end=hex(z-1),bytes=z-a,
                             reads=sum(hits.get(x,{}).get('count',0)for x in range(a,z)))for a,z,_ in CANDIDATES]
        runs[scenario]=r
        print(scenario,r['frames'],'frames; controls',r['controls'],
              '; candidate reads',[c['reads']for c in r['candidate_reads']],flush=True)
    archive_check(v);return runs

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--runtime',action='store_true');args=parser.parse_args()
    b,v=verified('mspac-is-back');base,bv=verified('speedup-originals')
    cpu=(b/'cpu-enabled.bin').read_bytes();canonical=(base/'cpu-disabled.bin').read_bytes()
    pads=[]
    for name,_,_ in project.CHIPS:
        for line in (b/(name+'.lst')).read_text().splitlines():
            m=re.match(r'^\s*\d+\s+([0-9A-F]{4})\s+.*?\bDS\s+\$([0-9A-F]+)-\$',line)
            if m and int(m[2],16)>int(m[1],16):
                pads.append(dict(chip=name,start=hex(int(m[1],16)),end=hex(int(m[2],16)-1),bytes=int(m[2],16)-int(m[1],16)))
    # The original audit predates hybrid packing. Never interpret the new
    # compressed pools as the obsolete four native byte streams.
    manifest=json.loads((ASM/'manifest.json').read_text())
    if manifest.get('hybrid_maze_cycle'):
        import generate_hybrid_mazes as hybrid
        geometry,bins,art=hybrid.generate();hybrid.emit(geometry,bins,art,False)
        pools=[dict(start=hex(x['start']),end=hex(x['end']-1),capacity=x['end']-x['start'],
                    used=x['cursor']-x['start'],free=x['end']-x['cursor'])for x in bins]
        r=dict(status='current allocated hybrid implementation',source_sha256=v['source_sha256'],
               archive_sha256=v['archive_sha256'],physical_cpu_bytes=sum(size for _,_,size in project.CHIPS),
               geometries=9,presentations=18,wall_bytes=geometry['wall_bytes'],dot_bytes=geometry['dot_bytes'],
               maximum_wall_dictionary_depth=geometry['max_dictionary_depth'],data_pools=pools,
               remaining_data_pool_bytes=sum(x['free']for x in pools),explicit_padding= pads,
               legacy_text_candidates='The three former candidates now contain helper code and allocated data; not free space.',
               limitations='Data-pool holes and assembly padding overlap conceptually; do not add totals. Mirrors are not additional physical storage. No promise another maze fits. Bounded runtime traces are not proof of hardware safety.')
        if args.runtime:r['runtime']=runtime(v)
        project.write(OUT/'report.json',r)
        print('Current nine geometries/18 presentations:',r['wall_bytes'],'wall bytes,',r['dot_bytes'],
              'dot bytes;',r['remaining_data_pool_bytes'],'scattered free data-pool bytes')
        return
    walls=[];dots=[];mazes=[]
    for i,(ws,ds,meta,end)in enumerate(zip([0x88c1,0x8bae,0x8ea8,0x9179],
            [0x8a3b,0x8d27,0x9018,0x92ec],[0x8b2c,0x8e17,0x9109,0x93f9],
            [0x8bae,0x8ea8,0x9179,0x946a]),1):
        wall=cpu[ws:cpu.index(0,ws)+1];dot=cpu[ds:ds+240];walls.append(wall);dots.append(dot)
        mazes.append(dict(maze=i,wall_address=hex(ws),wall_stream_bytes=len(wall),wall_allocation_bytes=ds-ws,
                          dot_bytes=240,metadata_bytes=end-meta,band_bytes=end-ws))
    common=[v for v,n in collections.Counter(b''.join(dots)).most_common(7)]
    nibble=sum(nibbles(s)for s in dots);three=sum(three_bits(s,common)for s in dots)+len(common)
    pair=pair_dictionary(walls,16)
    pac_wall=canonical[0x3435:canonical.index(0,0x3435)+1];pac_dot=canonical[0x35b5:0x36a5]
    pac_common=[v for v,n in collections.Counter(b''.join(dots+[pac_dot])).most_common(7)]
    five_pairs=pair_dictionary(walls+[pac_wall],16)
    r=dict(status='measured; no space reclaimed',source_sha256=v['source_sha256'],
           canonical_source_sha256=bv['source_sha256'],archive_sha256=v['archive_sha256'],
           physical_cpu_bytes=sum(size for _,_,size in project.CHIPS),
           explicit_target_padding_bytes=sum(p['bytes']for p in pads),padding=pads,
           largest_padding=max(p['bytes']for p in pads),mazes=mazes,
           dot_compression=dict(original_bytes=960,nibble_escape_bytes=nibble,
                                seven_value_3bit_bytes=three,shared_values=common,
                                savings_before_decoder=960-three),
           wall_pair_compression=pair,
           combined_compression_savings_before_decoder=960-three+pair['savings_before_decoder'],
           pacman=dict(wall_allocation_bytes=0x35b5-0x3435,wall_stream_bytes=len(pac_wall),
                       dot_bytes=len(pac_dot),allocated_wall_plus_dots_bytes=624,
                       original_storage_already_reused=True,
                       five_wall_pair_bytes=five_pairs['stored_bytes'],
                       five_dot_3bit_bytes=sum(three_bits(s,pac_common)for s in dots+[pac_dot])+7,
                       added_compressed_geometry_bytes=five_pairs['stored_bytes']+sum(three_bits(s,pac_common)for s in dots+[pac_dot])+7-pair['stored_bytes']-three,
                       additional_needs='Fruit entrance/exit scripts, energizers, total, scatter targets, selector, tunnel/color and rotation review.'),
           legacy_text_candidates=[dict(start=hex(a),end=hex(z-1),bytes=z-a,purpose=name,
                              classification='candidate only: requires static caller/failure-path proof before reuse')for a,z,name in CANDIDATES],
           legacy_text_candidate_bytes=sum(z-a for a,z,_ in CANDIDATES),
           exclusions='Preserve startup code, native pointer table36A5..3712, diagnostics390A..39D1, Easter egg3A4F..3B07, sound tables/music3B30..3CDF, new helper3CE0..3CF8 and all traps. Candidate measurements are not an allocator or a certification.',
           limitations='Padding is scattered. Compression numbers include dictionaries but exclude Z80 decoder/selector costs. No compression decoder, relocation, new maze or hardware test has been implemented. Zero observed reads is bounded scenario evidence, not proof of unreachability.')
    if args.runtime:r['runtime']=runtime(v)
    assert v['source_sha256']==project.source_digest(ASM)
    project.write(OUT/'report.json',r)
    print('Padding',r['explicit_target_padding_bytes'],'bytes; text candidates',r['legacy_text_candidate_bytes'],
          '; compression savings before decoder',r['combined_compression_savings_before_decoder'],
          '; added compressed Pac-Man geometry',r['pacman']['added_compressed_geometry_bytes'],flush=True)

if __name__=='__main__':main()
