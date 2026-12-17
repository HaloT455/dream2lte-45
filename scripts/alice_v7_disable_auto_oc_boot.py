#!/usr/bin/env python3
"""Disable V3 EGO automatic OC with a legacy Android boot header-only change."""
import argparse
import hashlib
import json
import pathlib
import re
import struct

def sha(b): return hashlib.sha256(b).hexdigest()

def patch(data):
    assert sha(data) == "addc737cfb669e0ba46b11e3802fe41436b2cd0beca98624ac764d2bb541442a"
    assert data[:8] == b"ANDROID!" and len(data) == 39067648
    page = struct.unpack_from("<I", data, 36)[0]
    assert page in (2048,4096,8192,16384)
    # Legacy v0 primary cmdline [64:576], extra cmdline [608:1632].
    # V3 repacker established this exact header format and footer.
    primary = data[64:576]
    extra = data[608:1632]
    old, sep, tail = primary.partition(b"\0")
    assert sep and not tail.strip(b"\0") and not extra.strip(b"\0"), "Unexpected long or noncanonical boot commandline"
    assert b"samsungexynos8895" in old
    old.decode("ascii")
    params = (b"cpufreq_energy_aware.auto_oc", b"cpufreq_energy_aware.allow_oc")
    new = old
    for param in params:
        pattern = rb"(?<!\S)" + re.escape(param) + rb"=[^\s]+(?=\s|$)"
        matches = list(re.finditer(pattern, new))
        assert len(matches) <= 1, "Duplicate parameter"
        if matches:
            new = re.sub(pattern, param+b"=0", new)
        else:
            new = new.rstrip() + b" " + param + b"=0"
    assert len(new) < 512 and new != old
    out = data[:64] + new.ljust(512,b"\0") + data[576:]
    assert out[:64] == data[:64] and out[576:] == data[576:] and len(out) == len(data)
    return out, {"source_sha256":sha(data),"output_sha256":sha(out),"bytes":len(out),
                 "only_changed_header_range":[64,575],"kernel_dtb_ramdisk_unchanged":True,
                 "requested_module_parameters":[p.decode()+"=0" for p in params],
                 "runtime_verified":False}
if __name__ == "__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("source",type=pathlib.Path)
    p.add_argument("output",type=pathlib.Path)
    p.add_argument("report",type=pathlib.Path)
    a=p.parse_args()
    assert not a.output.exists()
    b, report=patch(a.source.read_bytes())
    a.output.write_bytes(b)
    a.report.write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps(report,indent=2))
