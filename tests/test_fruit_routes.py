"""Source-only fruit-route continuity and packed-script allocation checks."""
import importlib.util
import json
from pathlib import Path
import struct
import unittest

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('hybrid_routes',ROOT/'tools/generate_hybrid_mazes.py')
hybrid=importlib.util.module_from_spec(spec);spec.loader.exec_module(hybrid)
DELTAS=((0,-1),(1,0),(-1,0),(0,1))

def walk_script(raw,count,start):
    path=[tuple(start)]
    for remaining in range(count-1,-1,-1):
        direction=(raw[remaining//4]>>(2*(remaining%4)))&3
        x,y=path[-1];dx,dy=DELTAS[direction];path.append((x+dx,y+dy))
    return path

class FruitRouteTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.result,cls.bins,_=hybrid.generate()

    def rom_bytes(self,address,count):
        spans=[b for b in self.bins if b['start']<=address and address+count<=b['cursor']]
        self.assertEqual(len(spans),1,'script must stay within one reviewed data pool')
        b=spans[0];offset=address-b['start']
        return bytes(b['data'][offset:offset+count])

    def test_every_complete_generated_route_stays_in_corridors_without_retracing(self):
        # Decode the ORIGINAL common29-step house script, independently of
        # the generator's path assertions and search implementation.
        house=walk_script(bytes.fromhex('faff55550180aa02'),29,(15,17))
        self.assertEqual(house[-1],(16,17))
        for maze in self.result['mazes'][4:]:
            walk={(x,y)for y,row in enumerate(maze['tiles'])for x,c in enumerate(row)if c in ' .o'}
            for incoming in maze['entrances']:
                for outgoing in maze['exits']:
                    with self.subTest(maze=maze['name'],entry=incoming['path'][0],exit=outgoing['path'][-1]):
                        path=incoming['path']+house[1:]+outgoing['path'][1:]
                        self.assertTrue(all(tuple(p)in walk for p in path[1:-1]))
                        self.assertTrue(all(abs(a[0]-b[0])+abs(a[1]-b[1])==1 for a,b in zip(path,path[1:])))
                        self.assertTrue(all(tuple(a)!=tuple(c)for a,c in zip(path,path[2:])))

    def test_packed_scripts_and_shared_fragments_decode_to_the_actual_routes(self):
        for i,maze in enumerate(self.result['mazes']):
            for table,label in ((5,'entrances'),(6,'exits')):
                descriptor=self.rom_bytes(self.result['tables'][table][i],20)
                for choice,record in enumerate(maze[label]):
                    with self.subTest(maze=maze['name'],phase=label,choice=choice):
                        address,count,position=struct.unpack_from('<HBH',descriptor,choice*5)
                        self.assertEqual((count,position),(record['count'],record['position']))
                        raw=self.rom_bytes(address,(count+3)//4)
                        self.assertEqual(raw,bytes.fromhex(record['script']))
                        self.assertLess(count,128)
                        if 'path'in record:
                            self.assertEqual(walk_script(raw,count,record['path'][0]),[tuple(p)for p in record['path']])

    def test_original_four_maze_directions_counts_and_positions_are_preserved(self):
        original=json.loads((hybrid.ASM/'maze-sources.json').read_text())['mazes']
        for before,after in zip(original[:4],self.result['mazes'][:4]):
            for label in ('entrances','exits'):
                for old,new in zip(before[label],after[label]):
                    self.assertEqual((old['count'],old['position']),(new['count'],new['position']))
                    self.assertEqual(walk_script(bytes.fromhex(old['script']),old['count'],(0,0)),
                                     walk_script(bytes.fromhex(new['script']),new['count'],(0,0)))

    def test_shared_padding_bits_never_change_executed_commands(self):
        records=[{'entrances':[dict(script='ff',count=n,position=0)for n in range(1,5)],
                  'exits':[dict(script='55ff',count=n,position=0)for n in range(5,9)]}]
        before=[(r['script'],r['count'])for label in ('entrances','exits')for r in records[0][label]]
        hybrid.pack_fruit_scripts(records)
        after=[r for label in ('entrances','exits')for r in records[0][label]]
        for(old,count),new in zip(before,after):
            self.assertEqual(walk_script(bytes.fromhex(old),count,(0,0)),
                             walk_script(bytes.fromhex(new['script']),count,(0,0)))

    def test_mashup_entrances_visit_authored_outer_lanes_instead_of_a_direct_route(self):
        tours=json.loads((hybrid.ASM/'fruit-routes.json').read_text())['mazes']
        for maze,tour in zip(self.result['mazes'][4:8],tours):
            walk={(x,y)for y,row in enumerate(maze['tiles'])for x,c in enumerate(row)if c in ' .o'}
            for choice,(incoming,points)in enumerate(zip(maze['entrances'],tour['entrance_waypoints'])):
                with self.subTest(maze=maze['name'],entry=choice):
                    path=[tuple(p)for p in incoming['path']]
                    self.assertTrue(points)
                    self.assertEqual(incoming['waypoints'],points)
                    self.assertTrue(all(tuple(p)in path for p in points))
                    direct=hybrid.path_between(path[1],path[-1],walk,before=path[0],after=(14,17))
                    self.assertGreaterEqual(incoming['count']-len(direct),8)
                    self.assertTrue(any(y>=26 for x,y in path)if choice<2 else any(y<=4 for x,y in path))

    def test_reclaimed_words_stop_before_live_code_and_native_house_script(self):
        reclaimed=[(b['start'],b['end'])for b in self.bins if b['start']in(0x8800,0x9474,0x9499,0x94b5,0x951c,0x9578,0x95df)]
        self.assertEqual(reclaimed,[(0x8800,0x8808),(0x9474,0x947c),(0x9499,0x94a1),(0x94b5,0x94bd),(0x951c,0x9524),(0x9578,0x9580),(0x95df,0x95e3)])
        self.assertTrue(all(b['cursor']<=b['end']for b in self.bins))

    def test_missing_forward_route_is_rejected_instead_of_using_a_u_turn(self):
        walk={(0,0),(1,0),(2,0)}
        with self.assertRaisesRegex(ValueError,'No continuous fruit route'):
            hybrid.path_between((0,0),(2,0),walk,before=(-1,0),after=(1,0))

if __name__=='__main__':unittest.main()
