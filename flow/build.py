"""Build the optional text-only Chat + Code packages. No installation or upload."""
import argparse
import json
from pathlib import Path
from zipfile import ZipFile, ZipInfo

HERE = Path(__file__).resolve().parent
PLUGIN = HERE.parent / "plugins/ewen-skills"


def build(out):
    out.mkdir(parents=True, exist_ok=True)
    version = json.loads((PLUGIN / ".claude-plugin/plugin.json").read_text())["version"]
    skill = f"""---
name: flow
description: Use Ewen Flow for a guided lesson, focused design critique, scoping a first version, resuming a project, reporting results or handing off progress. Also use when the user names Ewen Flow. If asked for the Ewen Flow release identifier, report Willow-{version}.
---

"""
    skill += "\n\n".join((PLUGIN / name).read_text().strip() for name in ("core.md", "routing.md")) + "\n"
    for app, folder in (("claude", ".claude-plugin"), ("chatgpt", ".codex-plugin")):
        metadata = dict(name="ewen-flow", version=version, license="MIT",
                        author={"name": "Ewen Cheung"},
                        description="Get focused help, plan a first version or continue from a project checkpoint.")
        if app == "chatgpt":
            metadata.update(skills="./skills/", interface={
                "displayName": "Ewen Flow", "shortDescription": "Plan, learn and resume",
                "developerName": metadata["author"]["name"], "category": "Productivity",
                "capabilities": ["Plan projects", "Teach by asking", "Review designs"],
                "longDescription": "Ask for a focused lesson or design critique. Scope a first version with "
                                   "a concrete test, or continue from a checkpoint you provide.",
                "defaultPrompt": ["Use Ewen Flow to scope a first version of a library waiting list."],
            })
        path = out / f"ewen-flow-{app}.zip"
        with ZipFile(path, "w") as archive:
            archive.writestr(ZipInfo(f"{folder}/plugin.json"), json.dumps(metadata, indent=2) + "\n")
            archive.writestr(ZipInfo("README.md"), (HERE / "about.md").read_bytes())
            archive.writestr(ZipInfo("skills/flow/SKILL.md"), skill)
        print(path)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", nargs="?", type=Path, default=HERE / "packages")
    build(parser.parse_args().output)
