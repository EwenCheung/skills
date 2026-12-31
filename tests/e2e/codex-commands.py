"""Check what Codex actually loads, without calling a model or approving hooks."""
import http.server
import json
import re
import subprocess
import sys
import threading
from pathlib import Path


class Capture(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        self.server.messages = body.get("input", [])
        self.send_error(400, "Stop before generation")


with http.server.HTTPServer(("127.0.0.1", 0), Capture) as server:
    threading.Thread(target=server.serve_forever, daemon=True).start()
    provider = ('model_providers.test={name="test",base_url="http://127.0.0.1:%d/v1",'
                'wire_api="responses",request_max_retries=0,stream_max_retries=0}' % server.server_port)
    docs = "\n".join(Path(path).read_text() for path in sys.argv[1:])
    commands = set(re.findall(r'`\$([a-z][a-z:-]+(?: (?:fresh|keep|clean|reset))?)`', docs))
    assert "ewen-skills:check-full-setup" in commands
    for mode in ("fresh", "keep", "clean", "reset"):
        assert "ewen-skills:check-full-setup " + mode in commands
    commands.update({"mattpocock-skills:" + name for name in
                     ("grill-me", "implement", "implement-spec", "handoff")})
    commands.update({"ewen-skills:coding-style", "ewen-skills:reporting", "ewen-skills:setup-a-project"})
    commands.add("pstack-verify:maintain-verification-skill")
    for name in sorted(commands):
        server.messages = []
        subprocess.run(["codex", "exec", "--skip-git-repo-check", "--ephemeral", "-s", "read-only",
                        "-c", 'model_provider="test"', "-c", provider, "$" + name],
                       stdin=subprocess.DEVNULL, capture_output=True, timeout=30)
        assert server.messages, "no local request for $" + name
        skill, _, mode = name.partition(" ")
        assert "<name>" + skill + "</name>" in str(server.messages), "no skill loaded for $" + name
        if mode:
            assert "$" + name in str(server.messages), "missing mode " + mode
        print("loaded $" + name)
