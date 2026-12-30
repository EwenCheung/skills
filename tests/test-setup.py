"""Exercise the public launcher with disposable CLI state and no network."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


VERSION = json.loads((ROOT/'plugins/ewen-skills/.claude-plugin/plugin.json').read_text())['version']


class Setup(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        node = self.home / 'node'
        node.write_text('#!/bin/sh\necho v22.0.0\n')
        node.chmod(0o700)
        for tool in ('claude', 'codex'):
            cli = self.home / tool
            cli.write_text('''#!/bin/sh
echo "$*" >> "$HOME/log"
case "$*" in
  "plugin marketplace list --json") echo "$MARKETS";;
  "plugin list"*) if [ -f "$HOME/added" ]; then echo "$AFTER"; else echo "$PLUGINS"; fi;;
  "plugin add "*|"plugin install "*) touch "$HOME/added";;
  "plugin marketplace add EwenCheung/skills") exit "${FAIL_ADD:-0}";;
esac
''')
            cli.chmod(0o700)
        self.env = dict(HOME=str(self.home), PATH=f'{self.home}:/usr/bin:/bin',
                        MARKETS='{"marketplaces":[]}', PLUGINS='{"installed":[]}')

    def launch(self, answers):
        plugin = dict(enabled=True, version=VERSION, scope="user", id="ewen-skills@ewen-skills",
                      pluginId="ewen-skills@ewen-skills")
        self.env.setdefault('AFTER', json.dumps([plugin] if answers.startswith('1') else {'installed':[plugin]}))
        run = subprocess.run([sys.executable, '-I', str(ROOT/'setup.py')], env=self.env,
                             text=True, input=answers, capture_output=True, timeout=15)
        self.assertNotIn('Traceback', run.stderr)
        self.assertNotIn('secret-value', run.stdout + run.stderr)
        return run, (self.home/'log').read_text() if (self.home/'log').exists() else ''

    def test_fresh(self):
        run, calls = self.launch('2\n1\ny\nn\n')
        self.assertEqual(run.returncode, 0, run.stdout)
        self.assertIn('plugin marketplace add EwenCheung/skills', calls)
        self.assertIn('plugin add ewen-skills@ewen-skills', calls)
        self.assertIn('$ewen-skills:check-full-setup fresh', run.stdout)

    def test_reset_only_opens_preview(self):
        run, calls = self.launch('2\n4\ny\ny\n')
        self.assertEqual(run.returncode, 0, run.stdout)
        self.assertEqual(calls.splitlines()[-1], '$ewen-skills:check-full-setup reset')
        self.assertNotIn('remove', calls)
        self.assertNotIn('--apply', calls)

    def test_keep(self):
        self.env.update(MARKETS='[]', PLUGINS='[]')
        run, calls = self.launch('1\n2\ny\nn\n')
        self.assertEqual(run.returncode, 0, run.stdout)
        self.assertIn('plugin install ewen-skills --marketplace EwenCheung/skills', calls)
        self.assertNotIn('remove', calls)
        self.assertIn('/check-full-setup keep', run.stdout)
        self.assertIn('Claude Code  ·  Keep Existing Setup', run.stdout)

    def test_cancel_or_custom(self):
        _, calls = self.launch('2\n3\nn\n')
        self.assertNotIn('plugin marketplace add', calls)
        self.env.update(MARKETS=json.dumps({'marketplaces':[{'name':'ewen-skills','marketplaceSource':{'source':'secret-value'}}]}))
        run, calls = self.launch('2\n3\ny\nn\n')
        self.assertNotEqual(run.returncode, 0)
        self.assertNotIn('plugin marketplace remove', calls)

    def test_incomplete_install_stops_before_chat(self):
        self.env.update(AFTER='{"installed":[]}')
        run, calls = self.launch('2\n1\ny\ny\n')
        self.assertNotEqual(run.returncode,0)
        self.assertNotIn('check-full-setup', calls)

    def test_chat_handoff(self):
        run, calls = self.launch('2\n3\ny\ny\n')
        self.assertEqual(run.returncode, 0)
        self.assertEqual(calls.splitlines()[-1], '$ewen-skills:check-full-setup clean')

    def test_existing(self):
        self.env.update(MARKETS='[{"name":"ewen-skills","source":"github","repo":"EwenCheung/skills"}]',
                        PLUGINS='[{"id":"ewen-skills@ewen-skills","scope":"user","enabled":true,"version":"VERSION"}]'.replace('VERSION',VERSION))
        run, calls = self.launch('1\n3\nn\n')
        self.assertEqual(run.returncode, 0, run.stdout)
        self.assertNotIn('plugin install', calls)
        self.assertIn('/check-full-setup clean', run.stdout)

if __name__ == '__main__':
    unittest.main()
