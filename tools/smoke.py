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


def run(root, engine, fixture, archive, mode, demo, direct_ticks=None):
    case = root / mode
    mods = case / 'mods'
    probe = mods / 'tg-smoke_0.0.1'
    probe.mkdir(parents=True)
    warm_setup = {ROOT / 'tests/postal.lua': ('railway-postal-service', 'postal-setup.lua'),
                  ROOT / 'tests/flume-changeover.lua': ('hydraulic-flumes', 'flume-setup.lua')}.get(fixture.resolve())
    changeover = fixture.resolve() == ROOT / 'tests/flume-changeover.lua'
    if demo and changeover:
        warm_setup = None
    if warm_setup:
        # A playerless server cannot click. Instrument only the disposable warm copy.
        with ZipFile(archive) as package:
            package.extractall(mods)
        method, setup_file = warm_setup
        controller = mods / archive.stem / method / 'control.lua'
        source, end = controller.read_text().rsplit('\nreturn ', 1)
        setup = (ROOT / 'tests' / setup_file).read_text()
        controller.write_text(f'{source}\n{setup}\nreturn {end}')
    else:
        shutil.copyfile(archive, mods / archive.name)
    shutil.copyfile(fixture, probe / 'control.lua')
    if fixture.name.startswith('biter-'):
        shutil.copyfile(ROOT / 'tests/biter-scene.lua', probe / 'biter-scene.lua')
    if fixture.name.startswith('courier-'):
        shutil.copyfile(ROOT / 'tests/courier-scene.lua', probe / 'courier-scene.lua')
    if fixture.name == 'flume-cargo.lua':
        shutil.copyfile(ROOT / 'tests/flume-spoil.lua', probe / 'data.lua')
    if fixture.name == 'courier-service.lua':
        shutil.copyfile(ROOT / 'tests/courier-fuel.lua', probe / 'data.lua')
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
                or ('--test-save' in args and 'Test passed at tick' not in text)
                or f'Write data path: {case}' not in text):
            raise RuntimeError(f'{log} exit={proc.returncode} expected {marker}\n{text[-1800:]}')
        print(mode, name, marker, 'exit=0', flush=True)
        return text

    scene = case / 'scene.zip'
    phase('create', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
    if direct_ticks is not None:
        phase('cold', ['--test-save', scene, '--test-arg', mode, '--test-ticks', str(direct_ticks)], 'TG_DELIVERED')
        return
    if demo:
        if changeover:
            print('Open the mixed pump, cancel then confirm the flush, select lubricant and close after autosave.')
            args = ['--disable-audio', '--window-size', '1280x720']
            phase('flush', ['--load-game', scene, *args], 'TG_SAVED')
            scene = case / 'saves/_autosave-changeover.zip'
            phase('refill', ['--load-game', scene, *args], 'TG_DELIVERED')
            return
        if fixture.name == 'biter-editor.lua':
            print('Keep the nest open. Enable the route, move plates up after pickup, disable after the next pickup. Apply each edit.')
        if fixture.name == 'quantum-panel.lua':
            print('Set 0427 and 40 kg in both panels. Check Interplanetary on both in Space Age. Apply each.')
        if fixture.name == 'quantum-copy.lua':
            print('Follow the prompts: Shift-right-click the source, then Shift-left-click the middle chamber.')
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
    warm = phase('warm', ['--start-server', scene, '--bind', '127.0.0.1:0',
                          '--server-settings', server], 'TG_SAVED')
    checkpoints = {ROOT / 'tests/magnetic.lua': (('send', 'coast', 'catch'), '800'),
                   ROOT / 'tests/flume-corners.lua': (('enter', 'leave', 'queue'), '1150')}.get(fixture.resolve())
    if checkpoints:
        names, ticks = checkpoints
        def trace(text):
            return [line.split('TG_TRACE ')[1] for line in text.splitlines() if 'TG_TRACE ' in line]

        reference = trace(warm)
        for name in names:
            snapshot = cold.with_name(name + '.zip')
            with ZipFile(snapshot) as save:
                assert save.testzip() is None
            replay = phase(name, ['--test-save', snapshot, '--test-arg', mode, '--test-ticks', ticks], 'TG_DELIVERED')
            samples = trace(replay)
            assert samples and samples == reference[-len(samples):], f'{mode} {name} diverged after reload'
        return
    if warm_setup:
        (mods / archive.stem).rename(case / 'warm-mod')
        shutil.copyfile(archive, mods / archive.name)
    with ZipFile(cold) as save:
        assert save.testzip() is None
    ticks = {'flumes.lua': '1100', 'biters.lua': '3500', 'biter-returns.lua': '4000'}.get(fixture.name, '800')
    phase('cold', ['--test-save', cold, '--test-arg', mode, '--test-ticks', ticks], 'TG_DELIVERED')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('fixture', type=Path, nargs='?', default=ROOT / 'tests/brigade.lua')
    parser.add_argument('--engines', type=Path,
                        default=Path.home() / '.local/share/factorio-engines' / VERSION)
    runs = parser.add_mutually_exclusive_group()
    runs.add_argument('--demo', action='store_true', help='use the graphical base client')
    runs.add_argument('--demo-space-age', action='store_true', help='use the graphical Space Age client')
    runs.add_argument('--direct-ticks', type=int, help='test a fresh scene without a mid-trip server save')
    args = parser.parse_args()
    root = Path(tempfile.mkdtemp(prefix='tg-smoke-'))
    print(root, flush=True)
    archive = build()
    demo = args.demo or args.demo_space_age
    profiles = ['space-age' if args.demo_space_age else 'base'] if demo else ['base', 'space-age']
    for mode in profiles:
        engine = args.engines.resolve() / (mode if demo else 'headless')
        run(root, engine, args.fixture, archive, mode, demo, args.direct_ticks)


if __name__ == '__main__':
    main()
