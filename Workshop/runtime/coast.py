"""Build the two coasts in Aseprite. Verify every tagged frame after re-opening the native files."""
from pathlib import Path
from subprocess import run
import os
from PIL import Image

here = Path(__file__).resolve().parent
out = here / 'v012'
exe = os.environ.get('ASEPRITE', 'D:/aseprite/Aseprite.v1.3.rc4/aseprite.exe')
for sub in ['Aseprite/World', 'Aseprite/UI', 'PNG/World', 'PNG/UI', 'Sheets', 'tmp']:
    (out / sub).mkdir(parents=True, exist_ok=True)
run([exe, '-b', '--script', str(here / 'coast.lua')], cwd=here.parents[1], check=True, timeout=150)
docs = sorted((out / 'Aseprite').rglob('*.aseprite'))
assert {p.stem for p in docs} == {'Outer_Sea', 'Amber_Fields', 'Shore_Find', 'Tide_Cleft',
                                  'Harbour_Light', 'Sea_Grass', 'Highwater_Chart', 'Chart_Marks'}
for p in docs:
    dest = out / 'Sheets' / p.stem
    cols = (out / 'tmp' / (p.stem + '.csv')).read_text().split()[2]
    run([exe, '-b', '--list-tags', '--list-slices', '--list-layers', str(p), '--sheet-type', 'rows',
         '--sheet-columns', cols, '--format', 'json-array', '--data', dest.with_suffix('.json').name,
         '--sheet', dest.with_suffix('.png').name], cwd=out / 'Sheets', check=True, timeout=45)
    with Image.open(dest.with_suffix('.png')) as actual, Image.open(out / 'tmp' / (p.stem + '.png')) as expected:
        assert actual.size == expected.size and actual.convert('RGBA').tobytes() == expected.convert('RGBA').tobytes()
    print(p.stem, 'round-trip OK')
