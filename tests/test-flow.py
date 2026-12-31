"""Verify the optional account downloads against the Marketplace rules."""
import json
from pathlib import Path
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

    def test_ownership_reaches_code_and_both_chat_packages(self):
        # The two packages and startup hook independently check inclusion of this same source.
        core = (PLUGIN / "core.md").read_text()
        self.assertIn("Use task-based branch, worktree and PR names.", core)
        self.assertIn(
            "Never credit an assistant, model or provider as creator, author, committer, co-author "
            "or contributor in code, docs, metadata, signatures or generated files.", core)
        self.assertIn("Preserve genuine human credit and required third-party notices.", core)
        self.assertIn("Apply this to all workers and check before sharing.", core)
        self.assertIn("The user's latest instruction wins when directions conflict.", core)

    def test_existing_projects_default_to_read_only(self):
        setup = (PLUGIN / "skills/setup-a-project/SKILL.md").read_text()
        self.assertIn("Preserve the original instructions, ignore rules, uncommitted work and "
                      "repository settings. No setup writes.", setup)
        self.assertIn("Never include `--push` in a creation command.", setup)
        self.assertIn("For existing work, default to read-only adoption.", (PLUGIN / "routing.md").read_text())
        for path in (PLUGIN / "skills").rglob("*.md"):
            if "evals" in path.parts:
                continue
            self.assertNotRegex(path.read_text(), r"(?i)\.(?:claude|codex)/worktrees/|HANDOVER\.md")

    def test_delivery_boundaries(self):
        lead = PLUGIN / "skills/orchestration"
        workers = (lead / "references/workers.md").read_text()
        verifier = (lead / "references/verify-by-other-family.md").read_text()
        self.assertNotIn("--permission-mode acceptEdits", (lead / "SKILL.md").read_text() + verifier)
        self.assertIn('Edit(/$E/result.md)', verifier)
        self.assertNotIn("git worktree remove --force", workers)
        self.assertIn("git worktree add", workers)
        self.assertIn("git merge-base --is-ancestor", workers)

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
