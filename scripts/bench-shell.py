#!/usr/bin/env python3
"""Measure zsh startup and prompt cost. Usage: scripts/bench-shell.py [dir...]"""

import os
import statistics
import subprocess
import sys
import time

HOME = os.path.expanduser("~")
ENV = {
    "HOME": HOME,
    "USER": os.environ["USER"],
    "SHELL": "/bin/zsh",
    "TERM": "xterm-256color",
    "LANG": "en_US.UTF-8",
    "PATH": "/usr/bin:/bin:/usr/sbin:/sbin",
    **({"ZDOTDIR": os.environ["ZDOTDIR"]} if "ZDOTDIR" in os.environ else {}),
}
PROMPT = "for f in $precmd_functions; do $f; done"


def median_ms(script, cwd, runs=21):
    times = []
    for _ in range(runs + 2):
        start = time.perf_counter()
        subprocess.run(
            ["/bin/zsh", "-lic", script],
            cwd=cwd,
            env=ENV,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        times.append((time.perf_counter() - start) * 1000)
    return statistics.median(times[2:])  # the first two warm the caches


for directory in sys.argv[1:] or [HOME, f"{HOME}/PDQ/houston"]:
    startup = median_ms("exit", directory)
    first = median_ms(PROMPT, directory)
    five = median_ms(f"for i in 1 2 3 4 5; do {PROMPT}; done", directory)
    print(
        f"{directory}: startup {startup:.0f} ms, first prompt {first:.0f} ms, "
        f"each later prompt {(five - first) / 4:.1f} ms"
    )
