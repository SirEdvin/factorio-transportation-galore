"""Build the player ZIP, not the surrounding repository."""
import hashlib
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / 'transportation-galore'
INFO = json.loads((MOD / 'info.json').read_text())
NAME = f"{INFO['name']}_{INFO['version']}"


def build(output=ROOT):
    archive = output / f'{NAME}.zip'
    files = {'LICENSE': ROOT / 'LICENSE'}
    for path in sorted(MOD.rglob('*')):
        if path.is_dir():
            continue
        relative = path.relative_to(MOD)
        if (path.is_symlink() or 'tests' in relative.parts or relative.name == 'LICENSE'
                or relative.as_posix() != 'changelog.txt' and path.suffix not in {'.lua', '.json', '.cfg', '.png', '.ogg'}):
            raise ValueError(f'Unexpected player file: {relative}')
        files[relative.as_posix()] = path
    with ZipFile(archive, 'w') as package:
        for name, path in files.items():
            package.writestr(ZipInfo(f'{NAME}/{name}'), path.read_bytes(), ZIP_DEFLATED)
    with ZipFile(archive) as package:
        assert package.namelist() == [f'{NAME}/{name}' for name in files]
        assert all(package.read(f'{NAME}/{n}') == p.read_bytes() for n, p in files.items())
    print(archive, hashlib.sha256(archive.read_bytes()).hexdigest(), flush=True)
    return archive


if __name__ == '__main__':
    build()
