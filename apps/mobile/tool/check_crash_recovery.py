"""Verify SQLite recovery after killing a process mid-transaction."""

import select
import subprocess
import tempfile
from pathlib import Path

runner = ["dart", "run", "tool/crash_probe.dart"]
with tempfile.TemporaryDirectory(prefix="oneflock-crash-") as directory:
    database = str(Path(directory) / "probe.sqlite")
    writer = subprocess.Popen(
        [*runner, "write", database],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        text=True,
    )
    try:
        if writer.stdout is None or not select.select([writer.stdout], [], [], 45)[0]:
            raise TimeoutError("The probe did not open its database.")
        if writer.stdout.readline().strip() != "READY":
            raise RuntimeError("The probe did not reach the uncommitted write.")
    finally:
        writer.kill()
        writer.wait(timeout=15)
    subprocess.run([*runner, "read", database], check=True, timeout=45)
