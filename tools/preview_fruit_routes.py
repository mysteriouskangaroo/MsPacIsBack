"""Render source-defined mashup fruit tours as a standalone SVG; no ROM inputs."""
import argparse
from pathlib import Path
import generate_hybrid_mazes as hybrid

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path,default=hybrid.ROOT/'src/mspac-is-back/build/scenic-fruit-routes.svg')
    args=parser.parse_args();result,_,_=hybrid.generate()
    cell=9;panel_w=290;panel_h=340
    svg=['<svg xmlns="http://www.w3.org/2000/svg" width="1160" height="1420" viewBox="0 0 1160 1420">',
         '<rect width="1160" height="1420" fill="#10151e"/>',
         '<style>text{font-family:Arial,sans-serif;fill:#ecf2fa} .wall{fill:#303c50} .tour{fill:none;stroke:#5af0a5;stroke-width:2.2} .house{fill:none;stroke:#ffd36b;stroke-width:1.6} .exit{fill:none;stroke:#70b8ff;stroke-width:1.6;stroke-dasharray:3 2}</style>',
         '<text x="20" y="28" font-size="20">Mashup fruit routes: four entrance choices per maze</text>',
         '<text x="20" y="50" font-size="13">Green: entrance tour · Gold: native house circuit · Blue: example independently chosen exit · Circle: required waypoint</text>']
    house=[(15,17)];deltas=((0,-1),(1,0),(-1,0),(0,1))
    for d in [2]*6+[0]*6+[1]*9+[3]*6+[2]*2:
        x,y=house[-1];dx,dy=deltas[d];house.append((x+dx,y+dy))
    def line(path,kind):
        return '<polyline class="'+kind+'" points="'+' '.join(f'{(x+1)*cell},{y*cell}'for x,y in path)+'"/>'
    for mi,maze in enumerate(result['mazes'][4:8]):
        for choice,incoming in enumerate(maze['entrances']):
            svg.append(f'<g transform="translate({choice*panel_w+8},{mi*panel_h+65})">')
            svg.append(f'<text x="8" y="16" font-size="14">Level {mi+6} · Entrance {choice} · {incoming["count"]} steps</text><g transform="translate(4,32)">')
            for y,row in enumerate(maze['tiles']):
                for x,c in enumerate(row):
                    if c not in ' .o':svg.append(f'<rect class="wall" x="{(x+1)*cell-3.6}" y="{y*cell-3.6}" width="7.2" height="7.2"/>')
            svg += [line(maze['exits'][(choice+1)%4]['path'],'exit'),line(house,'house'),line(incoming['path'],'tour')]
            for x,y in incoming['waypoints']:svg.append(f'<circle cx="{(x+1)*cell}" cy="{y*cell}" r="4" fill="#10151e" stroke="#5af0a5" stroke-width="2"/>')
            svg.append('</g></g>')
    svg.append('</svg>');args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text('\n'.join(svg)+'\n',encoding='utf-8');print(args.output)
if __name__=='__main__':main()
