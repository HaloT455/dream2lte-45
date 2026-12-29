#!/usr/bin/env python3
"""Host-only integration checks for fixed init command and profile persistence."""
import os
import re
from pathlib import Path
import subprocess
import tempfile
import gen_alice_nexus_memory_rc as generator

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = generator.SCRIPT.read_text()
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    c = root / "rc.c"
    c.write_text('#include <stdio.h>\n#define KERNEL_SU_DOMAIN "ksu"\n'
                 '#include "' + str(generator.HEADER) + '"\n'
                 'int main(void){fputs(ALICE_NEXUS_MEMORY_RC, stdout);return 0;}\n')
    exe = root / "rc"
    subprocess.run(["cc", "-Wall", "-Wextra", "-Werror", str(c), "-o", str(exe)], check=True)
    rc = subprocess.check_output([str(exe)], text=True)
    first, rest = rc.split("\n", 1)
    prefix = "service alice_nexus_memory /system/bin/sh -c "
    assert first.startswith(prefix)
    assert generator.decode_token(first[len(prefix):]) == generator.launcher(SCRIPT)
    assert "    seclabel u:r:ksu:s0\n" in rest
    assert "    start alice_nexus_memory\n" in rest
    subprocess.run(["sh", "-n"], input=SCRIPT, text=True, check=True)

def run_case(initial=None, sequence=(), enabled="Y", legacy=False, symlink=False):
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        adb = root / "data/adb"
        adb.mkdir(parents=True, mode=0o700)
        profile = adb / "alice-nexus-memory/profile"
        param = root / "sys/module/mali_kbase/parameters"
        param.mkdir(parents=True)
        prior = param / "nexus_gpu_prior"
        prior.write_text("0\n")
        (param / "nexus_gpu_auto_memory").write_text(enabled+"\n")
        if initial is not None or symlink:
            profile.parent.mkdir(mode=0o700)
            if symlink:
                sentinel = root / "do-not-touch"
                sentinel.write_text("untouched")
                profile.symlink_to(sentinel)
            else:
                profile.write_text(initial)
                profile.chmod(0o600)
        if legacy:
            old = adb / "modules/alice_nexus_memory/service.sh"
            old.parent.mkdir(parents=True)
            old.write_text("# old")
        binpath = root / "bin"
        binpath.mkdir()
        trace = root / "trace"
        todo = root / "todo"
        todo.write_text("".join(str(x)+"\n" for x in sequence))
        (binpath / "sleep").write_text(
            '#!/bin/sh\n'
            'printf "sleep %s prior=%s\\n" "$1" "$(cat "$TEST_PRIOR")" >> "$TEST_TRACE"\n'
            'IFS= read -r next < "$TEST_TODO" || exit 1\n'
            'sed -i "1d" "$TEST_TODO"\n'
            'printf "%s\\n" "$next" > "$TEST_PRIOR"\n')
        (binpath / "mv").write_text(
            '#!/bin/sh\nprintf "write\\n" >> "$TEST_TRACE"\nexec /bin/mv "$@"\n')
        for f in binpath.iterdir():
            f.chmod(0o755)
        shell = SCRIPT.replace("PATH=/system/bin", f"PATH={binpath}:/usr/bin:/bin")
        shell = shell.replace("/data/adb", str(adb)).replace("/sys/module", str(root/"sys/module"))
        shell = re.sub(r"(?<![0-9])0:", f"{os.getuid()}:", shell)
        env = dict(os.environ, TEST_PRIOR=str(prior), TEST_TODO=str(todo), TEST_TRACE=str(trace))
        subprocess.run(["sh", "-c", shell], env=env, check=True, timeout=5)
        actual = profile.read_text() if profile.exists() else None
        events = trace.read_text().splitlines() if trace.exists() else []
        if symlink:
            assert sentinel.read_text() == "untouched"
        return actual, events

actual, events = run_case(sequence=(1, 1, 2))
assert actual == "v1 2\n" and events.count("write") == 2, (actual, events)
assert events[0] == "sleep 2100 prior=0" and events[2] == "sleep 21600 prior=1"
actual, events = run_case(initial="v1 2\n", sequence=(2,))
assert actual == "v1 2\n" and events[0] == "sleep 2100 prior=2" and "write" not in events
for kwargs, expected in [({"initial":"bad!\n"}, "bad!\n"),
                         ({"legacy":True},None),
                         ({"enabled":"N"},None),
                         ({"symlink":True},"untouched")]:
    actual, events = run_case(sequence=(2,), **kwargs)
    assert actual == expected and not events, (kwargs, actual, events)
print("PASS: NX49 embedded init service, restore, bounded writes, legacy/disabled/corrupt/symlink fail-closed")
# Exercise the actual decoded launcher against a fake vendor file.
with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    file = root / "alice_nexus_memory.sh"
    marker = root / "ran"
    content = 'printf ok > "' + str(marker) + '"\n'
    command = generator.launcher(content).replace(generator.VENDOR_PATH, str(file))
    command = command.replace("PATH=/system/bin", "PATH=/usr/bin:/bin")
    command = command.replace("0:644", str(os.getuid()) + ":644")
    command = command.replace("exec /system/bin/sh", "exec /bin/sh")
    def launch():
        subprocess.run(["sh","-c",command], check=True, timeout=5)
    launch()
    assert not marker.exists()
    file.write_text(content + "# tampered\n")
    file.chmod(0o644)
    launch()
    assert not marker.exists()
    file.write_text(content)
    file.chmod(0o777)
    launch()
    assert not marker.exists()
    file.chmod(0o644)
    launch()
    assert marker.read_text() == "ok"
    marker.unlink()
    target = root / "target"
    file.rename(target)
    file.symlink_to(target)
    launch()
    assert not marker.exists()
print("PASS: NX50 pinned vendor launcher rejects missing, tampered, wrong-mode and symlink payloads")
