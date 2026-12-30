"""Run Clean and Reset against fake user registries and caches. No real CLI changes."""
import json
from pathlib import Path
import os
import subprocess
import sys
import shutil
import tempfile
import unittest

PYTHON = next((shutil.which(f'python3.{n}') for n in range(14,10,-1)
               if shutil.which(f'python3.{n}')),sys.executable) if sys.version_info < (3,11) else sys.executable
SCRIPT = Path(__file__).resolve().parents[1]/'plugins/ewen-skills/skills/check-full-setup/scripts/cleanup.py'
COPY = 'mattpocock-skills@original'
BUNDLE = 'mattpocock-skills@ewen-skills'
OLD = 'working-with-agent@ewen-skills'


class Clean(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        for tool in ('claude', 'codex'):
            base = self.home/('.'+tool)
            records = {}
            for pid in [COPY, BUNDLE, OLD, 'other@original', 'project@original', 'mattpocock-skills@openai-bundled',
                        'test@synced', 'test@claude-plugins-official', 'test@created-by-me-remote']:
                name, market = pid.split('@')
                cache = base/'plugins/cache'/market/name/'1.0'
                cache.mkdir(parents=True)
                (cache/'file').write_text('saved code')
                records[pid] = [dict(scope='project' if name == 'project' else 'user', installPath=str(cache))]
            if tool == 'claude':
                (base/'plugins/installed_plugins.json').write_text(json.dumps({'plugins':records}))
                (base/'settings.json').write_text('{"env":{"KEY":"planted-secret"}}')
            else:
                (base/'config.toml').write_text('token="planted-secret"\n'+''.join(
                    f'[plugins."{pid}"]\nenabled = true\n' for pid in records if pid != 'project@original'))

    def call(self, tool, *args):
        p = subprocess.run([PYTHON,'-I',str(SCRIPT),tool,*args], text=True,
                           env={'HOME':str(self.home), 'PATH':str(self.home) + ':/usr/bin:/bin'}, capture_output=True, timeout=10)
        self.assertNotIn('planted-secret', p.stdout+p.stderr)
        return p

    def test_reset_preview_and_guardrails(self):
        for tool in ('claude','codex'):
            before = set(self.home.rglob('*'))
            preview = self.call(tool, '--reset')
            self.assertEqual(preview.returncode, 0, preview.stderr)
            self.assertEqual(before, set(self.home.rglob('*')))
            for row in ('reinstall\t'+BUNDLE, 'install\tewen-skills@ewen-skills',
                        'review\tother@original', 'review\t'+OLD, 'review\t'+COPY):
                self.assertIn(row, preview.stdout)
            token = preview.stdout.split('plan\t')[1].strip()
            for pid in ('project@original', 'test@synced', 'test@created-by-me-remote',
                        'test@claude-plugins-official','mattpocock-skills@openai-bundled', BUNDLE):
                self.assertNotIn('review\t'+pid, preview.stdout)
                p = self.call(tool,'--reset','--apply',token,'--remove',pid)
                self.assertIn('protected',p.stderr)
            (self.home/('.'+tool)/'plugins/cache/original/other/1.0').rename(self.home/tool)
            p = self.call(tool,'--reset','--apply',token)
            self.assertIn('changed',p.stderr)
            self.assertFalse((self.home/'.config').exists())

    def test_reset_rejects_selection_changes_and_custom_source(self):
        cli = self.home/'codex'
        cli.write_text("""#!/bin/sh
echo "$*" >> "$HOME/calls"
echo '{"marketplaces":[{"name":"ewen-skills","marketplaceSource":{"source":"planted-secret"}}]}'
""")
        cli.chmod(0o700)
        token = self.call('codex','--reset').stdout.split('plan\t')[1].strip()
        p = self.call('codex','--reset','--apply',token,'--remove',COPY)
        self.assertIn('changed',p.stderr)
        self.assertFalse((self.home/'calls').exists())
        p = self.call('codex','--reset','--apply',token)
        self.assertIn('Custom marketplace',p.stderr)
        self.assertEqual((self.home/'calls').read_text().strip(),'plugin marketplace list --json')
        self.assertFalse((self.home/'.config').exists())

    def test_reset_checks_active_version_and_managed_extras_before_backup(self):
        main = 'ewen-skills@ewen-skills'
        version = json.loads((SCRIPT.parents[3]/'.claude-plugin/plugin.json').read_text())['version']
        (self.home/'.codex/plugins/cache/ewen-skills/ewen-skills/1.0').mkdir(parents=True)
        with (self.home/'.codex/config.toml').open('a') as config:
            config.write(f'[plugins."{main}"]\nenabled = true\n')
        git = self.home/'git'
        git.write_text('#!/bin/sh\necho main\n')
        git.chmod(0o700)
        cli = self.home/'codex'
        for active, policy, error in [('99.0.0','AVAILABLE','version'), (version,'INSTALLED_BY_DEFAULT','policy'),
                                      (version,None,'policy')]:
            with self.subTest(active=active, policy=policy):
                markets = {'marketplaces':[{'name':'ewen-skills', 'root':str(SCRIPT.parents[5]),
                                            'marketplaceSource':{'source':'EwenCheung/skills'}}]}
                own = {'installed':[dict(pluginId=pid, version=active, installPolicy='AVAILABLE')
                                    for pid in [main,BUNDLE]]}
                extra = {'installed':[dict(pluginId=COPY,installPolicy=policy)]}
                cli.write_text(f"""#!/bin/sh
case "$*" in
  'plugin marketplace list --json') echo '{json.dumps(markets)}';;
  'plugin list --marketplace ewen-skills --json') echo '{json.dumps(own)}';;
  'plugin list --marketplace original --json') echo '{json.dumps(extra)}';;
  *) touch "$HOME/mutated"; exit 1;;
esac
""")
                cli.chmod(0o700)
                args = ['codex','--reset','--remove',COPY]
                token = self.call(*args).stdout.split('plan\t')[1].strip()
                p = self.call(*args,'--apply',token)
                self.assertNotEqual(p.returncode,0)
                self.assertIn(error,p.stderr)
                self.assertFalse((self.home/'mutated').exists())
                self.assertFalse((self.home/'.config').exists())

    def test_failed_reinstall_keeps_extras_and_backup(self):
        cli = self.home/'claude'
        cli.write_text(f"""#!/bin/sh
echo "$*" >> "$HOME/calls"
case "$*" in
  'plugin marketplace list --json')
    echo '[{{"name":"ewen-skills","repo":"EwenCheung/skills","installLocation":"{SCRIPT.parents[5]}"}}]';;
  'plugin list --json') echo '[{{"id":"{BUNDLE}","scope":"user","enabled":true}}]';;
  'plugin uninstall --scope user --keep-data {BUNDLE}')
    '{PYTHON}' -I -c 'import json,pathlib
p=pathlib.Path.home()/".claude/plugins/installed_plugins.json"
r=json.loads(p.read_text())
del r["plugins"]["{BUNDLE}"]
p.write_text(json.dumps(r))';;
  *) echo planted-secret >&2; exit 1;;
esac
""")
        cli.chmod(0o700)
        git = self.home/'git'
        git.write_text('#!/bin/sh\necho main\n')
        git.chmod(0o700)
        args = ['claude','--reset','--remove',COPY]
        token = self.call(*args).stdout.split('plan\t')[1].strip()
        p = self.call(*args,'--apply',token)
        self.assertNotEqual(p.returncode,0)
        self.assertIn('Stopped at claude plugin install',p.stderr)
        self.assertNotIn(COPY,(self.home/'calls').read_text())
        self.assertIn(COPY,self.call('claude','--reset').stdout)
        backup = Path(p.stdout.split('backup\t')[1].splitlines()[0])
        self.assertEqual(set(json.loads((backup/'plugins.json').read_text())['plugins']),{COPY,BUNDLE})
        self.assertEqual(len(list(backup.rglob('file'))),2)

    def test_mixed_scope_blocks_reset(self):
        path = self.home/'.claude/plugins/installed_plugins.json'
        data = json.loads(path.read_text())
        data['plugins'][BUNDLE].append(dict(scope='project'))
        path.write_text(json.dumps(data))
        p = self.call('claude','--reset')
        self.assertNotEqual(p.returncode,0)
        self.assertIn(BUNDLE,p.stderr)
        self.assertNotIn('plan',p.stdout)

    def test_preview_and_backup(self):
        for tool in ('claude','codex'):
            before = set(self.home.rglob('*'))
            p = self.call(tool)
            self.assertEqual(p.returncode,0,p.stderr)
            self.assertEqual(before,set(self.home.rglob('*')))
            for pid in (COPY, OLD): self.assertIn(pid,p.stdout)
            for pid in (BUNDLE,'project@original','@openai-bundled'): self.assertNotIn(pid,p.stdout)
            self.assertIn('other@original',p.stdout)
            p = self.call(tool,'--backup',COPY,OLD)
            self.assertEqual(p.returncode,0,p.stderr)
            backup = Path(p.stdout.strip())
            self.assertEqual(backup.stat().st_mode & 0o777,0o700)
            self.assertEqual(len(list(backup.rglob('file'))),2)
            self.assertNotIn('planted-secret',(backup/'plugins.json').read_text())
            self.assertIn(COPY,self.call(tool).stdout)

    def test_cache_links_and_missing_sources(self):
        folder = self.home/'.codex/plugins/cache/original/mattpocock-skills'
        folder.rename(self.home/'external')
        folder.symlink_to(self.home/'external')
        self.assertNotEqual(self.call('codex','--backup',COPY).returncode,0)
        (self.home/'.claude/plugins/cache/original/mattpocock-skills/1.0').rename(self.home/'moved')
        self.assertNotEqual(self.call('claude','--backup',COPY).returncode,0)
        self.assertIn('keep',self.call('codex').stdout)
        self.assertFalse((self.home/'.config').exists())

    def test_refuse_unapproved_scope(self):
        for tool in ('claude','codex'):
            for pid in (BUNDLE,'other@original','project@original','x@../bad','mattpocock-skills@openai-bundled'):
                self.assertNotEqual(self.call(tool,'--backup',COPY,pid).returncode,0)
        self.assertFalse((self.home/'.config').exists())

if __name__ == '__main__':
    unittest.main()
