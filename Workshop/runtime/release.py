"""Package local Windows export and project sources without player data or editor caches."""
import hashlib, zipfile, re
from urllib.parse import unquote
from pathlib import Path
root=Path(__file__).resolve().parents[2]
output=root/'Builds'
name='Tidewatch_0.1.1'
def pack(suffix, base, files):
    path=output/f'{name}_{suffix}.zip'
    table={}
    with zipfile.ZipFile(path,'w',zipfile.ZIP_DEFLATED,compresslevel=5) as z:
        for p in sorted(files):
            if not p.is_file():continue
            leaf=p.relative_to(base)
            if {'.godot','.git','__pycache__','paused','tmp','test','masters'} & set(leaf.parts):continue
            if leaf.name.startswith('.') and p.suffix in {'.tmp','.import'}:continue
            member=leaf.as_posix()
            assert member not in table
            z.write(p,member)
            table[member]=p
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        assert all(z.read(k)==p.read_bytes() for k,p in table.items())
        if suffix=='Windows':
            dest=output/'QA/portable'
            for fname in table:
                z.extract(fname,dest)
        if suffix=='Source':
            for ref in re.findall('(?:href|src)="([^"]+)"',z.read('Docs/index.html').decode('utf8')):
                if ref.startswith('#'):continue
                target=(base/'Docs'/unquote(ref)).resolve().relative_to(base).as_posix()
                assert target in table or any(k.startswith(target+"/") for k in table),target
            assert sum(x.endswith('.aseprite') for x in table)==145
    print(path.name,len(table),'files',round(path.stat().st_size/1048576,2),'MiB')
    return path
win=output/'Windows'
app=pack('Windows',win,[win/p for p in ['Tidewatch.exe','Tidewatch.pck','开始游戏.txt','Godot-LICENSE.txt']])
src=[root/p for p in ['README.md','.gitignore','.gitattributes','Workshop/dawn/base.lua','Workshop/dawn/brush_mounts.lua','Workshop/structures.lua','Workshop/core.lua','Workshop/README.md','Builds/Windows/开始游戏.txt','Builds/Windows/Godot-LICENSE.txt']]
for folder in ['Game','Docs','Tidewatch','FirstNight','Workshop/runtime','Planning','AudioSource']:
    src.extend((root/folder).rglob('*'))
project=pack('Source',root,src)
paths=[app,project,win/'Tidewatch.exe',win/'Tidewatch.pck',output/f'{name}_Coins.mp4',output/'Tidewatch_Three_Nights.mp4',*sorted(output.glob('Tidewatch_0.1.0_*.zip'))]
(output/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest()+'  '+p.relative_to(output).as_posix()+'\n' for p in paths if p.exists()),encoding='utf8')
