"""Generate nine source-defined mazes and eighteen presentations without ROM inputs.

Native streams are commented-source derivatives in asm/maze-sources.json; user
hybrids are exact tile grids in asm/hybrid-mazes.json. No CPU/graphics ROM files
are inputs. --write updates reviewed generated assembly/data blocks only.
"""
from pathlib import Path
import argparse,collections,hashlib,json,re,struct,zlib
ROOT=Path(__file__).resolve().parents[1]
ASM=ROOT/'src/mspac-is-back/asm'
ALIASES={0xf6:0xe6,0xf7:0xe7,0xf8:0xea,0xf9:0xeb}
NEW_GLYPHS=(0xc8,0xc9,0xca,0xcb,0xcc,0xcd,0xf6,0xf7,0xf8,0xf9)
KEYS=(0x74,0x99,0xb5,0x1c,0x78,0xf8,0x00,0xdf)

def address(x,y):return (29-x)*32+y+1

def decode_walls(stream):
    v=[0x40]*1024;pos=0;it=iter(stream)
    for code in it:
        if not code:break
        if code<0x80:pos+=code-1;code=next(it)
        pos+=1;assert 0x40<=pos<0x200
        v[pos]=code;v[0x3e0+2*(pos&31)-pos]=code^1
    return v

def occupancy(code):return 0 if code>=0xfc else 1 if code>=0xc0 else 2

def pattern(v,x,y):
    return tuple(occupancy(v[address(xx,yy)]) if 0<=xx<28 and 0<=yy<31 else 0
                 for yy in range(y-1,y+2)for xx in range(x-1,x+2))

def neighbors(p,walk,wrap=False):
    x,y=p
    for dx,dy in ((0,-1),(1,0),(0,1),(-1,0)):
        xx,yy=x+dx,y+dy
        if wrap and (xx<0 or xx>=28):xx%=28
        if (xx,yy)in walk:yield(xx,yy)

def graph(tiles):
    walk={(x,y)for y,row in enumerate(tiles)for x,c in enumerate(row)if c in ' .o'}
    seen=set();queue=[next(iter(walk))]
    while queue:
        p=queue.pop()
        if p in seen:continue
        seen.add(p);queue.extend(q for q in neighbors(p,walk,True)if q not in seen)
    return dict(walkable_tiles=len(walk),unreachable_tiles=len(walk-seen),
                dead_ends=sum(len(list(neighbors(p,walk,True)))<2 for p in walk),
                open_2x2=sum(all((x+dx,y+dy)in walk for dx,dy in ((0,0),(1,0),(0,1),(1,1)))for y in range(30)for x in range(27)),
                pellets=sum(row.count('.')for row in tiles),energizers=sum(row.count('o')for row in tiles),
                tunnel_rows=[y for y,row in enumerate(tiles)if row[0]in ' .o'and row[-1]in ' .o'])

def path_between(start,end,walk,before=None,after=None):
    """Shortest corridor route with continuous entry/exit headings.

    A tile alone is not a search state: reaching it from the wrong side can
    force a U-turn when the original house circuit takes over. Retain the
    previous tile, prohibit immediate retracing, and check the outgoing join.
    This runs offline; shipped ROMs still use the native packed fruit scripts.
    """
    initial=(before,start);parents={initial:None};queue=collections.deque([initial])
    while queue:
        state=queue.popleft();previous,p=state
        if p==end and previous!=after:break
        for q in neighbors(p,walk):
            next_state=(p,q)
            if q!=previous and next_state not in parents:
                parents[next_state]=state;queue.append(next_state)
    else:raise ValueError('No continuous fruit route: '+str((before,start,end,after)))
    result=[]
    while state is not None:result.append(state[1]);state=parents[state]
    return list(reversed(result))

def fruit_record(path,position=0):
    directions={(0,-1):0,(1,0):1,(-1,0):2,(0,1):3}
    commands=[directions[b[0]-a[0],b[1]-a[1]]for a,b in zip(path,path[1:])]
    assert 0<len(commands)<128
    packed=bytearray((len(commands)+3)//4)
    for i,v in enumerate(reversed(commands)):packed[i//4]|=v<<((i%4)*2)
    return dict(script=packed.hex(),count=len(commands),position=position,path=path)

def route_via(start,end,walk,waypoints,before=None,after=None):
    """Connect authored destinations while retaining the heading at EVERY join.

    The whole route is a tour, not a shortest path to the house. Only the
    individual connecting legs use the corridor search above. Destination
    tiles live in variation source so route character is deliberate/reviewable.
    """
    result=[start]
    for i,goal in enumerate([*waypoints,end]):
        goal=tuple(goal)
        assert goal in walk,('Fruit waypoint is not a corridor',goal)
        result+=path_between(result[-1],goal,walk,
                             before=result[-2]if len(result)>1 else before,
                             after=after if i==len(waypoints)else None)[1:]
    return result

def pack_script_fragments(scripts):
    """Losslessly overlap whole bytes; native pointers/counts need no decoder.

    Deterministic greedy suffix/prefix merging also permits contained scripts.
    Each result stays in one reviewed pool. The descriptor still selects an
    exact byte span and native reverse-order two-bit direction count.
    """
    parts=[]
    for data in sorted(set(scripts),key=lambda s:(-len(s),s)):
        if not any(data in part for part in parts):parts.append(data)
    while True:
        best=None
        for i,a in enumerate(parts):
            for j,b in enumerate(parts):
                if i==j:continue
                overlap=next((n for n in range(min(len(a),len(b)),0,-1)if a[-n:]==b[:n]),0)
                if overlap and(best is None or overlap>best[0]):best=overlap,i,j
        if best is None:break
        overlap,i,j=best;joined=parts[i]+parts[j][overlap:]
        parts=[part for k,part in enumerate(parts)if k not in(i,j)]+[joined]
    assert all(any(data in part for part in parts)for data in scripts)
    return sorted(parts,key=lambda s:(-len(s),s))

def new_routes(tiles,entrance_waypoints=None):
    walk={(x,y)for y,row in enumerate(tiles)for x,c in enumerate(row)if c in ' .o'}
    tunnels=graph(tiles)['tunnel_rows'];assert 1<=len(tunnels)<=2
    endpoints=[(28,tunnels[-1]),(-1,tunnels[-1]),(-1,tunnels[0]),(28,tunnels[0])]
    entry=[];exit=[]
    entrance_waypoints=entrance_waypoints or[[]for _ in endpoints]
    assert len(entrance_waypoints)==4
    for (x,y),waypoints in zip(endpoints,entrance_waypoints):
        edge=(0 if x<0 else 27,y)
        p=[(x,y)]+route_via(edge,(15,17),walk,waypoints,before=(x,y),after=(14,17))
        position=((236-8*x)&255)<<8|((8*y+12)&255)
        record=fruit_record(p,position)
        if waypoints:record['waypoints']=waypoints
        entry.append(record)
        exit.append(fruit_record(path_between((16,17),edge,walk,before=(17,17),after=(x,y))+[(x,y)]))
    # The unchanged 8808 house circuit must remain in real corridors.
    x,y=15,17;house=[(x,y)]
    for d in [2]*6+[0]*6+[1]*9+[3]*6+[2]*2:
        assert(x,y)in walk,(x,y)
        dx,dy=((0,-1),(1,0),(-1,0),(0,1))[d];x+=dx;y+=dy;house.append((x,y))
    assert(x,y)==(16,17)and(x,y)in walk
    # Entrance and exit choices are independent. Validate all16 complete
    # routes, including both joins; no source-grid wall or immediate U-turn.
    for incoming in entry:
        for outgoing in exit:
            route=incoming['path']+house[1:]+outgoing['path'][1:]
            assert all(p in walk for p in route[1:-1]),route
            assert all(abs(a[0]-b[0])+abs(a[1]-b[1])==1 for a,b in zip(route,route[1:])),route
            assert all(a!=c for a,c in zip(route,route[2:])),route
    return entry,exit


def pack_fruit_scripts(records):
    """Share native script bytes, including bits the count never executes.

    The mover reads two-bit commands backwards, from count-1 to zero. Only
    the low 2*(count%4) bits of a partial final byte are meaningful. Matching
    those bits permits more byte-aligned sharing without changing pointers,
    counts, directions, positions, or the runtime decoder. No byte outside a
    script's original length is fetched. Native source descriptions stay exact.
    """
    def compatible(a,b):
        return all(not((av^bv)&am&bm)for(av,am),(bv,bm)in zip(a,b))
    def combine(a,b):
        return tuple(((av&am)|(bv&bm),am|bm)for(av,am),(bv,bm)in zip(a,b))
    scripts=[]
    for maze in records:
        for label in ('entrances','exits'):
            for record in maze[label]:
                raw=bytes.fromhex(record['script'])
                assert len(raw)==(record['count']+3)//4
                masks=[255]*len(raw)
                if record['count']%4:masks[-1]=(1<<(2*(record['count']%4)))-1
                scripts.append((record,tuple(zip(raw,masks))))
    def absorb(parts):
        result=[]
        for script in sorted(parts,key=lambda s:(-len(s),s)):
            for i,part in enumerate(result):
                offset=next((k for k in range(len(part)-len(script)+1)
                             if compatible(part[k:k+len(script)],script)),None)
                if offset is not None:
                    result[i]=part[:offset]+combine(part[offset:offset+len(script)],script)+part[offset+len(script):]
                    break
            else:result.append(script)
        return result
    parts=absorb(sorted(set(script for _,script in scripts)))
    while True:
        best=None
        for i,a in enumerate(parts):
            for j,b in enumerate(parts):
                if i==j:continue
                overlap=next((n for n in range(min(len(a),len(b)),0,-1)
                              if compatible(a[-n:],b[:n])),0)
                if overlap and(best is None or overlap>best[0]):best=overlap,i,j
        if best is None:break
        overlap,i,j=best
        joined=parts[i][:-overlap]+combine(parts[i][-overlap:],parts[j][:overlap])+parts[j][overlap:]
        parts=absorb([part for k,part in enumerate(parts)if k not in(i,j)]+[joined])
    packed=sorted((bytes(v for v,mask in part)for part in parts),key=lambda s:(-len(s),s))
    for record,script in scripts:
        for part in packed:
            offset=next((k for k in range(len(part)-len(script)+1)
                         if all(not((part[k+n]^v)&mask)for n,(v,mask)in enumerate(script))),None)
            if offset is not None:
                record['script']=part[offset:offset+len(script)].hex()
                break
        else:raise AssertionError('Packed fruit directions were lost')
    return packed

def encode_walls(v):
    out=[];last=0
    for p in range(0x40,0x200):
        if v[p]>=0xc0:
            if p-last>1:assert p-last<=0x40;out.append(p-last)
            out.append(v[p]);last=p
    return bytes(out+[0])

def pack_dots(values,common):
    bits=''.join(format(common.index(v),'03b')if v in common else'111'+format(v,'08b')for v in values)
    data=int(bits+'0'*((-len(bits))%8),2).to_bytes((len(bits)+7)//8,'big')
    bitstr=''.join(format(v,'08b')for v in data);decoded=[];p=0
    while len(decoded)<240:
        v=int(bitstr[p:p+3],2);p+=3
        if v==7:v=int(bitstr[p:p+8],2);p+=8
        else:v=common[v]
        decoded.append(v)
    assert bytes(decoded)==values
    return data+b'\0' # Window decoder may read the next byte at a final token.

def compress_walls(streams):
    original=list(streams);dictionary={};depth={v:0 for s in streams for v in s}
    for token in range(0x41,0x80):
        assert all(token not in s for s in original)
        counts=collections.Counter(pair for s in streams for i in range(len(s)-1)
                 if 0 not in(pair:=s[i:i+2])and max(depth[v]for v in pair)<3)
        pair,n=counts.most_common(1)[0]
        if n<=2:break
        dictionary[token]=pair;depth[token]=1+max(depth[v]for v in pair)
        streams=[s.replace(pair,bytes([token]))for s in streams]
    def expand(v):return b''.join(expand(b)for b in dictionary[v])if v in dictionary else bytes([v])
    assert all(b''.join(expand(v)for v in packed)==raw for packed,raw in zip(streams,original))
    return streams,b''.join(dictionary.values()),max(depth.values())

def glyph_rows():
    # Mixture3's one-cell joins need the original two-pixel outline only.
    # Filled eight-pixel bodies encroach on upright16px actors in adjacent
    # corridors. Keep the same tile codes, paths, collision mask and rotations.
    def shape(dirs):
        return tuple(tuple(3 if ((('N'in dirs and y<=4)or('S'in dirs and y>=3))and x in (3,4))or
                        ((('W'in dirs and x<=4)or('E'in dirs and x>=3))and y in (3,4)) else 0 for x in range(8))for y in range(8))
    kinds=['S','N','NS','EW','NE','NW','SE','SW','W','E']
    return dict(zip(NEW_GLYPHS,map(shape,kinds)))

def glyph_bytes(rows):
    out=bytearray(16)
    for y in range(8):
        for x in range(8):
            n=(7-x)*8+(64,65,66,67,0,1,2,3)[y];pen=rows[y][x]
            for shift,b in ((0,pen>>1),(4,pen&1)):
                if b:out[(n+shift)//8]|=1<<(7-(n+shift)%8)
    return bytes(out)

def generate(asm=None):
    asm=Path(asm)if asm is not None else ASM
    sources=json.loads((asm/'maze-sources.json').read_text());user=json.loads((asm/'hybrid-mazes.json').read_text())
    tours=json.loads((asm/'fruit-routes.json').read_text())['mazes']
    assert len(tours)==len(user['mazes'])==4
    native=sources['mazes'];grids=[decode_walls(bytes.fromhex(m['walls']))for m in native]
    mirror={v:v^1 for v in range(0xc0,0x100)}
    art=glyph_rows()
    for g,pixels in art.items():
        flip=tuple(tuple(reversed(row))for row in pixels)
        mirror[g]=next(k for k,p in art.items()if p==flip)
    patterns=collections.defaultdict(collections.Counter)
    for v in grids[:4]:
        for y in range(31):
            for x in range(28):
                if occupancy(v[address(x,y)])==1:patterns[pattern(v,x,y)][ALIASES.get(v[address(x,y)],v[address(x,y)])]+=1
    records=[]
    for m,v in zip(native,grids):
        m=dict(m);m['video_walls']=[ALIASES.get(c,c)for c in v]
        pos=0;dots=[]
        for d in bytes.fromhex(m['dots']):pos+=d;dots.append(pos)
        m['dot_positions']=sorted(set(dots));m['dot_deltas']=list(bytes.fromhex(m['dots']))
        # Zero trailing entries repeat the last dot, not additional pellets.
        rows=[]
        for y in range(31):
            rows.append(''.join('o'if address(x,y)+0x4000 in m['powers']else'.'if address(x,y)in dots else'|'if v[address(x,y)]>=0xc0 else' 'for x in range(28)))
        m['tiles']=rows;records.append(m)
    original_pac=records.pop()
    thin={'S':0xc8,'N':0xc9,'NS':0xca,'EW':0xcb,'NE':0xcc,'NW':0xcd,'SE':0xf6,'SW':0xf7,'W':0xf8,'E':0xf9}
    for i,m in enumerate(user['mazes']):
        tiles=m['tiles'];assert len(tiles)==31 and all(len(r)==28 for r in tiles)
        stats=graph(tiles)
        for key in ['walkable_tiles','unreachable_tiles','dead_ends','open_2x2','pellets','energizers','tunnel_rows']:
            assert stats[key]==m[key],(i,key,stats[key],m[key])
        assert stats['pellets']<=240 and stats['energizers']==4
        assert stats['unreachable_tiles']==stats['dead_ends']==stats['open_2x2']==0
        originals=[grids[m['top']-1],grids[m['bottom']-1]];v=list(originals[0])
        for y,row in enumerate(tiles):
            for x,c in enumerate(row):
                a=address(x,y);v[a]=originals[y>=m['split_row']][a]
                if c in ' .o':v[a]=0x40
                elif c in '_|'and v[a]<0xc0:v[a]=0xfc if c=='_'else 0xc0
        changes=[]
        for y,row in enumerate(tiles):
            for x,c in enumerate(row):
                if c!='|':continue
                a=address(x,y);key=pattern(v,x,y);old=originals[y>=m['split_row']]
                if key==pattern(old,x,y)and occupancy(old[a])==1:v[a]=ALIASES.get(old[a],old[a]);continue
                candidates=patterns.get(key)
                if candidates:v[a]=candidates.most_common(1)[0][0]
                else:
                    dirs=''.join(d for d,dx,dy in [('N',0,-1),('S',0,1),('E',1,0),('W',-1,0)]if 0<=x+dx<28 and 0<=y+dy<31 and tiles[y+dy][x+dx]=='|')
                    dirs=''.join(sorted(dirs,key='NSEW'.index))
                    normalized=''.join(d for d in 'NSEW'if d in dirs)
                    # Pac-Man top / Ms.2 bottom has a two-cell-thick wall
                    # below an open tunnel. Its top edge stays straight even
                    # where the lower diagonal becomes a corridor: use the
                    # native DE/DF upper outline, not a one-cell T junction.
                    if key in ((2,2,2,1,1,1,2,1,1),(2,2,2,1,1,1,1,1,2)):
                        v[a]=0xde
                    # Ms.4 top / Pac-Man bottom joins a thick upper wall to
                    # the outside of Pac-Man's lower half. Retain native
                    # bottom and vertical outer outlines at that junction.
                    elif normalized=='NEW'and key[:6]==(1,1,1,1,1,1)and key[7]==0:
                        v[a]=0xe4
                    elif key==(1,1,2,1,1,2,0,1,2):v[a]=0xd3
                    elif key==(2,1,1,2,1,1,2,1,0):v[a]=0xd2
                    else:v[a]=thin[normalized]
                changes.append([x,y,v[a]])
        # Outer tunnel mouths need the native curl, not a centered seam cap.
        # Outside '_' cells stay non-walkable, so these visual returns do not
        # alter the supplied path graph or any dot/energizer position.
        if m['bottom']==4:
            x=2 if m['top']==1 else 0
            for xx in range(x):
                v[address(xx,15)]=0xdb;v[address(27-xx,15)]=0xda
            v[address(x,15)]=0xea;v[address(27-x,15)]=0xeb
        # Store the right half and derive the left through the reviewed mirror map.
        for a in range(0x40,0x200):
            if v[a]>=0xc0:v[0x3e0+2*(a&31)-a]=mirror[v[a]]
        positions=sorted(address(x,y)for y,row in enumerate(tiles)for x,c in enumerate(row)if c=='.')
        deltas=[];last=0
        for a in positions:deltas.append(a-last);last=a
        deltas.extend([0]*(240-len(deltas)));assert max(deltas)<256
        assert tours[i]['name']==f'Mixture {i+1}'
        entry,exit=new_routes(tiles,tours[i]['entrance_waypoints'])
        records.append(dict(name=f'Mixture {i+1}',tiles=tiles,video_walls=v,dot_positions=positions,dot_deltas=deltas,
                            completion=stats['pellets']+4,powers=sorted(address(x,y)+0x4000 for y,row in enumerate(tiles)for x,c in enumerate(row)if c=='o'),
                            scatter=native[0]['scatter'],tunnel_mask='00',entrances=entry,exits=exit,seam_tiles=changes,graph=stats))
    original_pac['entrances'],original_pac['exits']=new_routes(original_pac['tiles'])
    records.append(original_pac)
    walls=[encode_walls(m['video_walls'])for m in records]
    packed_walls,pairs,maxdepth=compress_walls(walls)
    common=[v for v,n in collections.Counter(v for m in records for v in m['dot_deltas']).most_common(7)]
    packed_dots=[pack_dots(bytes(m['dot_deltas']),common)for m in records]
    # BDC0-BE4E stays reserved for board-rule helpers; the separate BE4F pool
    # begins AFTER that range and stops before the BE5C helper entry table.
    bins=[dict(start=0x88c1,end=0x93dc),dict(start=0x93f9,end=0x946a),dict(start=0xb9d2,end=0xba4f),dict(start=0xbd00,end=0xbdc0)]
    # 94BD compares the caller's table ADDRESS low byte; it never reads the
    # obsolete four-word table contents. Retire those seven U6 tables only.
    # Keep identifiers/callers, 8808 house circuit, adjacent code and traps.
    # Pre-tour cold-boot/attract/all-board/fruit/service read audit records zero
    # reads of these52 bytes; tests/fruit-table-allocation.lua reproduces it.
    # Tunnel table95DF has TWO words only: preserve live code from95E3.
    bins += [dict(start=p,end=p+8)for p in(0x8800,0x9474,0x9499,0x94b5,0x951c,0x9578)]
    bins.append(dict(start=0x95df,end=0x95e3))
    # The pre-change source-built package has no reads of these spans across
    # cold boot/extended attract, all54 starts/scenes,288 fruit paths and service.
    # 87F8 is only an identifier passed to94BD, like the retired exit words.
    # HIGH BE4F-BE5B is obsolete physical6J Pac-Man text, after the JP atBE4C
    # and before helper ABI BE5C. Enabled LOW3E4F diagnostics are independent
    # U7 and stay intact. See test_fruit_table_allocation.py --distinctive.
    # The final eight bytes of the unused greeting are safely AFTER the
    # 97F0-97F7 decode trap; retain those trap bytes and never allocate them.
    bins += [dict(start=0x87f8,end=0x8800),dict(start=0x97f8,end=0x9800),dict(start=0xbe4f,end=0xbe5c)]
    for b in bins:b['cursor']=b['start'];b['data']=bytearray(b['end']-b['start'])
    # Reserve the24-byte directory, eight18-byte tables and eighteen20-byte
    # fruit descriptor arrays before small
    # objects fragment the pools. Resolve their contents after allocation;
    # never intern placeholders. All tables remain contiguous native words.
    directory=bins[0]['start'];bins[0]['cursor']+=24+8*18+18*20
    objects=[];intern={}
    def alloc(name,data,bitstream=False):
        data=bytes(data)
        if data in intern:return intern[data]
        # Reuse complete byte spans already owned by another object. Small
        # totals and the empty tunnel mask often occur in packed data; each
        # alias stays wholly inside that object's reviewed physical pool.
        if not bitstream:
            for prior,p in intern.items():
                offset=prior.find(data)
                if offset>=0:
                    intern[data]=p+offset
                    return p+offset
        # Fill the smallest usable hole first so short scripts/metadata do
        # not strand space needed by the remaining contiguous pointer tables.
        for b in sorted(bins,key=lambda pool:pool['end']-pool['cursor']):
            if bitstream and b['start']>=0xa000:continue
            if b['cursor']+len(data)<=b['end']:
                p=b['cursor'];b['data'][p-b['start']:p-b['start']+len(data)]=data;b['cursor']+=len(data)
                intern[data]=p
                objects.append(dict(name=name,address=p,size=len(data),data=data.hex()));return p
        raise ValueError('Physical source data pools exhausted: '+name+' '+str(len(data)))
    dot_ptrs=[alloc('packed_dots_'+str(i),s,True)for i,s in enumerate(packed_dots)]
    # Energizer records fill the six eight-byte retired tables exactly, before
    # smaller scripts/metadata could strand bytes in them.
    power_ptrs=[alloc('powers_'+str(i),b''.join(struct.pack('<H',p)for p in m['powers']))for i,m in enumerate(records)]
    pair_ptr=alloc('wall_pairs',pairs);values_ptr=alloc('dot_values',common)
    mirror_ptr=alloc('wall_mirror',[mirror[g]for g in range(0xc0,0x100)])
    wall_ptrs=[alloc('packed_walls_'+str(i),s)for i,s in enumerate(packed_walls)]
    # Largest scripts first expose reusable fragments and avoid extending any
    # physical data pool into the reserved executable islands/board helpers.
    packed_scripts=pack_fruit_scripts(records)
    for i,data in enumerate(packed_scripts):alloc('fruit_script_pack_'+str(i),data)
    tables=[wall_ptrs,[((p-0x8000)*8)&0xffff for p in dot_ptrs],[],[],[],[],[],[]]
    for i,m in enumerate(records):
        tables[2].append(alloc('total_'+str(i),[m['completion']]))
        tables[3].append(power_ptrs[i])
        tables[4].append(alloc('scatter_'+str(i),bytes.fromhex(m['scatter'])))
        for j,label in enumerate(('entrances','exits'),5):
            desc=bytearray()
            for k,rec in enumerate(m[label]):
                p=alloc(f'{label}_script_{i}_{k}',bytes.fromhex(rec['script']))
                desc.extend(struct.pack('<HBH',p,rec['count'],rec['position']))
            offset=24+8*18+(i*2+j-5)*20;p=directory+offset
            bins[0]['data'][offset:offset+20]=desc;tables[j].append(p)
            objects.append(dict(name=label+'_'+str(i),address=p,size=20,data=desc.hex()))
        tables[7].append(alloc('tunnel_'+str(i),bytes.fromhex(m['tunnel_mask'])))
    table_ptrs=[]
    for i,table in enumerate(tables):
        data=b''.join(struct.pack('<H',p)for p in table)
        offset=24+i*18;p=directory+offset
        bins[0]['data'][offset:offset+18]=data;table_ptrs.append(p)
        objects.append(dict(name='geometry_table_'+str(i),address=p,size=18,data=data.hex()))
    directory_data=b''.join(bytes([key])+struct.pack('<H',p)for key,p in zip(KEYS,table_ptrs))
    bins[0]['data'][:24]=directory_data
    objects.append(dict(name='geometry_directory',address=directory,size=24,data=directory_data.hex()))
    stage_layouts=[0,1,2,3,8,4,5,6,7]*2
    rotated=[False]*9+[True]*9
    result=dict(format=1,stages=stage_layouts,rotated=rotated,mazes=records,table_keys=list(KEYS),tables=tables,table_addresses=table_ptrs,
                directory=directory,pair_table=pair_ptr,dot_values=values_ptr,mirror_table=mirror_ptr,max_dictionary_depth=maxdepth,
                wall_bytes=sum(map(len,packed_walls))+len(pairs),dot_bytes=sum(map(len,packed_dots))+7,
                fruit_bytes=sum(map(len,packed_scripts)),
                allocations=objects,bins=[{k:v for k,v in b.items()if k!='data'}for b in bins])
    return result,bins,art

def wall_pixels(raw):
    def bit(n):return(raw[n//8]>>(7-n%8))&1
    return tuple(tuple(2*bit((7-x)*8+(64,65,66,67,0,1,2,3)[y])+bit((7-x)*8+(64,65,66,67,0,1,2,3)[y]+4)for x in range(8))for y in range(8))

def rotated_art(art,asm=None):
    asm=Path(asm)if asm is not None else ASM
    source=json.loads((asm/'graphics/hybrid-wall-source.json').read_text())
    pixels={int(g,16):wall_pixels(bytes.fromhex(data))for g,data in source['glyphs'].items()}
    pixels.update(art)
    rotation=[]
    for g in range(0xc0,0x100):
        target=tuple(tuple(reversed(row))for row in reversed(pixels[g]))
        choices=[k for k,p in pixels.items()if p==target]
        assert choices,hex(g)
        old=source['rotation'][g-0xc0]
        rotation.append(old if old in choices else min(choices))
    return rotation

def marked(start,body):
    return f'; BEGIN GENERATED HYBRID {start:04X}\n'+body+f'; END GENERATED HYBRID {start:04X}\n'

def generated_sections(result,bins,art,asm=None):
    asm=Path(asm)if asm is not None else ASM
    sections={}
    for b in bins:
        physical=b['start']-0x8000 if b['start']>=0xb000 else b['start']
        constants=f"HYBRID_DIRECTORY EQU ${result['directory']:04X}\n" if physical==0x88c1 else ''
        sections[physical]=marked(physical,constants+db(b['data']))
    constants=(f"HYBRID_PAIR_TABLE EQU ${result['pair_table']:04X}\n"
               f"HYBRID_DOT_VALUES EQU ${result['dot_values']:04X}\n"
               f"HYBRID_MIRROR_TABLE EQU ${result['mirror_table']:04X}\n")
    body=constants+(asm/'hybrid-engine.asm').read_text()
    # The variation reserves the former trailing padding for its clearing bonus.
    end=0x38bb if json.loads((asm/'manifest.json').read_text()).get('clearing_bonus') else 0x390a
    body+=f'    ASSERT $ <= ${end:04X}\n    DS ${end:04X}-$,$00\n'
    sections[0x37cb]=marked(0x37cb,body)
    sections[0x2fba]=marked(0x2fba,db(bytes(result['rotation_table'])))
    return sections

def emit(result,bins,art,write,asm=None,root=None,check_tests=True):
    asm=Path(asm)if asm is not None else ASM
    root=Path(root)if root is not None else ROOT
    result['rotation_table']=rotated_art(art,asm)
    for start,body in generated_sections(result,bins,art,asm).items():
        chip='u5'if start==0x87f8 else'u6'if start>=0x8800 else'pacman_6h'if start==0x2fba else'pacman_6j'
        path=asm/'chips'/(chip+'.asm');text=path.read_text()
        pattern=rf'; BEGIN GENERATED HYBRID {start:04X}\n.*?; END GENERATED HYBRID {start:04X}\n'
        assert re.search(pattern,text,re.S),'Missing reviewed generation block '+hex(start)
        new=re.sub(pattern,lambda _:body,text,flags=re.S)
        if write:path.write_text(new)
        else:assert new==text,'Stale generated source '+str(path)
    for name,codes,start in [('hybrid-walls-a',range(0xc8,0xce),0xc80),('hybrid-walls-b',range(0xf6,0xfa),0xf60)]:
        text=f'; New hybrid join tiles; native aliases are remapped before allocation.\n    ORG ${start:04X}\n'+db(b''.join(glyph_bytes(art[g])for g in codes))
        path=asm/'graphics'/(name+'.asm')
        if write:path.write_text(text)
        else:assert path.read_text()==text,'Stale seam artwork'
    if check_tests:
        fixture=root/'tests/hybrid-maze-support.lua';fixture_text=test_support(result)
        if write:fixture.write_text(fixture_text)
        else:assert fixture.read_text()==fixture_text,'Stale test-only maze fixtures'
    dest=asm/'hybrid-generated.json';text=json.dumps(result,indent=2)+'\n'
    if write:dest.write_text(text)
    else:assert dest.read_text()==text,'Stale generated maze metadata'

def db(data):
    return '\n'.join('    DB '+','.join(f'${v:02X}'for v in data[i:i+16])for i in range(0,len(data),16))+'\n'

def test_support(result):
    text='-- Generated addresses and source tile expectations; no runtime game dependency.\nlocal M={}\n'
    for name,values in [('order',[i+1 for i in result['stages']]),('orientation',result['rotated']),('keys',[0x9474,0x9499,0x94b5,0x951c,0x9578,0x87f8,0x8800,0x95df]),('table_addresses',result['table_addresses']),('totals',[m['completion']for m in result['mazes']]),('rotation',result['rotation_table'])]:
        text+='M.'+name+'={'+','.join('true'if v is True else'false'if v is False else str(v)for v in values)+'}\n'
    text+='M.tables={'+','.join('{'+','.join(str(v)for v in t)+'}'for t in result['tables'])+'}\n'
    text+='function M.layout(n)return M.order[n%18+1]end\nfunction M.rotated(n)return M.orientation[n%18+1]end\nfunction M.power_pointer(n)return M.tables[4][M.layout(n)]end\nM.images={}\nM.tiles={}\nM.entrance_waypoints={}\n'
    for i,m in enumerate(result['mazes'],1):
        v=m['video_walls'].copy()
        for a in m['dot_positions']:v[a]=0x10
        for a in m['powers']:v[a-0x4000]=0x14
        text+=f'M.images[{i}]=("'+bytes(v).hex()+' "):gsub("%x%x",function(v)return string.char(tonumber(v,16))end):sub(1,1024)\n'
        text+=f'M.tiles[{i}]={{'+','.join(json.dumps(row)for row in m['tiles'])+'}\n'
        text+=f'M.entrance_waypoints[{i}]={{'+','.join('{'+','.join('{'+str(x)+','+str(y)+'}'for x,y in rec.get('waypoints',[]))+'}'for rec in m['entrances'])+'}\n'
    return text+'return M\n'

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--write',action='store_true');args=parser.parse_args()
    result,bins,art=generate()
    emit(result,bins,art,args.write)
    print('Nine geometries:',result['wall_bytes'],'wall bytes;',result['dot_bytes'],'dot bytes; data pools',[(hex(b['start']),b['cursor']-b['start'],b['end']-b['start'])for b in bins])

if __name__=='__main__':main()
