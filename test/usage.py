"""usage.py VAMP MOST_CPU MOST_MB [MINUTES]: how much of the computer does the player use?

Opens the whole player in a terminal of its own, with the nerd stats and the moving
sound wave, and plays a test station for 20 seconds, or for MINUTES. Fails when it
uses more than MOST_CPU percent of one processor core or MOST_MB of memory, or when its
memory grows. Only a run of many minutes shows a slow leak. The station starts a new
song every 10 seconds, so an hour has as many songs as a day of real radio. On Linux, it needs a sound output, such as the one of pipewire.sh.

Memory is about the same on every computer. Processor use isn't, and shared computers
such as GitHub's vary a lot, so MOST_CPU should only catch big mistakes.
"""
import fcntl
import json
import os
import pty
import select
import signal
import struct
import subprocess
import sys
import tempfile
import termios
import time

GROWTH_MB = 3
seconds = float(sys.argv[4]) * 60 if len(sys.argv) > 4 else 20
vamp, most_cpu, most_mb = os.path.abspath(sys.argv[1]), float(sys.argv[2]), float(sys.argv[3])
here = os.path.dirname(os.path.abspath(__file__))
mac = sys.platform == "darwin"

home = tempfile.TemporaryDirectory()
env = dict(os.environ, HOME=home.name, TERM="xterm-256color", COLORTERM="truecolor")
for name in ("CONFIG", "DATA", "STATE", "CACHE"):
    env[f"XDG_{name}_HOME"] = f"{home.name}/{name.lower()}"
port = 28000 + os.getpid() % 1000
station = subprocess.Popen(
    [sys.executable, f"{here}/station.py", str(port), os.devnull, "96000", "24", "10"],
    env=dict(env, REPEAT="1"), stdout=subprocess.PIPE,
)
station.stdout.readline()

# Only the test station, and nothing that asks it questions beforehand.
settings = f"{home.name}/Library/Application Support/Vamplifier" if mac else f"{home.name}/config/vamplifier"
os.makedirs(settings)
with open(f"{settings}/settings.json", "w") as f:
    json.dump({"sources": [], "check": False, "nerd": True}, f)
with open(f"{home.name}/test.m3u", "w") as f:
    f.write(f"#EXTM3U\n#EXTINF:-1,Test station\nhttp://127.0.0.1:{port}/test.flac\n")
subprocess.run([vamp, "add", f"{home.name}/test.m3u"], env=env, check=True)

pid, screen = pty.fork()
if pid == 0:
    os.execve(vamp, [vamp], env)
fcntl.ioctl(screen, termios.TIOCSWINSZ, struct.pack("HHHH", 46, 132, 0, 0))
os.kill(pid, signal.SIGWINCH)
shown = bytearray()


def watch(seconds):
    """Lets the player run, and reads what it draws, as a terminal would."""
    until = time.monotonic() + seconds
    while (left := until - time.monotonic()) > 0:
        if select.select([screen], [], [], left)[0]:
            try:
                shown.extend(os.read(screen, 65536))
            except OSError:
                sys.exit("the player stopped")


def usage():
    """Processor seconds so far, and megabytes of memory now."""
    if not mac:
        with open(f"/proc/{pid}/stat") as f:
            fields = f.read().rsplit(")", 1)[1].split()
        ticks, pages = int(fields[11]) + int(fields[12]), int(fields[21])
        return ticks / os.sysconf("SC_CLK_TCK"), pages * os.sysconf("SC_PAGE_SIZE") / 2**20
    out = subprocess.run(["ps", "-o", "rss=,time=", "-p", str(pid)], capture_output=True, text=True, check=True).stdout
    rss, spent = out.split()
    cpu = 0.0
    for part in spent.split(":"):
        cpu = cpu * 60 + float(part)
    return cpu, int(rss) / 1024


try:
    watch(2)
    os.write(screen, b"\r")
    watch(8 if seconds < 300 else 120)  # until everything is open and has its size
    drawn = 0
    began, (cpu, memory) = time.monotonic(), usage()
    while (left := began + seconds - time.monotonic()) > 0:
        shown.clear()
        watch(min(left, 300))
        drawn += len(shown)
        if seconds > 300:
            print(f"after {(time.monotonic() - began) / 60:.0f} minutes: {usage()[1]:.1f} MB", flush=True)
    took, (cpu_after, memory_after) = time.monotonic() - began, usage()
finally:
    os.kill(pid, signal.SIGKILL)
    os.waitpid(pid, 0)
    station.kill()
    home.cleanup()

percent = 100 * (cpu_after - cpu) / took
growth = memory_after - memory
line = f"{percent:.1f}% of one core (most: {most_cpu:g}%), {memory_after:.1f} MB of memory (most: {most_mb:g} MB), {growth:+.1f} MB in {took:.0f} seconds (most: {GROWTH_MB:+d} MB)"
print(line)
print(f"drew {drawn / took / 1024:.0f} KB per second")
if os.environ.get("GITHUB_STEP_SUMMARY"):
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as f:
        f.write(f"**What the player uses:** {line}\n")
if drawn < 5000 * seconds:  # the wave only moves when there is sound
    sys.exit("nothing played, so this says nothing")
if percent > most_cpu or memory_after > most_mb or growth > GROWTH_MB:
    sys.exit("too much")
