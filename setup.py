"""Guide one CLI into check-full-setup. Run with python3 -I from a release checkout."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
VERSION = json.loads((ROOT / 'plugins/ewen-skills/.claude-plugin/plugin.json').read_text())['version']
REPO = 'EwenCheung/skills'
MP = 'ewen-skills'
PLUGIN = MP + '@' + MP
OLD = 'feat/project-1-marketplace'


def heading(text):
    color = sys.stdout.isatty() and 'NO_COLOR' not in os.environ and os.environ.get('TERM') != 'dumb'
    return f'\033[1;36m{text}\033[0m' if color else text


def choose(title, labels):
    print('\n' + heading(title))
    for i, label in enumerate(labels, 1):
        print(f'  {i}   {label}')
    while True:
        answer = input('Choose a number  ›  ').strip()
        if answer in map(str, range(1, len(labels) + 1)):
            return int(answer) - 1
        print('Enter one of the numbers above, or press Ctrl+C to stop.')


def confirm(question):
    return input(question + ' [y/N]  ').strip().lower() in ('y', 'yes')


def run(*cmd, read=False):
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=15 if read else 240,
                                stdin=subprocess.DEVNULL, check=True)
        return result.stdout.strip()
    except (OSError, subprocess.SubprocessError):
        # CLI errors can include credentials, so show only the public action.
        raise SystemExit(f'Could not finish {" ".join(cmd[:3])}. Check your connection and CLI, then rerun setup.') from None


def installed(tool):
    claude = tool == 'claude'
    cli = (tool, 'plugin')
    data = json.loads(run(*cli, 'list', *([] if claude else ['--marketplace', MP]), '--json', read=True))
    plugins = data if claude else data['installed']
    return next((p for p in plugins if p.get('id' if claude else 'pluginId') == PLUGIN
                 and (not claude or p.get('scope') == 'user')), None)


def plan(tool):
    claude = tool == 'claude'
    cli = (tool, 'plugin')
    market = (*cli, 'marketplace')
    rows = json.loads(run(*market, 'list', '--json', read=True))
    if isinstance(rows, dict):
        rows = rows['marketplaces']
    entry = next((r for r in rows if r['name'] == MP), None)
    add = (*cli, 'add', PLUGIN)
    if entry is None:
        if claude:
            return 'Install the Claude Code bundle (9 plugins)', [(*cli, 'install', MP, '--marketplace', REPO)]
        return 'Connect the marketplace and install the Codex setup plugin', [(*market, 'add', REPO), add]

    source = entry.get('marketplaceSource', {}).get('source') if not claude else entry.get('repo')
    if source not in (REPO, 'https://github.com/' + REPO + '.git', 'https://github.com/' + REPO):
        sys.exit('A different source already uses this name. Kept it unchanged. Check with its owner before switching.')
    folder = entry.get('installLocation' if claude else 'root')
    if folder:
        branch = run('git', '-C', folder, 'branch', '--show-current', read=True)
        if not claude and branch == OLD:
            return ('Switch the old Codex registration to main and install the setup plugin. '
                    'Existing plugins stay installed', [(*market, 'remove', MP), (*market, 'add', REPO), add])
        if branch != 'main':
            sys.exit('This checkout uses a custom revision. Kept it unchanged. Review the source before switching.')
    elif not claude:
        sys.exit('Cannot verify this Codex checkout. No changes made.')

    item = installed(tool)
    if item and item.get('version') == VERSION and item.get('enabled', True):
        return f'Already installed · {VERSION}', []
    commands = [(*market, 'update' if claude else 'upgrade', MP)]
    if claude:
        commands.append((*cli, 'update' if item else 'install', PLUGIN))
        if item and not item.get('enabled', True):
            commands.append((*cli, 'enable', PLUGIN))
    elif not item or not item.get('enabled', True):
        commands.append(add)
    current = item.get('version') if item else None
    if current and current != VERSION:
        return f'Update ewen-skills from {current} to {VERSION} and refresh its marketplace', commands
    return 'Refresh this marketplace and enable the setup plugin', commands


def main():
    print(f'\newen-skills   /   {VERSION}                  Ctrl+C to exit')
    tool = ('claude', 'codex')[choose('1 of 3   Where do you work?', ['Claude Code', 'Codex'])]
    for exe in (tool, 'git', 'node'):
        if not shutil.which(exe):
            sys.exit(f'Install {exe} first, then run setup again. No changes made.')
    if int(run('node', '-v', read=True).strip('v').split('.')[0]) < 20:
        sys.exit('Install Node 20 or newer, then run setup again. No changes made.')
    print('Checking your installation…', flush=True)
    info, commands = plan(tool)
    label = 'Claude Code' if tool == 'claude' else 'Codex'
    print('  ' + ('Plan  ·  ' if commands else '') + info)
    if commands:
        print('  Nothing has changed yet.')
    index = choose('2 of 3   Choose your setup', [
        'Fresh Setup          First time here. Add missing essentials.',
        'Keep Existing Setup  Keep my tools and preferences. Fill gaps only.',
        'Clean Setup          Preview old or duplicate plugins. I choose what goes.',
        'Reset Setup          Preview a bundle reinstall. Choose other plugins to remove.',
    ])
    mode = ('fresh', 'keep', 'clean', 'reset')[index]
    title = ('Fresh Setup', 'Keep Existing Setup', 'Clean Setup', 'Reset Setup')[index]
    print('\n' + heading(f'3 of 3   {label}  ·  {title}'))
    if commands:
        if not confirm('Apply the installation plan above?'):
            return print('Stopped before installation. Nothing changed.')
        steps = {'remove': 'Disconnect the old branch', 'add': 'Connect the marketplace',
                 'update': 'Check for updates', 'upgrade': 'Update the marketplace and plugins'}
        for i, cmd in enumerate(commands, 1):
            action = steps[cmd[3]] if cmd[2] == 'marketplace' else 'Set up the plugin'
            print(f'  [{i}/{len(commands)}] {action} …', flush=True)
            run(*cmd)
        item = installed(tool)
        if not item or item.get('version') != VERSION or not item.get('enabled', True):
            sys.exit('The expected plugin version is not active. Restart the CLI and rerun the guide before continuing.')
    prompt = ('/check-full-setup' if tool == 'claude' else '$ewen-skills:check-full-setup') + ' ' + mode
    print(heading(f'\n✓  {label} connected  ·  ewen-skills {VERSION}'))
    if mode in ('clean', 'reset'):
        print('  Next, preview what to keep or remove. You decide before anything goes.')
    else:
        print('  Next, check for missing tools in chat. Your existing setup stays in place.')
    if tool == 'codex':
        print('  If Codex asks, review the ewen-skills startup hook. The chat will check companion plugins.')
    print(f'  If you open {tool} yourself, send this in chat:\n\n  {prompt}\n')
    if confirm(f'Open {label} and start the check now?'):
        os.execvp(tool, [tool, prompt])


if __name__ == '__main__':
    try:
        main()
    except (EOFError, KeyboardInterrupt):
        sys.exit('\nStopped. Rerun setup to check the current state.')
    except (KeyError, ValueError, AttributeError, TypeError):
        sys.exit('Could not read the installed CLI inventory. Check the CLI version and retry.')
