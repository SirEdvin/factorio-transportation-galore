"""Run a fixture in isolation and cold-load against the unchanged player package."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
from zipfile import ZipFile, is_zipfile

from build import INFO, ROOT, build

VERSION = '2.1.25'
EXPANSIONS = ('quality', 'elevated-rails', 'recycler', 'space-age')


def run(root, engine, fixture, archive, mode, demo, direct_ticks=None, legacy=None):
    case = root / mode
    mods = case / 'mods'
    probe = mods / 'tg-smoke_0.0.1'
    probe.mkdir(parents=True)
    warm_setup = {ROOT / 'tests/postal.lua': ('railway-postal-service', 'postal-setup.lua'),
                  ROOT / 'tests/flume-changeover.lua': ('hydraulic-flumes', 'flume-setup.lua')}.get(fixture.resolve())
    changeover = fixture.resolve() == ROOT / 'tests/flume-changeover.lua'
    if demo and changeover:
        warm_setup = None
    suspension = fixture.resolve() == ROOT / 'tests/transport-suspension.lua'
    routes = suspension or fixture.resolve() == ROOT / 'tests/transport-routes.lua'
    if routes:
        if legacy or demo or direct_ticks:
            raise ValueError('Route fixtures use the current ZIP in headless mode')
        warm_setup = ('railway-postal-service', 'postal-setup.lua')
    benchmark = fixture.name == 'transport-benchmark.lua'
    roots = fixture.name == 'organism-benchmark.lua'
    if roots and (legacy or demo or direct_ticks):
        raise ValueError('Organism benchmark requires the current ZIP in headless mode')
    organism_scene = fixture.name in ('organism-dispatch.lua', 'organism-rate.lua', 'organism-loop.lua',
                                      'organism-pulse.lua', 'organism-circuit.lua', 'organism-plan.lua',
                                      'organism-undo.lua', 'organism-suspension.lua', 'organism-resume.lua',
                                      'organism-growth.lua', 'organism-locality.lua')
    plan_export = fixture.name in ('transport-plans.lua', 'organism-plan.lua') or (
        fixture.name == 'quantum-copy.lua' and direct_ticks and mode == 'space-age')
    mimic_bench = fixture.name == 'mimic-benchmark.lua'
    mimic_factory = fixture.name == 'mimic-factory.lua'
    fleets = fixture.name == 'mimic-fleets.lua'
    mimic_resume = fixture.name == 'mimic-resume.lua'
    mimic_windows = fixture.name == 'mimic-windows.lua'
    mimic_driver = fleets or mimic_resume or mimic_windows or fixture.name in ('mimic-route.lua', 'mimic-logic.lua', 'mimic-wires.lua',
                                              'mimic-path.lua', 'mimic-plans.lua', 'mimic-recovery.lua',
                                              'mimic-rate.lua') or mimic_bench or mimic_factory
    transfer = fixture.name == 'flume-transfer.lua'
    released = legacy and legacy.is_file()
    if transfer and ((legacy and not released) or demo or direct_ticks):
        raise ValueError('Use headless transfer with no legacy input or the released 0.1.2 ZIP')
    if benchmark and (demo or direct_ticks):
        raise ValueError('Benchmark requires headless mode without --direct-ticks')
    if released:
        source = legacy.resolve()
        if (not (transfer or benchmark) or source.name != 'transportation-galore_0.1.2.zip'
                or hashlib.sha256(source.read_bytes()).hexdigest() !=
                'e5c3e948086a0342ae77149ee153c9a27d2642fcf5413f55adf33d53c68ef1b8'):
            raise ValueError('Expected the released 0.1.2 player ZIP for transfer upgrade or benchmark')
        shutil.copyfile(archive, mods / archive.name)
    elif legacy:
        # Keep the original ZIP and saves immutable; load only the built candidate.
        assert (benchmark or fixture.name in ('flume-migration.lua', 'courier-upgrade.lua', 'postal-upgrade.lua', 'magnetic-alerts.lua', 'quantum.lua')) and INFO['version'] != '0.1.1'
        old = legacy / mode
        source = old / 'mods' / 'transportation-galore_0.1.1.zip'
        assert hashlib.sha256(source.read_bytes()).hexdigest() in (
            'd38f669a7f42aba60f5d25afdb96b84626353e82571b2a687f9f35b279f8f144',  # Portal
            '6761e9fdb6cfb4c1036c01b990401c407c9a2ffb9886802567ff1cab9e7c41e6')
        shutil.copyfile(archive, mods / archive.name)
    elif mimic_driver:
        if (demo and not (mimic_windows or mimic_factory)) or (fleets or mimic_resume or mimic_bench or mimic_factory) and direct_ticks:
            raise ValueError('Use headless snapshots for Mimic fleet, suspension and benchmark fixtures')
        with ZipFile(archive) as package:
            package.extractall(mods)
        with (mods / archive.stem / 'control.lua').open('a') as controller:
            controller.write('\n' + (ROOT / 'tests/mimic-driver.lua').read_text())
            if mimic_windows:
                controller.write('\n' + (ROOT / 'tests/mimic-window-driver.lua').read_text())
    elif warm_setup:
        # A playerless server cannot click. Instrument only the disposable warm copy.
        with ZipFile(archive) as package:
            package.extractall(mods)
        method, setup_file = warm_setup
        controller = mods / archive.stem / method / 'control.lua'
        source, end = controller.read_text().rsplit('\nreturn ', 1)
        setup = (ROOT / 'tests' / setup_file).read_text()
        controller.write_text(f'{source}\n{setup}\nreturn {end}')
    elif organism_scene or fixture.name == 'organism-territory.lua' or plan_export:
        # Inspect claims and run blueprint writers only in the disposable copy.
        with ZipFile(archive) as package:
            package.extractall(mods)
        with (mods / archive.stem / 'control.lua').open('a') as controller:
            if organism_scene or fixture.name == 'organism-territory.lua':
                controller.write('\n' + (ROOT / 'tests/organism-inspect.lua').read_text())
            if plan_export:
                controller.write("\nremote.add_interface('tg-plan-test',{export=write_blueprint})\n")
    else:
        shutil.copyfile(archive, mods / archive.name)
    shutil.copyfile(fixture, probe / 'control.lua')
    if fixture.name == 'mimic-unlock.lua':
        (probe / 'settings-final-fixes.lua').write_text('''
for name,s in pairs(data.raw['bool-setting']) do
  if name:match('^tg%-enable%-') and name~='tg-enable-cargo-mimics' then
    s.hidden,s.forced_value=true,false
  end
end''')
    mimic_custody = fixture.name == 'mimic-custody.lua'
    if fixture.name == 'mimic-probe.lua' or mimic_custody:
        shutil.copyfile(ROOT / 'tests/mimic-probe-data.lua', probe / 'data.lua')
        shutil.copyfile(ROOT / 'tests/courier-scene.lua', probe / 'courier-scene.lua')
    if mimic_custody:
        (probe / 'settings.lua').write_text(
            "data:extend{{type='bool-setting',name='tg-enable-mimic-probe',setting_type='startup',default_value=true}}")
    if suspension:
        shutil.copyfile(ROOT / 'tests/transport-routes.lua', probe / 'transport-routes.lua')
    automation = fixture.name == 'biter-legacy-automation.lua'
    if fixture.name.startswith('flume') or automation:
        shutil.copyfile(ROOT / 'tests/flume-scene.lua', probe / 'flume-scene.lua')
    if routes or fleets or mimic_resume or fixture.name.startswith('biter-') or fixture.name == 'courier-defense.lua':
        shutil.copyfile(ROOT / 'tests/biter-scene.lua', probe / 'biter-scene.lua')
    windows = fixture.name in ('transport-windows.lua', 'transport-shortcuts.lua')
    references = fixture.name == 'mimic-references.lua'
    if (routes or benchmark or windows or references or mimic_driver or fixture.name.startswith('courier-')
            or fixture.name in ('transport-plans.lua', 'organism-suspension.lua')):
        shutil.copyfile(ROOT / 'tests/courier-scene.lua', probe / 'courier-scene.lua')
    if fixture.name == 'flume-cargo.lua':
        shutil.copyfile(ROOT / 'tests/flume-spoil.lua', probe / 'data.lua')
    if fixture.name == 'courier-service.lua':
        shutil.copyfile(ROOT / 'tests/courier-fuel.lua', probe / 'data.lua')
    if fixture.name.startswith('brigade') or transfer or automation:
        shutil.copyfile(ROOT / 'tests/brigade-scene.lua', probe / 'brigade-scene.lua')
    if fixture.name in ('brigade-direct.lua', 'brigade-sort.lua', 'brigade-recovery.lua',
                        'item-contacts.lua', 'flume-fleet.lua'):
        shutil.copyfile(ROOT / 'tests/brigade-fluid-data.lua', probe / 'data.lua')
    if fixture.name in ('flume-pump.lua', 'brigade-fluid.lua', 'organism-handoff.lua'):
        shutil.copyfile(fixture.with_name(fixture.stem + '-data.lua'), probe / 'data.lua')
    if organism_scene or roots or fixture.name == 'organism-factory.lua':
        shutil.copyfile(ROOT / 'tests/organism-scene.lua', probe / 'organism-scene.lua')
    if fixture.name in ('organism-dispatch.lua', 'organism-rate.lua', 'organism-pulse.lua'):
        shutil.copyfile(ROOT / 'tests/organism-handoff-data.lua', probe / 'data.lua')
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
    interactive = windows or references or mimic_windows or fixture.name in (
        'quantum-panel.lua', 'magnetic-panel.lua', 'organism-wires.lua', 'mimic-probe.lua')
    if interactive and demo:
        with config.open('a') as out:
            out.write('[interface]\n')
            if mimic_windows or fixture.name in ('quantum-panel.lua', 'magnetic-panel.lua', 'organism-wires.lua'):
                out.write('hide-achievement-popups=true\nshow-tips-and-tricks-notifications=false\n')
            out.write('ui-scale-mode=manual-pixels\ncustom-ui-scale=' +
                      ('0.75' if os.getenv('TG_COMPACT') == '1' else '1') + '\n')
    cmd = [engine / 'bin/x64/factorio', '--config', config, '--mod-directory', mods]
    if f'Version: {VERSION} ' not in subprocess.check_output([cmd[0], '--version'], text=True):
        raise ValueError(f'Expected Factorio {VERSION}')

    cold = case / 'saves/tg.zip'
    cold.parent.mkdir()

    def phase(name, args, marker, expected=1):
        log = case / f'{name}.log'
        with log.open('wb') as out, subprocess.Popen(cmd + args, cwd=case, stdin=subprocess.PIPE,
                stdout=out, stderr=subprocess.STDOUT) as proc:
            try:
                if '--start-server' in args:
                    # --test-save does not write autosaves. Capture a real server snapshot.
                    deadline = time.monotonic() + 35
                    while proc.poll() is None and not is_zipfile(cold) and time.monotonic() < deadline:
                        time.sleep(0.1)
                    if proc.poll() is None:
                        proc.stdin.write(b'/quit\n')
                        proc.stdin.flush()
                    proc.wait(timeout=20)
                else:
                    long_walk = fixture.name in ('biter-range.lua', 'biter-return-feed.lua') and '--test-save' in args
                    proc.wait(timeout=600 if long_walk or mimic_factory and demo else 300 if interactive and demo else 180)
            finally:
                if proc.poll() is None:
                    proc.kill()
        text = log.read_text(errors='replace')
        if (proc.returncode or text.count(marker) != expected or 'Goodbye' not in text or ' Error ' in text
                or ('--test-save' in args and 'Test passed at tick' not in text)
                or f'Write data path: {case}' not in text):
            raise RuntimeError(f'{log} exit={proc.returncode} expected {marker}\n{text[-1800:]}')
        print(mode, name, marker, 'exit=0', flush=True)
        return text

    scene = case / 'scene.zip'

    def snapshot(label='warm'):
        server = case / 'server.json'
        settings = json.loads((engine / 'data/server-settings.example.json').read_text())
        settings.update(name='TG smoke', auto_pause=False, visibility=dict(public=False, lan=False),
                        require_user_verification=False)
        server.write_text(json.dumps(settings))
        return phase(label, ['--start-server', scene, '--bind', '127.0.0.1:0',
                              '--server-settings', server], 'TG_SAVED')
    def startup(method, value):
        (probe / 'settings-final-fixes.lua').write_text(
            f"local s=data.raw['bool-setting']['tg-enable-{method}'];s.hidden=true;s.forced_value={str(value).lower()}")

    if transfer:
        if not released:
            phase('create', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            snapshot('enabled-paid')
            cold.rename(cold.with_name('enabled-paid.zip'))
        else:
            # A prototype change triggers configuration even for same-version test builds.
            profile = probe / 'profile.lua'
            current = profile.read_text()
            profile.write_text(current.replace(INFO['version'], '0.1.2'))
            (mods / archive.name).unlink()
            shutil.copyfile(source, mods / source.name)
            phase('create', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            snapshot()
            original = cold.rename(cold.with_name('rollback.zip'))
            (mods / source.name).unlink()
            shutil.copyfile(archive, mods / archive.name)
            profile.write_text(current)
            # Migrate real 0.1.2 channels both ways. Only the candidate has the supported crane.
            for state in ('enabled', 'hydraulic-flumes'):
                scene = case / f'{state}-upgrade.zip'
                shutil.copyfile(original, scene)
                startup('hydraulic-flumes', state == 'enabled')
                snapshot(state + '-paid')
                cold.rename(cold.with_name(state + '-paid.zip'))
        startup('hydraulic-flumes', True)
        for state in ('enabled', 'hydraulic-flumes', 'mechanical-bucket-brigade'):
            scene = case / f'{state}-input.zip'
            paid = 'hydraulic-flumes' if released and state == 'hydraulic-flumes' else 'enabled'
            shutil.copyfile(cold.with_name(paid + '-paid.zip'), scene)
            method = 'hydraulic-flumes' if state == 'enabled' else state
            startup(method, state == 'enabled')
            snapshot(state)
            saved = cold.rename(cold.with_name(state + '.zip'))
            if state != 'enabled':
                phase(state + '-off', ['--test-save', saved, '--test-arg', 'off', '--test-ticks', '180'], 'TG_DELIVERED')
                startup(method, True)
            phase(state + '-resume', ['--test-save', saved, '--test-arg', 'resume', '--test-ticks', '1500'], 'TG_DELIVERED')
        scene = case / 'split-input.zip'
        shutil.copyfile(cold.with_name('enabled.zip'), scene)
        snapshot('split')
        split = cold.rename(cold.with_name('split.zip'))
        for method in ('hydraulic-flumes', 'mechanical-bucket-brigade'):
            scene = case / f'{method}-split.zip'
            shutil.copyfile(split, scene)
            startup(method, False)
            snapshot(method + '-suspend')
            startup(method, True)
            saved = cold.rename(cold.with_name(method + '-suspended.zip'))
            phase(method + '-restart', ['--test-save', saved, '--test-arg', 'resume', '--test-ticks', '1500'], 'TG_DELIVERED')
        return

    def measure(label, save, warmup=3000):
        ticks = warmup + 6001
        metrics = 'wholeUpdate,scriptUpdate,controlBehaviorUpdate' if roots else 'wholeUpdate'
        text = phase(label, ['--benchmark', save, '--benchmark-ticks', str(ticks),
                            '--benchmark-runs', '3', '--benchmark-verbose', metrics],
                     'TG_BENCH_OK', expected=3)
        samples = [line.split(',') for line in text.splitlines() if line.startswith('t') and line[1:2].isdigit()]
        assert [row[0] for row in samples] == [f't{i}' for i in range(ticks)] * 3
        runs = [[int(row[1]) for row in samples[i+warmup+1:i+ticks]] for i in range(0, len(samples), ticks)]
        times = [sum(run) / 6000 / 1e6 for run in runs]
        print(mode, label, 'ms/tick', *times, flush=True)
        if roots:
            print(mode, label, 'peak ms', *(max(run) / 1e6 for run in runs), flush=True)
            header = next(line.split(',') for line in text.splitlines() if line.startswith('tick,'))
            assert header[1] == 'wholeUpdate'
            for name in ('scriptUpdate', 'controlBehaviorUpdate'):
                col = header.index(name)
                total = sum(int(row[col]) for row in samples if int(row[0][1:]) > warmup)
                print(mode, label, name, total / 18000 / 1e6, flush=True)
            return sum(times) / len(times)
        return text

    if roots:
        def colony(state, interval, inspect=False):
            (probe / 'case.lua').write_text(
                f"return {{name='{state}', interval={interval}, inspect={str(inspect).lower()}}}")

        def world(enabled, interval):
            startup('factory-organism', enabled)
            # Discard the previous launch's remembered interval in this
            # disposable profile only. Defaults don't override saved values.
            (mods / 'mod-settings.dat').unlink(missing_ok=True)
            # Only the owning mod may write a live setting. Pin the default in
            # the companion before map creation, leaving the player ZIP intact.
            with (probe / 'settings-final-fixes.lua').open('a') as data:
                data.write(f"\ndata.raw['int-setting']['tg-organism-interval'].default_value={interval}\n")
            return case / f"{'enabled' if enabled else 'disabled'}-{interval}.zip"

        # One save per startup configuration. Allow all reinforcement to finish
        # before timing; the separate untimed replay checks the actual queue.
        means = {1: {}, 5: {}}
        for interval, group in means.items():
            for enabled in (False, True):
                scene = world(enabled, interval)
                colony('idle' if enabled else 'disabled', interval)
                phase(scene.stem + '-map', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
                for state in (('settled', 'idle', 'blocked', 'active') if enabled else ('disabled',)):
                    colony(state, interval)
                    group[state] = measure(f'{state}-{interval}', scene, warmup=6000)
        (mods / archive.name).rename(case / archive.name)
        with ZipFile(archive) as package:
            package.extractall(mods)
        with (mods / archive.stem / 'control.lua').open('a') as controller:
            for name in ('organism-inspect.lua', 'organism-drain.lua'):
                controller.write('\n' + (ROOT / 'tests' / name).read_text())
        failures = []
        for interval, group in means.items():
            scene = world(True, interval)
            for state in ('idle', 'active'):
                colony(state, interval, True)
                phase(f'{state}-{interval}-drain', ['--test-save', scene, '--test-ticks', '7300'], 'TG_DRAINED')
            delta = group['idle'] - group['disabled']
            print(mode, interval, 'settled core overhead ms/tick', group['settled'] - group['disabled'], flush=True)
            print(mode, interval, 'idle (no core) overhead ms/tick', delta, flush=True)
            if delta > .01:
                failures.append((mode, interval, delta, group))
        return failures

    if suspension:
        switches = {'postal': 'railway-postal-service', 'biters': 'cargo-biters',
                    'magnetic': 'magnetic-freight-rails', 'quantum': 'quantum-exchange-chambers'}
        for method, switch in switches.items():
            (probe / 'case.lua').write_text(f"return {{method='{method}', active=true, suspend='{switch}'}}")
            startup(switch, True)
            scene = case / f'{method}-new.zip'
            phase(method + '-map', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            snapshot(method + '-loaded')
            if method == 'postal':
                (mods / archive.stem).rename(case / 'warm-mod')
                shutil.copyfile(archive, mods / archive.name)
            original = cold.rename(case / f'{method}-loaded.zip')
            startup(switch, False)
            phase(method + '-disabled', ['--test-save', original, '--test-arg', 'check',
                                         '--test-ticks', '300'], 'TG_DISABLED')
            scene = case / f'{method}-recover.zip'
            shutil.copyfile(original, scene)
            if method == 'magnetic':
                # The playerless recovery server needs a caller for the real claim action.
                (mods / archive.name).rename(case / archive.name)
                with ZipFile(archive) as package:
                    package.extractall(mods)
                with (mods / archive.stem / 'control.lua').open('a') as controller:
                    controller.write('''
local cargo=require('magnetic-freight-rails.cargo')
remote.add_interface('tg-recover-test',{claim=function(box,bag)
  cargo.claim(nil,assert(storage.mag.wrecks[box.unit_number]),bag)
  assert(not box.valid and not next(storage.mag.wrecks))
end})
''')
            snapshot(method + '-recover')
            if method == 'magnetic':
                (mods / archive.stem).rename(case / 'claim-mod')
                (case / archive.name).rename(mods / archive.name)
            startup(switch, True)
            saved = cold.rename(case / f'{method}-off.zip')
            phase(method + '-resumed', ['--test-save', saved, '--test-arg', 'resume',
                                        '--test-ticks', '1400'], 'TG_DELIVERED')
        return

    if routes:
        methods = ('postal', 'biters', 'magnetic', 'quantum')
        config_file = probe / 'case.lua'
        for method in methods:
            config_file.write_text(f"return {{method='{method}', active=false}}")
            scene = case / f'{method}.zip'
            phase(method + '-map', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            snapshot(method + '-warm')
            if method == 'postal':
                # Only fitting the rack needs a player stand-in. Never time the instrumented build.
                (mods / archive.stem).rename(case / 'warm-mod')
                shutil.copyfile(archive, mods / archive.name)
            saved = cold.rename(case / f'{method}-ready.zip')
            for state in ('idle', 'active'):
                config_file.write_text(f"return {{method='{method}', active={str(state == 'active').lower()}}}")
                text = measure(method + '-' + state, saved)
                receipts = [line.split(' received=')[1] for line in text.splitlines() if 'TG_BENCH_OK ' in line]
                assert len(set(receipts)) == 1, receipts
                print(mode, method, state, 'items', receipts[0], flush=True)
        # Observe subscriptions only on separate, untimed replays.
        (mods / archive.name).rename(case / archive.name)
        with ZipFile(archive) as package:
            package.extractall(mods)
        with (mods / archive.stem / 'control.lua').open('a') as controller:
            controller.write('\n' + (ROOT / 'tests/transport-drain.lua').read_text())
        for method in methods:
            config_file.write_text(f"return {{method='{method}', active=true, drain=true}}")
            phase(method + '-drain', ['--test-save', case / f'{method}-ready.zip',
                                      '--test-ticks', '12500'], 'TG_DRAINED')
        return

    if mimic_bench:
        for state in ('disabled', 'absent', 'manual', 'automatic', 'blocked', 'active', 'baseline'):
            startup('cargo-mimics', state not in ('disabled', 'baseline'))
            (probe / 'case.lua').write_text(f"return '{state}'")
            scene = case / f'{state}.zip'
            phase(state + '-map', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            text = measure(state, scene)
            counts = [line.split('TG_BENCH_OK ')[1] for line in text.splitlines() if 'TG_BENCH_OK ' in line]
            assert len(set(counts)) == 1, counts
            print(mode, counts[0], flush=True)
            if state in ('active', 'blocked', 'manual'):
                phase(state + '-remove', ['--test-save', scene, '--test-arg', 'remove', '--test-ticks', '9320'], 'TG_DRAINED')
        return

    if benchmark:
        profile = probe / 'profile.lua'
        current = profile.read_text()
        methods = ('mechanical-bucket-brigade', 'railway-postal-service', 'clockwork-couriers',
                   'cargo-biters', 'hydraulic-flumes', 'magnetic-freight-rails', 'quantum-exchange-chambers')
        states = ['disabled', 'empty', 'idle', 'active', *('off-' + m for m in methods)]
        if not legacy:
            source = None
            methods = (*methods, 'cargo-mimics')
            states = ['disabled', 'empty', 'idle', 'active']
        elif released:
            states = ['disabled', 'empty', 'idle', 'circulating', 'active', 'off-hydraulic-flumes', 'off-mechanical-bucket-brigade']
        for state in states:
            (probe / 'settings-final-fixes.lua').write_text('\n'.join(
                f"do local s=data.raw['bool-setting']['tg-enable-{m}'];s.hidden=true;"
                f"s.forced_value={str(state not in ('disabled', 'off-' + m)).lower()} end" for m in methods) +
                "\nlocal core=data.raw['bool-setting']['tg-enable-factory-organism'];"
                f"if core then core.hidden=true;core.forced_value={str(state != 'disabled').lower()} end")
            for package in ((source, archive) if legacy else (archive,)):
                (probe / 'case.lua').write_text(
                    f"return {{name='{state}', direct={str(bool(released or not legacy)).lower()}, matched={str(bool(legacy)).lower()}, legacy={str(package == source).lower()}}}")
                version = package.stem.split('_')[-1]
                label = f'{version}-{state}' if not released else ('released-' if package == source else 'candidate-') + state
                profile.write_text(current.replace(INFO['version'], version))
                if legacy:
                    (mods / (archive if package == source else source).name).unlink()
                    shutil.copyfile(package, mods / package.name)
                scene = case / f'{label}.zip'
                phase(label + '-map', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
                measure(label, scene)
        if not legacy and os.getenv('TG_WINDOW_BENCH') == '1':
            # Same active map, player and cargo assertions; alternate to expose timing drift.
            for i, state in enumerate(('closed', 'open', 'open', 'closed')):
                (probe / 'case.lua').write_text(f"return {{name='active', direct=true, window='{state}'}}")
                text = phase(f'window-{i}-{state}', ['--test-save', scene, '--test-ticks', '9100'], 'TG_BENCH_OK')
                sample, = [line.split('TG_WINDOW_TIME ')[1] for line in text.splitlines() if 'TG_WINDOW_TIME ' in line]
                print(mode, 'wall time per tick', sample, flush=True)
        if released or not legacy:
            # Inspect the real fast-listener flags in a disposable, untimed replay.
            (mods / archive.name).rename(case / archive.name)
            with ZipFile(archive) as package:
                package.extractall(mods)
            for method, flag in [('clockwork-couriers', 'fast'), ('hydraulic-flumes', 'watching')]:
                controller = mods / archive.stem / method / 'control.lua'
                prefix, marker, tail = controller.read_text().rpartition('\nreturn {')
                assert marker
                controller.write_text(prefix + f"\nremote.add_interface('{method}-probe',"
                                      f"{{live=function() return not not {flag} end}})" + marker + tail)
            with (mods / archive.stem / 'control.lua').open('a') as controller:
                controller.write('\n' + (ROOT / 'tests/transport-drain.lua').read_text())
            (probe / 'settings-final-fixes.lua').unlink()
            if not legacy:
                (probe / 'case.lua').write_text("return {name='idle', direct=true, probe=true}")
                phase('factory-dormant', ['--test-save', case / f"{INFO['version']}-idle.zip",
                                          '--test-ticks', '9100'], 'TG_DORMANT')
            (probe / 'case.lua').write_text("return {name='active', direct=true, drain=true," +
                                            ("matched=true}" if legacy else "probe=true}"))
            active = 'candidate-active.zip' if released else f"{INFO['version']}-active.zip"
            phase('factory-drain', ['--test-save', case / active,
                                    '--test-ticks', '15500'], 'TG_DRAINED')
        return

    if legacy and fixture.name in ('courier-upgrade.lua', 'postal-upgrade.lua', 'magnetic-alerts.lua', 'quantum.lua'):
        # Generate live work on the actual old player ZIP, not the candidate.
        (mods / archive.name).unlink()
        shutil.copyfile(source, mods / source.name)
        profile = probe / 'profile.lua'
        current = profile.read_text()
        profile.write_text(current.replace(INFO['version'], '0.1.1'))
        phase('create', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
        snapshot()
        (mods / source.name).unlink()
        shutil.copyfile(archive, mods / archive.name)
        profile.write_text(current)
        ticks = '500' if fixture.name == 'courier-upgrade.lua' else '800'
        phase('upgrade', ['--test-save', cold, '--test-arg', mode, '--test-ticks', ticks], 'TG_DELIVERED')
        return
    if legacy:
        shutil.copyfile(old / 'saves/tg.zip', scene)
        if demo:
            print('Press Ctrl+Z after TG_UNDO_READY. Close after delivery.', flush=True)
            phase('demo', ['--load-game', scene, '--disable-audio', '--window-size', '1280x720'], 'TG_DELIVERED')
            assert (case / 'script-output/undo.png').is_file()
            return
        def verify(name, save):
            phase(name, ['--test-save', save, '--test-arg', name, '--test-ticks', '180'], 'TG_DELIVERED')
        verify('enabled', scene)
        startup('hydraulic-flumes', False)
        snapshot()
        with ZipFile(cold) as save:
            assert save.testzip() is None
        verify('disabled', cold)
        startup('hydraulic-flumes', True)
        verify('resumed', cold)
        return
    if fixture.name == 'biter-eggs.lua' and not demo:
        settings = case / 'map.json'
        for name in ('wild', 'peaceful', 'synthetic'):
            scene = case / f'{name}.zip'
            settings.write_text(json.dumps(dict(width=128, height=128, peaceful_mode=name == 'peaceful',
                autoplace_controls={'enemy-base': dict(frequency=1, size=0 if name == 'synthetic' else 1)})))
            phase(name + '-create', ['--create', scene, '--map-gen-settings', settings, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            if name == 'wild':
                snapshot()
                phase('expiry', ['--test-save', cold, '--test-arg', name, '--test-ticks', '433000'], 'TG_DELIVERED')
            else:
                phase(name, ['--test-save', scene, '--test-arg', name, '--test-ticks', '2400'], 'TG_DELIVERED')
        startup('cargo-biters', False)
        phase('disabled', ['--test-save', cold, '--test-arg', 'disabled', '--test-ticks', '60'], 'TG_DELIVERED')
        if mode == 'base':
            startup('cargo-biters', True)
            info = probe / 'info.json'
            info.write_text(json.dumps({**json.loads(info.read_text()), 'spoiling_required': True}))
            phase('spoil-only', ['--test-save', case / 'peaceful.zip', '--test-arg', 'spoil-only',
                                 '--test-ticks', '100'], 'TG_DELIVERED')
        return
    if fleets:
        for first in ('biters', 'mimics'):
            (probe / 'case.lua').write_text(f"return '{first}'")
            scene = case / f'{first}.zip'
            phase(first + '-create', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            snapshot(first + '-warm')
            saved = cold.rename(case / f'{first}-both.zip')
            with ZipFile(saved) as save:
                assert save.testzip() is None
            text = phase(first + '-cold', ['--test-save', saved, '--test-arg', mode,
                                           '--test-ticks', '4500'], 'TG_DELIVERED ' + first)
            assert text.count('TG_BOTH ') == text.count('TG_FIRST ' + first) == 1
        return
    layout = []
    if fixture.name in ('biter-range.lua', 'biter-return-feed.lua'):
        # Avoid simulating expanding wild colonies along the entire measured corridor.
        settings = case / 'corridor.json'
        settings.write_text(json.dumps(dict(width=2688, height=160,
            autoplace_controls={'enemy-base': dict(frequency=1, size=0)})))
        layout = ['--map-gen-settings', settings]
    if fixture.name in ('organism-unlock.lua', 'organism-suspension.lua'):
        for label, enabled in [('disabled', False), ('enabled', True), ('suspended', False), ('restored', True)]:
            startup('factory-organism', enabled)
            if label in ('disabled', 'enabled'):
                phase(label + '-map', ['--create', scene, '--map-gen-seed', '1'], 'TG_SCENE_READY')
            else:
                scene = cold.rename(case / (label + '.zip'))
            if label in ('enabled', 'suspended'):
                snapshot(label)
            else:
                phase(label, ['--test-save', scene, '--test-arg', label, '--test-ticks', '1500'], 'TG_DELIVERED')
        return
    phase('create', ['--create', scene, '--map-gen-seed', '1', *layout], 'TG_SCENE_READY')
    if mimic_custody:
        if demo or direct_ticks or legacy:
            raise ValueError('Mimic custody requires headless snapshots with the current package')
        for label in ('partial', 'walking', 'disabled'):
            if label == 'disabled':
                startup('mimic-probe', False)
            snapshot(label)
            with ZipFile(cold) as save:
                assert save.testzip() is None
            saved = cold.rename(cold.with_name(label + '.zip'))
            scene = case / f'{label}-copy.zip'
            shutil.copyfile(saved, scene)
        startup('mimic-probe', True)
        phase('resumed', ['--test-save', scene, '--test-arg', mode, '--test-ticks', '600'], 'TG_DELIVERED')
        return
    if direct_ticks is not None:
        phase('cold', ['--test-save', scene, '--test-arg', mode, '--test-ticks', str(direct_ticks)], 'TG_DELIVERED')
        return
    if demo:
        if fixture.name == 'organism-undo.lua':
            print('Press Ctrl+Z once at TG_UNDO_READY after the construction robot mines the core.', flush=True)
        if changeover:
            print('Open the mixed pump, cancel then confirm the flush, select lubricant and close after autosave.')
            args = ['--disable-audio', '--window-size', '1280x720']
            phase('flush', ['--load-game', scene, *args], 'TG_SAVED')
            scene = case / 'saves/_autosave-changeover.zip'
            phase('refill', ['--load-game', scene, *args], 'TG_DELIVERED')
            return
        if fixture.name == 'biter-recovery.lua':
            print('After TG_RESCUE hover the stranded worker and press Ctrl+Shift+B.')
        if fixture.name == 'biter-nest.lua':
            print('After TG_REWIRED, Shift-click iron into the nest and back. Check Breed if and leave G > 0. Watch delivery and return.')
        if fixture.name == 'biter-editor.lua':
            print('After TG_EDIT edit Wall supply. Test Escape and right-click clearing, then select Set requests.')
            print('Try uncommon magazines in Space Age. Set 4 normal firearm magazines in Wall supply; the wired iron request stays separate.')
        if fixture.name == 'quantum-panel.lua':
            print('First follow TG_LIMIT: mass 1000, cancel an edit, mass 0, iron plate, count 2147483647 then 1 then 2147483647, clear item. Type 33 kg, press Enter after TG_LIMIT confirm. At TG_LIMIT reach, type 44 kg without confirming. Wait for TG_PANEL. On the second end, pick up and replace the copper first. On both ends: Interplanetary in Space Age only, then 40 kg, then 0427 and Enter.')
            print('After the swap, follow TG_TYPE in demo.log: 04, wait for 27, type 27 then Enter. Wait for TG_DELIVERED.')
        if fixture.name == 'quantum-copy.lua':
            print('Follow the prompts: Shift-right-click the source, then Shift-left-click the middle chamber.')
        if fixture.name == 'magnetic-panel.lua':
            print('Ctrl+Shift+M on coil. Cancel 121 and 0, boost 1 then 120, brake 120, 0, 1, set 12, boost. '
                  'Escape. Loaded run with 400 iron plates, cancel a count edit, try iron ore and a shell, clear and use Empty return.')
        if fixture.name == 'transport-shortcuts.lua':
            print('Follow TG_SHORTCUT in demo.log: Ctrl+Shift+G for loader, Ctrl+Shift+M for coil, switch and empty ground, then the postal shortcut. Escape after TG_CANCEL.')
        elif windows:
            print('Click each building four tiles north of the player; use Ctrl+Shift+G over the final junction. Close each window on TG_CLOSE in demo.log. On TG_MAIL select iron plate, reopen its picker and cancel with Escape, close the chest, then right-click to clear after reopening.')
        print('Close Factorio after TG_DELIVERED.', flush=True)
        phase('demo', ['--load-game', scene, '--disable-audio', '--window-size', '1280x720'],
              'TG_DELIVERED')
        if not list((case / 'script-output').glob('*.png')):
            raise RuntimeError('No graphical frames')
        return
    warm = snapshot()
    if mimic_resume:
        def samples(text):
            return [line.split('TG_TRACE ')[1] for line in text.splitlines() if 'TG_TRACE ' in line]

        reference = samples(warm)
        for label in ('waiting', 'blocked', 'recovery', 'partial', 'claimed'):
            saved = cold.with_name(label + '.zip')
            with ZipFile(saved) as save:
                assert save.testzip() is None
            replay = phase(label, ['--test-save', saved, '--test-arg', label, '--test-ticks', '4000'], 'TG_DELIVERED')
            trace = samples(replay)
            assert trace and trace == reference[-len(trace):], f'{mode} {label} diverged after reload'
        scene = case / 'populated.zip'
        shutil.copyfile(saved, scene)
        cold.rename(case / 'continuous.zip')
        startup('cargo-mimics', False)
        snapshot('disabled')
        with ZipFile(cold) as save:
            assert save.testzip() is None
        startup('cargo-mimics', True)
        phase('resumed', ['--test-save', cold, '--test-arg', 'resumed', '--test-ticks', '2100'], 'TG_DELIVERED')
        return
    if fixture.name == 'flumes.lua':
        for tick in (229, 259, 289):
            name = f'partial{tick}'
            phase(name, ['--test-save', cold.with_name(name + '.zip'), '--test-arg', mode,
                         '--test-ticks', '2600'], 'TG_DELIVERED')
    if fixture.name in ('brigade-fluid.lua', 'brigade-recovery.lua', 'courier-recovery.lua'):
        method = 'clockwork-couriers' if fixture.name == 'courier-recovery.lua' else 'mechanical-bucket-brigade'
        with ZipFile(cold) as save:
            assert save.testzip() is None
        original = cold.rename(cold.with_name('active.zip'))
        scene = case / 'disable-input.zip'
        shutil.copyfile(original, scene)
        startup(method, False)
        snapshot('disable')
        with ZipFile(cold) as save:
            assert save.testzip() is None
        for name in ('disabled', 'resumed'):
            startup(method, name == 'resumed')
            phase(name, ['--test-save', cold, '--test-arg', name, '--test-ticks', '120'], 'TG_DELIVERED')
        return
    checkpoints = {ROOT / 'tests/courier-jump.lua': (('flight',), '400'),
                   ROOT / 'tests/organism-resume.lua': (('before', 'after'), '180'),
                   ROOT / 'tests/brigade-direct.lua': (('before', 'after'), '720'),
                   ROOT / 'tests/magnetic.lua': (('send', 'coast', 'catch'), '800'),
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
    if fixture.name == 'quantum-planets.lua' and mode == 'space-age':
        phase('after', ['--test-save', cold.with_name('after.zip'), '--test-arg', mode,
                        '--test-ticks', '19500'], 'TG_DELIVERED')
    ticks = {'mimic-path.lua': '2500', 'mimic-plans.lua': '4000', 'mimic-factory.lua': '180000',
             'quantum-planets.lua': '19500', 'courier-power.lua': '2600', 'courier-queue.lua': '2800', 'flumes.lua': '2500', 'flume-fleet.lua': '3900',
             'flume-wires.lua': '2900', 'biter-saddle.lua': '24500', 'biter-docking.lua': '3200',
             'biters.lua': '3500', 'biter-returns.lua': '4000', 'biter-groups.lua': '3800',
             'organism-factory.lua': '19000'}.get(fixture.name, '800')
    replay = phase('cold', ['--test-save', cold, '--test-arg', mode, '--test-ticks', ticks], 'TG_DELIVERED')
    if fixture.name == 'quantum-planets.lua' and mode == 'space-age':
        scene = case / 'cooling.zip'
        shutil.copyfile(cold.rename(case / 'original.zip'), scene)
        startup('quantum-exchange-chambers', False)
        snapshot('suspended')
        startup('quantum-exchange-chambers', True)
        phase('resumed', ['--test-save', cold, '--test-arg', mode, '--test-ticks', '19500'], 'TG_DELIVERED')
    if automation:
        def ledger(text):
            row, = [line.split('TG_REOPEN ')[1] for line in text.splitlines() if 'TG_REOPEN ' in line]
            return row
        assert ledger(warm) == ledger(replay), 'automation state diverged on reload'
        print(mode, ledger(replay))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('fixture', type=Path, nargs='?', default=ROOT / 'tests/brigade.lua')
    parser.add_argument('--engines', type=Path,
                        default=Path.home() / '.local/share/factorio-engines' / VERSION)
    runs = parser.add_mutually_exclusive_group()
    parser.add_argument('--legacy', type=Path, help='preserved 0.1.1 run directory or released 0.1.2 ZIP')
    runs.add_argument('--demo', action='store_true', help='use the graphical base client')
    runs.add_argument('--demo-space-age', action='store_true', help='use the graphical Space Age client')
    runs.add_argument('--direct-ticks', type=int, help='test a fresh scene without a mid-trip server save')
    args = parser.parse_args()
    if args.legacy and args.legacy.resolve() == ROOT / f"{INFO['name']}_{INFO['version']}.zip":
        parser.error('Store the preceding ZIP outside the build output path')
    root = Path(tempfile.mkdtemp(prefix='tg-smoke-'))
    print(root, flush=True)
    # Concurrent clients and headless replays must not overwrite each other's ZIP.
    archive = build(root)
    demo = args.demo or args.demo_space_age
    profiles = ['space-age' if args.demo_space_age else 'base'] if demo else ['base', 'space-age']
    failures = []
    for mode in profiles:
        engine = args.engines.resolve() / (mode if demo else 'headless')
        result = run(root, engine, args.fixture, archive, mode, demo, args.direct_ticks, args.legacy)
        if args.fixture.name == 'organism-benchmark.lua':
            failures.extend(result)
    if failures:
        raise AssertionError(('idle (no core) overhead exceeds 0.01 ms/tick', failures))


if __name__ == '__main__':
    main()
