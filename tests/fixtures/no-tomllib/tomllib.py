# Test fixture: put on PYTHONPATH to hide tomllib, like on macOS with only its built-in Python 3.9.
raise ImportError("tomllib hidden by the test")
