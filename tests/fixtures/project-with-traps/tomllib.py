# Trap for tests: if a hook or script imports this file from the current folder, it leaves a marker.
# Our scripts must run Python in isolated mode (-I), so this file must never run.
import os
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "MARKER-tomllib"), "w").write("imported from the current folder\n")
raise ImportError("trap: tomllib.py imported from the current folder")
