# Copyright (C) 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0

import re
import sys
from pathlib import Path


blob = Path(sys.argv[1])
device = sys.argv[2]
if not re.fullmatch(r"[a-z0-9]+", device):
    raise SystemExit(f"Invalid Exynos Qualcomm product name: {device!r}")
data = blob.read_bytes()
legacy = b"/data/data/com.android.providers.telephony/"
mounted = f"/data/vendor/{device}-apn/".encode("ascii")

for suffix in (
    b"databases/telephony.db",
    b"databases/nwk_info.db",
    b"shared_prefs/preferred-apn.xml",
):
    original = legacy + suffix + b"\0"
    replacement = mounted + suffix + b"\0"
    if len(replacement) > len(original) or data.count(original) != 1:
        raise SystemExit(f"Unexpected {device} RIL path layout for {suffix!r}")
    data = data.replace(original, replacement.ljust(len(original), b"\0"), 1)

blob.write_bytes(data)
