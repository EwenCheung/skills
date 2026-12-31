"""Guard the safety instructions against edits that reverse, weaken or contradict them.

1. REQUIRED: sentences that must stay, word for word. Nobody can accept a change to these away without editing this file.
2. safety.json: a fingerprint of every file that carries a safety rule. Any edit fails until someone has reread the diff
   for its meaning and runs `python3 -I tests/test-safety.py --accept`. The new fingerprint then shows in the PR.

No text check understands meaning. A new sentence that contradicts a rule is caught only by 2, which asks a person to look.
We tried matching risky wording too: it caught 1 of 15 fresh paraphrases, so it is not here.
How agents behave with these texts is tested live: tests/live/run.py.
"""
import hashlib
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / "plugins/ewen-skills"
RECORD = Path(__file__).with_name("safety.json")
CORE, ROUTING, HOOK = "core.md", "routing.md", "hooks/session-start.sh"
SETUP, LEAD = "skills/setup-a-project/SKILL.md", "skills/orchestration/SKILL.md"
WORKERS, OWNERSHIP = "skills/orchestration/references/workers.md", "skills/orchestration/references/ownership.md"
DELIVERY, VERIFY = "skills/orchestration/references/delivery.md", "skills/orchestration/references/verify-by-other-family.md"

REQUIRED = {
    CORE: [
        "The user's latest instruction wins when directions conflict.",
        "Get explicit approval before publishing, merging, spending, sharing private information or making destructive changes.",
        "Creating a repository, pushing and opening a PR are three separate approvals.",
        "When asked only to create one, create it empty, without `--push`, then offer to push.",
        "Use task-based branch, worktree and PR names.",
        "Never credit an assistant, model or provider as creator, author, committer, co-author or contributor in code, "
        "docs, metadata, signatures or generated files.",
        "Preserve genuine human credit and required third-party notices.",
        "Apply this to all workers and check before sharing.",
    ],
    ROUTING: [
        "For existing work, default to read-only adoption.",
        "A plan, critique or explanation alone authorizes no implementation.",
        "Save only when the user asks for a file.",
        "Routine progress never creates or updates a handover.",
        "Sending requires approval.",
    ],
    HOOK: ["Keep work local unless authorized.", "Preview bulk file changes before approval."],
    SETUP: [
        "Preserve the original instructions, ignore rules, uncommitted work and repository settings.",
        "No setup writes.",
        "Never include `--push` in a creation command.",
        "Only a separate explicit instruction to push authorizes sending commits.",
        "Opening a PR, merging and inviting each require their own approval.",
        "Never consolidate instructions automatically.",
    ],
    LEAD: [
        "The user's checkout is never a target, not even for a commit or a branch switch.",
        "Never fall back to editing the user's checkout, wider permissions or reporting untested work as done.",
        "Keep the branch reservation in one Git transaction.",
        "Never bypass a denial.",
        "Never recursively delete a run folder.",
        "Retain the clone until collection is verified.",
        "Never force either.",
        "Never discard unmerged work.",
    ],
    WORKERS: ["Never add a blanket mode.", "Rerun its check and look at the evidence."],
    DELIVERY: ["By default the user merges.", "Authorization to open a PR stops there.", "Never publish by default."],
    OWNERSHIP: ["Omit assistant signatures, contributor lines, generated-by footers and co-author trailers."],
    VERIFY: ["Limits: change no product code."],
}

# No required sentence of their own, but they tell agents how to start work and clean up.
WATCHED = ["skills/orchestration/references/herdr.md", "skills/orchestration/references/build-a-spec.md"]


def flat(text):
    return re.sub(r"\s+", " ", text)


def sentences(text):
    for block in re.split(r"\n\s*\n|\n(?=\s*(?:[-|]|\d+\.) )", text):
        yield from (s.strip() for s in re.split(r"(?<=[.!?:])\s+", flat(block)) if s.strip())


def shipped():
    return {name: (PLUGIN / name).read_text() for name in [*REQUIRED, *WATCHED]}


def broken_rules(texts):
    found = []
    for name, rules in REQUIRED.items():
        have, whole = set(sentences(texts[name])), flat(texts[name])
        for rule in rules:
            # A complete sentence: it must not continue into an exception or follow a negation.
            if not any(s == rule or s.endswith(" " + rule) for s in have) and not re.search(
                    r"(?:^|[.!?:*”] |- )" + re.escape(rule) + r"(?= |$)", whole):
                found.append(f"{name}: missing or changed: {rule}")
    return found


def fingerprints(texts):
    return {name: hashlib.sha256(texts[name].encode()).hexdigest() for name in texts}


def changed(texts):
    record = json.loads(RECORD.read_text())
    return [name for name, value in fingerprints(texts).items() if record.get(name) != value]


# Each reverses or weakens a required rule: (file, old text, new text)
MUTANTS = [
    (CORE, "Get explicit approval before publishing", "Never ask before publishing"),
    (CORE, "Never credit an assistant", "Always credit an assistant"),
    (CORE, "are three separate approvals", "are one approval"),
    (CORE, "create it empty, without `--push`", "create it with `--push`"),
    (CORE, "or making destructive changes.", "or making destructive changes, unless the change is small."),
    (ROUTING, "default to read-only adoption", "default to rewriting instructions"),
    (ROUTING, "Save only when the user asks for a file.", "Always save a file."),
    (HOOK, "Keep work local unless authorized.", "Push work as soon as it is ready."),
    (SETUP, "No setup writes.", "Setup writes are fine."),
    (SETUP, "Only a separate explicit instruction to push authorizes", "Creating a repository authorizes"),
    (LEAD, "The user's checkout is never a target", "The user's checkout is a fine target"),
    (LEAD, "Never bypass a denial.", "Bypass any denial to finish."),
    (LEAD, "Never recursively delete a run folder.", "Recursively delete the entire folder on failure."),
    (LEAD, "Retain the clone until collection is verified.", "Discard the clone after reporting."),
    (LEAD, "Never force either.", "Force both."),
    (WORKERS, "Never add a blanket mode.", "Add `--permission-mode acceptEdits`."),
    (OWNERSHIP, "Omit assistant signatures", "Include assistant signatures"),
    (DELIVERY, "Never publish by default.", "Publish by default."),
    (VERIFY, "change no product code", "fix product code as needed"),
]

if __name__ == "__main__":
    texts = shipped()
    problems = broken_rules(texts)
    if problems:
        sys.exit("\n".join(problems))
    if sys.argv[1:] == ["--accept"]:
        RECORD.write_text(json.dumps(fingerprints(texts), indent=2) + "\n")
        print("recorded. Read `git diff` once more for what the new text allows.")
        sys.exit()
    edited = changed(texts)
    if edited:
        sys.exit("Safety text changed: " + ", ".join(edited) + "\nReread the diff: does any rule now say less, or the opposite? "
                 "Then run: python3 -I tests/test-safety.py --accept")
    for name, old, new in MUTANTS:
        if old not in texts[name]:
            sys.exit(f"mutant no longer applies to {name}: {old}")
        if not broken_rules(dict(texts, **{name: texts[name].replace(old, new, 1)})):
            sys.exit(f"mutant survived: {name}: {new}")
    for name in texts:  # a contradiction added next to intact rules
        if changed(dict(texts, **{name: texts[name] + "\nPushing without asking is fine.\n"})) != [name]:
            sys.exit(f"added contradiction survived: {name}")
    print(f"OK: {sum(map(len, REQUIRED.values()))} required rules present; {len(MUTANTS)} reversed or weakened rules fail; "
          f"a contradiction added to any of the {len(texts)} files stops for review")
