# A new person's computer: Node 22, git, Python 3.11, Claude Code and Codex, nothing else.
# Used by tests/e2e/run.sh. Not part of CI: it downloads the third-party plugins from GitHub.
FROM node:22-bookworm-slim
RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends git python3 ca-certificates curl \
 && rm -rf /var/lib/apt/lists/*
# npm skips a native package it fails to download (they are optional), so prove both CLIs run.
RUN npm install -g --no-fund --no-audit @anthropic-ai/claude-code@2.1.337 @openai/codex@0.174.0 \
 && claude --version && codex --version
RUN useradd -m tester
USER tester
WORKDIR /home/tester
