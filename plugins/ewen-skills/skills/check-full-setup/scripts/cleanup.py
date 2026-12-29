"""Local Clean Setup inventory. Only --backup writes, never uninstalls."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import sys
import tempfile

HERE = Path(__file__).resolve()
MANIFEST = HERE.parents[3]/'.claude-plugin/plugin.json'
BUNDLE = {'ewen-skills', *json.loads(MANIFEST.read_text())['dependencies']}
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
            for pid, rows in registry.items() if len(rows) == 1 and rows[0]['scope'] == 'user'}


def skills(folder):
    # Folder names are hints only. Never follow links or execute plugin files.
    names = set()
    for path, dirs, files in os.walk(folder):
        dirs[:] = [d for d in dirs if not d.startswith('.') and d != 'node_modules']
        name = Path(path).name
        if 'SKILL.md' in files and re.fullmatch(r'[a-z0-9_-]+', name):
            names.add(name)
    return names


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('tool', choices=['claude','codex'])
    parser.add_argument('--backup', nargs='+', metavar='PLUGIN@MARKETPLACE')
    args = parser.parse_args()
    key = 'CODEX_HOME' if args.tool == 'codex' else 'CLAUDE_CONFIG_DIR'
    home = Path(os.environ.get(key) or Path.home()/('.'+args.tool)).resolve()
    cache = home/'plugins/cache'
    records = inventory(args.tool, home)
    own = set().union(*(skills(cache/'ewen-skills'/name) for name in BUNDLE))
    choices = {}
    rows = []
    for pid, record in sorted(records.items()):
        if not ID.fullmatch(pid):
            continue
        name, market = pid.split('@')
        if market in ('builtin','synced','chatgpt-global') or market.startswith('openai-'):
            continue
        if market == 'ewen-skills' and name not in RETIRED:
            continue
        folder = cache/market/name
        if folder.resolve() != folder or not folder.is_dir():
            rows.append(('keep', pid, 'cache unavailable or linked'))
            continue
        if args.tool == 'claude':
            installed = Path(record['user']['installPath'])
            if installed.parent.resolve() != folder or installed.is_symlink() or not installed.is_dir():
                rows.append(('keep', pid, 'custom or missing install location'))
                continue
        if market == 'ewen-skills':
            reason = 'retired'
        elif name in BUNDLE - ({'codex'} if args.tool == 'codex' else set()):
            reason = 'same plugin name'
        else:
            overlap = sorted(own & skills(folder))
            if not overlap:
                rows.append(('keep', pid, 'independent'))
                continue
            reason = 'possible skill overlap: ' + ', '.join(overlap[:6])
        rows.append(('review', pid, reason))
        choices[pid] = (folder, record)
    if not args.backup:
        for row in rows:
            print(*row, sep='\t')
        if not rows:
            print('No user plugin candidates in the local registry.')
        return

    if not set(args.backup) <= choices.keys():
        sys.exit('Selection changed or protected. Refresh the preview. No backup made.')
    os.umask(0o077)
    base = Path.home()/'.config/ewen-skills/backups'
    base.mkdir(parents=True, exist_ok=True)
    dest = Path(tempfile.mkdtemp(prefix=args.tool+'-', dir=base))
    selected = {}
    for pid in dict.fromkeys(args.backup):
        folder, record = choices[pid]
        shutil.copytree(folder, dest/'cache'/folder.parent.name/folder.name, symlinks=True)
        selected[pid] = record
    # Write the index last. An interrupted backup is never a valid removal checkpoint.
    (dest/'plugins.json').write_text(json.dumps({'tool':args.tool,'plugins':selected}, indent=2))
    print(dest)


if __name__ == '__main__':
    try:
        main()
    except (ImportError, OSError, ValueError, KeyError, TypeError, AttributeError, shutil.Error):
        sys.exit('Clean Setup incomplete. Check Python, registry and cache access. Keep all plugins.')
