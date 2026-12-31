"""Verify the optional account downloads against the Marketplace rules."""
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / "plugins/ewen-skills"


class Flow(unittest.TestCase):
    def test_optional_downloads_follow_quick_start(self):
        readme = (ROOT / "README.md").read_text()
        main, details, optional = readme.rpartition("<details>")
        self.assertTrue(details and optional.rstrip().endswith("</details>"))
        self.assertIn("## Try it", main)
        self.assertNotIn(".zip", main.lower())
        self.assertIn("Chat + Code", optional.split("</summary>")[0])
        for platform, host in (("claude", "claude.ai"), ("chatgpt", "chatgpt.com")):
            self.assertIn(f"(flow/packages/ewen-flow-{platform}.zip?raw=true)", optional)
            self.assertIn(f"(https://{host}/plugins)", optional)

    def test_references_exist_and_stay_neutral(self):
        # What the rules say is guarded by tests/test-safety.py.
        hook = subprocess.run(["bash", PLUGIN / "hooks/session-start.sh"], check=True, text=True, capture_output=True).stdout
        paths = re.findall(r"/[^\s\"\\]+\.md", json.loads(hook)["hookSpecificOutput"]["additionalContext"])
        self.assertTrue(any(p.endswith("references/ownership.md") for p in paths))
        for path in paths:
            self.assertTrue(Path(path).is_file(), f"The startup text names a missing file: {path}")
        for path in (PLUGIN / "skills").rglob("*.md"):
            if "evals" in path.parts:
                continue
            text = path.read_text()
            self.assertNotRegex(text, r"(?i)\.(?:claude|codex)/worktrees/|HANDOVER\.md")
            for link in re.findall(r"\]\(([^)#:]+\.md)\)", text):
                self.assertTrue((path.parent / link).is_file(), f"{path}: broken link {link}")

    def test_parallel_work_needs_no_reference_file(self):
        lead = (PLUGIN / "skills/orchestration/SKILL.md").read_text()
        section = lead.split("## Work in parallel")[1].split("\n## ")[0]
        for part in ("git worktree add", "git update-ref --stdin", "**Start.**", "test command", "**Integrate.**",
                     "**When something is refused.**", "**Clean up.**", "Project ownership rule"):
            self.assertIn(part, section)

    def test_account_packages(self):
        with TemporaryDirectory() as directory:
            output = Path(directory)
            command = [sys.executable, "-I", ROOT / "flow/build.py", output]
            subprocess.run(command, check=True)
            version = json.loads((PLUGIN / ".claude-plugin/plugin.json").read_text())["version"]
            shared = [(PLUGIN / name).read_text().strip() for name in ("core.md", "routing.md")]
            skills = []
            for platform, folder in (("claude", ".claude-plugin"), ("chatgpt", ".codex-plugin")):
                archive = output / f"ewen-flow-{platform}.zip"
                download = ROOT / "flow/packages" / archive.name
                self.assertTrue(download.is_file(), f"Missing download: {download.name}")
                self.assertEqual(download.read_bytes(), archive.read_bytes(), "Run python3 -I flow/build.py")
                manifest = folder + "/plugin.json"
                with ZipFile(archive) as z:
                    self.assertCountEqual(z.namelist(), [manifest, "README.md", "skills/flow/SKILL.md"])
                    info = json.loads(z.read(manifest))
                    self.assertEqual(info["name"], "ewen-flow")
                    self.assertEqual(info["version"], version)
                    self.assertFalse(set(info) & {"hooks", "mcpServers", "dependencies", "apps"})
                    skill = z.read("skills/flow/SKILL.md").decode()
                    self.assertIn("Willow-" + version, (ROOT / "docs/flow.md").read_text())
                    self.assertIn("Willow-" + version, skill.split("\n---\n", 1)[0])
                    self.assertTrue(skill.startswith("---\nname: flow\ndescription: "))
                    self.assertEqual(skill.split("\n---\n", 1)[1].strip(), "\n\n".join(shared))
                    skills.append(skill)
            self.assertEqual(*skills)
            for local_only in ("## Local tools", "coding-style", "/check-full-setup", "## Herdr App"):
                self.assertNotIn(local_only, skills[0])
            before = {p.name: p.read_bytes() for p in output.iterdir()}
            subprocess.run(command, check=True)
            self.assertEqual(before, {p.name: p.read_bytes() for p in output.iterdir()})


if __name__ == "__main__":
    unittest.main()
