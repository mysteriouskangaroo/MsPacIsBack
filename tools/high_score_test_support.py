"""Exact source-derived HSS delta for regressions predating the new feature."""
import functools, json, tempfile
from pathlib import Path
import project, high_scores

@functools.lru_cache(maxsize=1)
def _offsets():
    asm=project.ROOT/'src/mspac-is-back/asm'
    if not json.loads((asm/'manifest.json').read_text()).get('high_scores'):return {}
    with tempfile.TemporaryDirectory(prefix='mspac-hss-scope-')as temporary:
        values,_,_=high_scores.assemble(asm,Path(temporary),project.resolve(project.config()['assembler']))
    result={name:set(patch)for name,patch in high_scores.physical(values).items()}
    for name in ('pacman.6e','pacman.6f','pacman.6h'):result.setdefault(name,set()).update((0xffe,0xfff))
    return result

def high_score_offsets(name):return set(_offsets().get(name,()))
