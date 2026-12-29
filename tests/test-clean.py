"""Run Clean Setup against fake user registries and caches. No real CLI changes."""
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
            for pid in [COPY, BUNDLE, OLD, 'other@original', 'project@original', 'mattpocock-skills@openai-bundled']:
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
                           env={'HOME':str(self.home)}, capture_output=True, timeout=10)
        self.assertNotIn('planted-secret', p.stdout+p.stderr)
        return p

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
