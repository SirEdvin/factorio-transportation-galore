"""Run a fixture in isolation and cold-load against the unchanged player package."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
from zipfile import ZipFile, is_zipfile

from build import INFO, ROOT, build

VERSION = '2.1.25'
EXPANSIONS = ('quality', 'elevated-rails', 'recycler', 'space-age')


def run(root, engine, fixture, archive, mode, demo):
    case = root / mode
    mods = case / 'mods'
    probe = mods / 'tg-smoke_0.0.1'
    probe.mkdir(parents=True)
    postal = fixture.resolve() == ROOT / 'tests/postal.lua'
    if postal:
        # A playerless server cannot click. Instrument only the disposable warm copy.
        with ZipFile(archive) as package:
            package.extractall(mods)
        controller = mods / archive.stem / 'railway-postal-service/control.lua'
        source, end = controller.read_text().rsplit('\nreturn ', 1)
        setup = (ROOT / 'tests/postal-setup.lua').read_text()
        controller.write_text(f'{source}\n{setup}\nreturn {end}')
    else:
        shutil.copyfile(archive, mods / archive.name)
    shutil.copyfile(fixture, probe / 'control.lua')
    (probe / 'info.json').write_text(json.dumps(dict(name='tg-smoke', title='TG smoke',
        author='TG', version='0.0.1', factorio_version=INFO['factorio_version'],
        dependencies=[INFO['name']])))
    enabled = {'base': True, INFO['name']: True, 'tg-smoke': True,
               **dict.fromkeys(EXPANSIONS, mode == 'space-age')}
    versions = {INFO['name']: INFO['version'], 'tg-smoke': '0.0.1'}
    expected = ', '.join(f'["{name}"]="{versions.get(name, VERSION)}"'
                         for name, value in enabled.items() if value)
    (probe / 'profile.lua').write_text(f'''return function()
      local expected = {{{expected}}}
      for name, version in pairs(script.active_mods) do
        assert(expected[name] == version, name)
        expected[name] = nil
      end
      assert(not next(expected), serpent.line(expected))
    end''')
    (mods / 'mod-list.json').write_text(json.dumps({'mods': [
        dict(name=name, enabled=value) for name, value in enabled.items()]}))
    config = case / 'config.ini'
    config.write_text(f'[path]\nread-data={engine}/data\nwrite-data={case}\n'
                      '[other]\ncheck-updates=false\nautosave-interval=0\n'
                      '[graphics]\ncache-sprite-atlas=false\n')
    cmd = [engine / 'bin/x64/factorio', '--config', config, '--mod-directory', mods]
    if f'Version: {VERSION} ' not in subprocess.check_output([cmd[0], '--version'], text=True):
        raise ValueError(f'Expected Factorio {VERSION}')

    cold = case / 'saves/tg.zip'
    cold.parent.mkdir()

    def phase(name, args, marker):
        log = case / f'{name}.log'
        with log.open('wb') as out, subprocess.Popen(cmd + args, cwd=case, stdin=subprocess.PIPE,
                stdout=out, stderr=subprocess.STDOUT) as proc:
            try:
                if name == 'warm':
                    # --test-save does not write autosaves. Capture a real server snapshot.
                    deadline = time.monotonic() + 35
                    while proc.poll() is None and not is_zipfile(cold) and time.monotonic() < deadline:
                        time.sleep(0.1)
                    if proc.poll() is None:
                        proc.stdin.write(b'/quit\n')
                        proc.stdin.flush()
                    proc.wait(timeout=20)
                else:
                    proc.wait(timeout=180)
            finally:
                if proc.poll() is None:
                    proc.kill()
        text = log.read_text(errors='replace')
        if (proc.returncode or text.count(marker) != 1 or 'Goodbye' not in text or ' Error ' in text
                or (name == 'cold' and 'Test passed at tick' not in text)
                or f'Write data path: {case}' not in text):
            raise RuntimeError(f'{log} exit={proc.returncode} expected {marker}\n{text[-1800:]}')
        print(mode, name, marker, 'exit=0', flush=True)

    scene = case / 'scene.zip'
    phase('create', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
    if demo:
        print('Close Factorio after the delivery.', flush=True)
        phase('demo', ['--load-game', scene, '--disable-audio', '--window-size', '1280x720'],
              'TG_DELIVERED')
        if not list((case / 'script-output').glob('*.png')):
            raise RuntimeError('No graphical frames')
        return
    server = case / 'server.json'
    settings = json.loads((engine / 'data/server-settings.example.json').read_text())
    settings.update(name='TG smoke', auto_pause=False, visibility=dict(public=False, lan=False),
                    require_user_verification=False)
    server.write_text(json.dumps(settings))
    phase('warm', ['--start-server', scene, '--bind', '127.0.0.1:0',
                   '--server-settings', server], 'TG_SAVED')
    if postal:
        (mods / archive.stem).rename(case / 'warm-mod')
        shutil.copyfile(archive, mods / archive.name)
    with ZipFile(cold) as save:
        assert save.testzip() is None
    phase('cold', ['--test-save', cold, '--test-arg', mode, '--test-ticks', '800'], 'TG_DELIVERED')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('fixture', type=Path, nargs='?', default=ROOT / 'tests/brigade.lua')
    parser.add_argument('--engines', type=Path,
                        default=Path.home() / '.local/share/factorio-engines' / VERSION)
    parser.add_argument('--demo', action='store_true', help='use the graphical base client')
    args = parser.parse_args()
    root = Path(tempfile.mkdtemp(prefix='tg-smoke-'))
    print(root, flush=True)
    archive = build()
    for mode in (['base'] if args.demo else ['base', 'space-age']):
        engine = args.engines.resolve() / ('base' if args.demo else 'headless')
        run(root, engine, args.fixture, archive, mode, args.demo)


if __name__ == '__main__':
    main()
