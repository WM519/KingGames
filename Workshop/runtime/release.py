"""Create versioned ZIPs from a locally verified Windows build. No publishing or VCS operations."""
import argparse
import csv
import hashlib
import json
import re
import zipfile
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[2]
QA = (ROOT / 'Builds/QA').resolve()
WINDOWS = {'Tidewatch.exe', 'Tidewatch.pck', '开始游戏.txt', 'Godot-LICENSE.txt'}
CODE_ROOTS = ('Game', 'Docs', 'Tidewatch', 'FirstNight', 'Planning', 'AudioSource', 'Workshop')
SKIP = {'.godot', '.git', '__pycache__', 'paused', 'tmp', 'test', 'logs', 'backups', 'settings', 'profiles', 'kingdom'}
ALLOWED = set('.png .import .json .aseprite .wav .lua .py .gd .uid .md .ogg .csv .html .cjs .gpl .godot .cfg .js .ps1 .gif .tres .tscn .txt .gdshader .xlsx'.split())


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def sources(win):
    table = {name: ROOT/name for name in ['README.md', '.gitignore', '.gitattributes']}
    for folder in CODE_ROOTS:
        for file in (ROOT/folder).rglob('*'):
            member = file.relative_to(ROOT)
            if SKIP.intersection(member.parts) or not file.is_file() or file.is_symlink():
                continue
            if file.name.startswith('.') or file.name == 'export_credentials.cfg' or file.suffix not in ALLOWED:
                continue
            if not file.resolve().is_relative_to(ROOT/folder):
                raise RuntimeError(f'Unexpected source path: {file}')
            table[member.as_posix()] = file
    for filename in WINDOWS:
        if filename.endswith('.txt'):
            table['Builds/Windows/'+filename] = win/filename
    return table


def verify_sources(archive):
    names = set(archive.namelist())
    for ref in re.findall('(?:href|src)="([^"]+)"', archive.read('Docs/index.html').decode('utf8')):
        if ref.startswith('#'):
            continue
        target = (ROOT/'Docs'/unquote(ref)).resolve().relative_to(ROOT).as_posix()
        if target not in names and not any(k.startswith(target+'/') for k in names):
            raise ValueError(f'Broken offline manual link: {target}')
    ledger = csv.DictReader(archive.read('Docs/美术资源清单.csv').decode('utf-8-sig').splitlines())
    files = {k for k in names if k.endswith('.aseprite')}
    for row in ledger:
        key = row['原稿']
        files.remove(key)
        if hashlib.sha256(archive.read(key)).hexdigest() != row['原稿 SHA256']:
            raise ValueError(f'Changed original: {key}')
    if files:
        raise ValueError(f'Uncatalogued art: {files}')
    for catalog in ['music', 'sfx']:
        rows = csv.DictReader(archive.read(f'AudioSource/{catalog}.csv').decode('utf-8-sig').splitlines())
        for row in rows:
            key = 'Game/audio/' + row['file'].replace('\\', '/')
            if key not in names or key+'.import' not in names:
                raise ValueError(f'Missing sound or import settings: {key}')
    if 'Game/project.godot' not in names:
        raise ValueError('Missing Godot project')


def pack(path, table, project=False):
    with zipfile.ZipFile(path, 'w', zipfile.ZIP_DEFLATED, compresslevel=5) as archive:
        for key, file in sorted(table.items()):
            archive.write(file, key)
    with zipfile.ZipFile(path) as archive:
        if set(archive.namelist()) != set(table) or len(archive.namelist()) != len(table):
            raise ValueError('ZIP membership mismatch')
        for key, file in table.items():
            with archive.open(key) as src:
                if hashlib.file_digest(src, 'sha256').hexdigest() != digest(file):
                    raise ValueError(f'ZIP data mismatch: {key}')
        if project:
            verify_sources(archive)
    print(path.name, len(table), 'files', round(path.stat().st_size/1048576, 2), 'MiB')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--stage', type=Path, required=True, help='Validated folder below Builds/QA')
    stage = parser.parse_args().stage.resolve(strict=True)
    if not stage.is_relative_to(QA) or stage == QA:
        parser.error('Use a staging directory below Builds/QA.')
    win = stage/'Windows'
    version = re.search(r'config/version="([0-9.]+)"', (ROOT/'Game/project.godot').read_text(encoding='utf8'))[1]
    verified = json.loads((stage/'validated.json').read_text(encoding='utf-8-sig'))
    if version != verified['version'] or {p.name for p in win.iterdir()} != WINDOWS:
        raise ValueError('Run windows.ps1 -Mode Build first.')
    for name in WINDOWS:
        if digest(win/name) != verified['files'][name].lower():
            raise ValueError(f'Package changed since tests: {name}')
    prefix = f'Tidewatch_{version}_'
    app = stage/(prefix+'Windows.zip')
    project = stage/(prefix+'Source.zip')
    pack(app, {name:win/name for name in WINDOWS})
    pack(project, sources(win), project=True)
    items = [app, project, *sorted(stage.glob(prefix+'*.mp4'))]
    checks = ''.join(f'{digest(p)}  {p.name}\n' for p in items)
    (stage/(prefix+'SHA256SUMS.txt')).write_text(checks, encoding='utf8')
    print(checks, end='')


if __name__ == '__main__':
    main()
