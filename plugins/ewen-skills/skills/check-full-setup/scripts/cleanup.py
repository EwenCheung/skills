"""Preview Clean or Reset. Only --backup and --reset --apply write."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve()
MANIFEST = HERE.parents[3]/'.claude-plugin/plugin.json'
PLUGIN = json.loads(MANIFEST.read_text())
BUNDLE = ['ewen-skills', *PLUGIN['dependencies']]
MARKET = 'ewen-skills'
REPO = 'EwenCheung/skills'
RETIRED = set(re.search(r'^RETIRED="([^"]+)"', HERE.with_name('check.sh').read_text(), re.M)[1].split())
ID = re.compile(r'[a-zA-Z0-9][a-zA-Z0-9._-]*@[a-zA-Z0-9][a-zA-Z0-9._-]*')


def inventory(tool, home):
    if tool == 'codex':
        import tomllib
        return tomllib.loads((home/'config.toml').read_text()).get('plugins', {})
    registry = json.loads((home/'plugins/installed_plugins.json').read_text())['plugins']
    settings = home/'settings.json'
    enabled = json.loads(settings.read_text()).get('enabledPlugins', {}) if settings.exists() else {}
    return {pid: {'enabled': enabled.get(pid), 'user': rows[0]}
            if len(rows) == 1 and rows[0]['scope'] == 'user' else None
            for pid, rows in registry.items()}


def skills(folder):
    # Folder names are hints only. Never follow links or execute plugin files.
    names = set()
    for path, dirs, files in os.walk(folder):
        dirs[:] = [d for d in dirs if not d.startswith('.') and d != 'node_modules']
        name = Path(path).name
        if 'SKILL.md' in files and re.fullmatch(r'[a-z0-9_-]+', name):
            names.add(name)
    return names


def inspect(tool, home, reset, remove):
    cache = home/'plugins/cache'
    records = inventory(tool, home)
    bundle = [name+'@'+MARKET for name in BUNDLE if tool == 'claude' or name != 'codex']
    own = set() if reset else set().union(*(skills(cache/MARKET/name) for name in BUNDLE))
    choices = {}
    rows = []
    for pid, record in sorted(records.items()):
        if not ID.fullmatch(pid) or record is None:
            continue
        name, market = pid.split('@')
        if (market in ('builtin','synced','managed','org','claude-plugins-official') or
                market.startswith(('openai-', 'chatgpt-')) or market.endswith('-remote')):
            continue
        if market == MARKET and name not in RETIRED and not (reset and pid in bundle):
            continue
        folder = cache/market/name
        if (folder.resolve() != folder or not folder.is_dir() or
                not any(folder.iterdir()) or any(child.is_symlink() for child in folder.iterdir())):
            rows.append(('keep', pid, 'cache unavailable or linked'))
            continue
        if tool == 'claude':
            installed = Path(record['user']['installPath'])
            if installed.parent.resolve() != folder or installed.is_symlink() or not installed.is_dir():
                rows.append(('keep', pid, 'custom or missing install location'))
                continue
        choices[pid] = (folder, record)
        if pid in bundle:
            rows.append(('reinstall', pid, 'bundle'))
            continue
        if market == MARKET:
            reason = 'retired'
        elif name+'@'+MARKET in bundle:
            reason = 'same plugin name'
        elif reset:
            reason = 'independent'
        else:
            overlap = sorted(own & skills(folder))
            if not overlap:
                rows.append(('keep', pid, 'independent'))
                del choices[pid]
                continue
            reason = 'possible skill overlap: ' + ', '.join(overlap[:6])
        rows.append(('remove' if pid in remove else 'review', pid, reason))
    if reset:
        for pid in bundle:
            if pid not in records:
                rows.append(('install', pid, 'missing'))
            elif pid not in choices:
                sys.exit('Cannot safely reinstall '+pid+'. Check scope and cache first.')
        if not set(remove) <= choices.keys() - set(bundle):
            sys.exit('Selection changed or protected. Refresh the preview.')
    # Bind consent to this tool, version, selection and current registrations.
    state = [tool, str(home), PLUGIN, records, rows, remove,
             [(pid, folder.stat().st_mtime_ns) for pid,(folder,_) in choices.items()]]
    token = hashlib.sha256(json.dumps(state, sort_keys=True, default=str).encode()).hexdigest()
    return rows, choices, bundle, token


def backup(tool, choices, ids):
    os.umask(0o077)
    base = Path.home()/'.config/ewen-skills/backups'
    base.mkdir(parents=True, exist_ok=True)
    dest = Path(tempfile.mkdtemp(prefix=tool+'-', dir=base))
    selected = {}
    for pid in dict.fromkeys(ids):
        folder, record = choices[pid]
        shutil.copytree(folder, dest/'cache'/folder.parent.name/folder.name, symlinks=True)
        selected[pid] = record
    # Write the index last. An interrupted backup is never a valid removal checkpoint.
    (dest/'plugins.json').write_text(json.dumps({'tool':tool,'plugins':selected}, indent=2))
    if json.loads((dest/'plugins.json').read_text())['plugins'].keys() != selected.keys():
        sys.exit('Incomplete backup. Nothing removed.')
    return dest


def run(*cmd):
    try:
        return subprocess.run(cmd, check=True, cwd=Path.home(), stdin=subprocess.DEVNULL,
                              capture_output=True, text=True, timeout=240).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        sys.exit('Stopped at '+ ' '.join(cmd) + '. Check the installation before continuing.')


def check_source(tool):
    data = json.loads(run(tool,'plugin','marketplace','list','--json'))
    markets = data if tool == 'claude' else data['marketplaces']
    matches = [m for m in markets if m['name'] == MARKET]
    if len(matches) != 1:
        sys.exit('Cannot verify the marketplace. Check setup first.')
    market = matches[0]
    source = market.get('repo') if tool == 'claude' else market['marketplaceSource']['source']
    if source not in (REPO, 'https://github.com/'+REPO, 'https://github.com/'+REPO+'.git'):
        sys.exit('Custom marketplace source. Keep it and check with its owner.')
    root = Path(market['installLocation' if tool == 'claude' else 'root'])
    if run('git','-C',str(root),'branch','--show-current') != 'main':
        sys.exit('Custom marketplace branch. Check setup first.')
    if json.loads((root/'plugins/ewen-skills/.claude-plugin/plugin.json').read_text()) != PLUGIN:
        sys.exit('Marketplace and installed plugin differ. Update and restart first.')


def native_inventory(tool, market=MARKET):
    flags = [] if tool == 'claude' else ['--marketplace', market]
    data = json.loads(run(tool,'plugin','list',*flags,'--json'))
    if tool == 'claude':
        return {p['id']:p for p in data if p['scope']=='user'}
    return {p['pluginId']:p for p in data['installed']}


def verify(tool, bundle):
    plugins = native_inventory(tool)
    for pid in bundle:
        item = plugins.get(pid, {})
        if not item.get('enabled') or item.get('errors') or (
                pid == bundle[0] and item.get('version') != PLUGIN['version']):
            sys.exit('Could not verify '+pid+'. Check setup before continuing.')


def reset(tool, home, choices, bundle, token, remove):
    check_source(tool)
    installed = [pid for pid in bundle if pid in choices]
    current = native_inventory(tool)
    if set(installed) != current.keys() & set(bundle):
        sys.exit('CLI and user registry disagree. Check setup first.')
    if bundle[0] in current and current[bundle[0]].get('version') != PLUGIN['version']:
        sys.exit('Active plugin version differs. Update and restart before Reset.')
    if tool == 'codex':
        # The bundled inventory says nothing about policy in a different marketplace.
        for market in {pid.split('@')[1] for pid in remove} - {MARKET}:
            for pid, item in native_inventory(tool, market).items():
                if pid.endswith('@'+market):
                    current[pid] = item
        for pid in installed + remove:
            if current.get(pid, {}).get('installPolicy') != 'AVAILABLE':
                sys.exit('Managed or unknown installation policy for '+pid+'. Keep it and refresh the preview.')
    dest = backup(tool, choices, installed + remove)
    print('backup', dest, sep='\t', flush=True)
    if inspect(tool, home, True, remove)[-1] != token:
        sys.exit('Inventory changed during backup. Refresh the preview.')

    def uninstall(pid):
        if inventory(tool, home).get(pid) != choices[pid][1]:
            sys.exit('Registration changed. Keep remaining plugins and refresh the preview.')
        if tool == 'claude':
            run(tool,'plugin','uninstall','--scope','user','--keep-data',pid)
        else:
            run(tool,'plugin','remove',pid)
        if pid in inventory(tool, home):
            sys.exit('Still registered: '+pid+'. Stopped.')
        print('removed',pid,sep='\t',flush=True)

    # Never prune dependencies. Claude leaves companions installed after removing the root.
    for pid in installed:
        uninstall(pid)
    if tool == 'claude':
        run(tool,'plugin','install',bundle[0])
    else:
        for pid in bundle:
            run(tool,'plugin','add',pid)
    verify(tool, bundle)
    for pid in remove:
        uninstall(pid)
    if remove:
        verify(tool, bundle)
    print(f'Verified {len(bundle)}/{len(bundle)} plugins. Restart and check again.')


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument('tool', choices=['claude','codex'])
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--backup', nargs='+', metavar='PLUGIN@MARKETPLACE')
    modes.add_argument('--reset', action='store_true')
    parser.add_argument('--remove', nargs='+', default=[], metavar='PLUGIN@MARKETPLACE')
    parser.add_argument('--apply', metavar='PLAN')
    args = parser.parse_args()
    if (args.apply is not None or args.remove) and not args.reset:
        parser.error('--apply and --remove require --reset')
    key = 'CODEX_HOME' if args.tool == 'codex' else 'CLAUDE_CONFIG_DIR'
    home = Path(os.environ.get(key) or Path.home()/('.'+args.tool)).resolve()
    remove = sorted(set(args.remove))
    rows, choices, bundle, token = inspect(args.tool, home, args.reset, remove)
    if args.backup:
        if not set(args.backup) <= choices.keys():
            sys.exit('Selection changed or protected. Refresh the preview. No backup made.')
        print(backup(args.tool, choices, args.backup))
    elif args.apply is not None:
        if args.apply != token:
            sys.exit('Plan changed. Refresh the preview. Nothing removed.')
        reset(args.tool, home, choices, bundle, token, remove)
    else:
        for row in rows:
            print(*row, sep='\t')
        if args.reset:
            print('plan',token,sep='\t')
        elif not rows:
            print('No user plugin candidates in the local registry.')


if __name__ == '__main__':
    try:
        main()
    except (ImportError, OSError, ValueError, KeyError, TypeError, AttributeError, shutil.Error):
        sys.exit('Setup stopped. Check Python, registry and cache access. If a backup was printed, verify progress before recovery.')
