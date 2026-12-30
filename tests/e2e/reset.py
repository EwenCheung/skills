"""Exercise the installed Reset helper in the disposable Docker home."""
import json
from pathlib import Path
import subprocess
import sys

home = Path.home()
assert home.parent == Path('/tmp') and Path('/.dockerenv').exists()
tool = sys.argv[1]
claude = tool == 'claude'
base = home/('.'+tool)
cache = base/'plugins/cache'
bundle = cache/'ewen-skills/ewen-skills'
root = 'ewen-skills@ewen-skills'
old = 'spare@legacy-tools'


def run(*cmd):
    result = subprocess.run(cmd, text=True, capture_output=True, timeout=300)
    assert result.returncode == 0, (cmd, result.stdout, result.stderr)
    return result.stdout


def plugin(*args):
    return run(tool, 'plugin', *args)


def helper(*args):
    script = next(bundle.glob('*/skills/check-full-setup/scripts/cleanup.py'))
    return run('python3', '-I', script, tool, '--reset', *args)


# Route only this repository to the working tree. Keep the CLI, source checks and pins intact.
run('git','config','--global','url.http://127.0.0.1:8765/current.git.insteadOf',
    'https://github.com/EwenCheung/skills.git')
base.mkdir()
if claude:
    plugin('install','ewen-skills','--marketplace','EwenCheung/skills')
else:
    plugin('marketplace','add','EwenCheung/skills')
    plugin('add',root)
    plugin('add','mattpocock-skills@ewen-skills')
version = next(bundle.glob('*/.claude-plugin/plugin.json'))
assert json.loads(version.read_text()) == json.loads(
    run('git','--git-dir=/srv/current.git','show','main:plugins/ewen-skills/.claude-plugin/plugin.json'))
sentinel = version.parents[1]/'stale-sentinel'
sentinel.write_text('old')
personal = base/'skills/my-own/SKILL.md'
personal.parent.mkdir(parents=True)
personal.write_text('keep me')

legacy = home/'legacy'
(legacy/'.claude-plugin').mkdir(parents=True)
(legacy/'.claude-plugin/marketplace.json').write_text(json.dumps(dict(
    name='legacy-tools',owner=dict(name='Example'),plugins=[
        dict(name='spare',source='./spare',description='Disposable test plugin')])))
(legacy/'spare/.claude-plugin').mkdir(parents=True)
(legacy/'spare/.claude-plugin/plugin.json').write_text('{"name":"spare","version":"1.0.0"}')
(legacy/'spare/skills/spare').mkdir(parents=True)
(legacy/'spare/skills/spare/SKILL.md').write_text('---\nname: spare\ndescription: Test\n---\nHello')
plugin('marketplace','add',str(legacy))
plugin('install' if claude else 'add',old)
# Another installed plugin is deliberately left out of the approved list.
other = home/'other'
run('cp','-R',legacy,other)
catalog = other/'.claude-plugin/marketplace.json'
catalog.write_text(catalog.read_text().replace('legacy-tools','other-tools'))
plugin('marketplace','add',str(other))
plugin('install' if claude else 'add','spare@other-tools')
preview = helper()
assert 'review\t'+old in preview and 'reinstall\t'+root in preview, preview
assert not (home/'.config/ewen-skills/backups').exists()
selection = ['--remove',old]
plan = helper(*selection)
assert 'remove\t'+old in plan and sentinel.exists()
print('Preview kept all files and registrations, no backup yet.',flush=True)
result = helper(*selection,'--apply',plan.split('plan\t')[1].strip())
print(result,flush=True)
backup = Path(result.split('backup\t')[1].splitlines()[0])
assert backup.stat().st_mode & 0o777 == 0o700
saved = json.loads((backup/'plugins.json').read_text())['plugins']
assert set(saved) == {line.split('\t')[1] for line in plan.splitlines()
                      if line.startswith(('reinstall\t','remove\t'))}
assert next(backup.rglob('stale-sentinel')).read_text() == 'old'
assert not list(bundle.rglob('stale-sentinel')) and personal.read_text() == 'keep me'
after = helper()
assert 'review\tspare@other-tools' in after, after
assert old not in after and after.count('reinstall\t') == (9 if claude else 8), after
assert 'Verified ' + ('9/9' if claude else '8/8') in result
doctor = next(bundle.glob('*/skills/check-full-setup/scripts/check.sh'))
report = run('bash',doctor,'--'+tool,'--quick')
assert 'fix\t'+tool+'\t' not in report, report
# Separate approval for this now-empty test marketplace, then native recovery.
(backup/'source.txt').write_text(str(legacy))
plugin('marketplace','remove',*(['--scope','user'] if claude else []),'legacy-tools')
if claude:
    # --scope user removes only the declaration. The shared marketplace cache may remain.
    assert 'legacy-tools' not in json.loads((base/'settings.json').read_text()).get('extraKnownMarketplaces',{})
else:
    assert 'legacy-tools' not in plugin('marketplace','list','--json')
plugin('marketplace','add',(backup/'source.txt').read_text())
if claude:
    assert 'legacy-tools' in json.loads((base/'settings.json').read_text())['extraKnownMarketplaces']
plugin('install' if claude else 'add',old)
assert 'review\t'+old in helper()
print('Fresh bundle, old file only in backup, personal skill intact, source and old plugin restored.')
