#!/usr/bin/env python3
"""Reproduce static analysis of the exact LongPlus df777a05 donor ZIP.

Requires research/longplus-df777a05/requirements.txt. Never executes donor
installers/binaries. A reconstructed ELF is optional and is not a debug vmlinux.
"""
import argparse
from bisect import bisect_right
import hashlib
from importlib.metadata import version
import json
import logging
import math
from pathlib import Path
import re
import struct
import subprocess
import zipfile
import zlib

from capstone import Cs, CS_ARCH_ARM64, CS_MODE_ARM
from vmlinux_to_elf.core.kallsyms import KallsymsFinder

ZIP_SHA256 = "df777a05869051d242768459a8510347f108e26c4f6716ea4ce13002ab2d30a0"
IMAGE_SHA256 = "700b3c548441c6a185bf29c686a69253784e4224f79e1feff93f481ac2701044"
BASE = 0xffffff8008080000
FUNCTIONS = (
    "sugov_update_shared", "sugov_pm_qos_callback", "sugov_pm_notifier", "sugov_limits",
    "sugov_init", "sugov_start", "sugov_nop_timer",
    "sugov_update_rate_limit_us", "lru_gen_look_around", "try_to_free_pages",
    "psi_memstall_enter", "psi_trigger_poll", "zram_bvec_rw",
    "ksu_handle_execveat", "ksu_handle_sys_reboot", "do_get_version_tag", "susfs_show_version",
    "cpuidle_enter_state", "zs_page_migrate",
)


def sha256(data):
    return hashlib.sha256(data).hexdigest()


def analyze(archive, output):
    raw = archive.read_bytes()
    if sha256(raw) != ZIP_SHA256:
        raise ValueError("This analyzer is pinned to the supplied df777a05 ZIP")
    output.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(archive) as zipped:
        entries = [{"name": x.filename, "bytes": x.file_size,
                    "compressed_bytes": x.compress_size} for x in zipped.infolist()]
        image = zipped.read("Image")
        installer = zipped.read("anykernel.sh")
    if sha256(image) != IMAGE_SHA256 or image[56:60] != b"ARMd":
        raise ValueError("Unexpected donor Image identity or architecture")
    start = image.index(b"IKCFG_ST")
    end = image.index(b"IKCFG_ED", start)
    config = zlib.decompress(image[start + 8:end], 31)
    (output / "config").write_bytes(config)
    (output / "anykernel.sh.txt").write_bytes(installer)
    # Automatic relocation inference picks the wrong base for this Image.
    # Force it, then validate the result against actual bytes, not just names.
    finder = KallsymsFinder(image, 64, False, BASE)
    symbols = list(zip(finder.kernel_addresses, finder.symbol_names))
    named = {name[1:]: address for address, name in symbols}
    banner_offset = image.index(b"Linux version ")
    if named.get("_text") != BASE or named.get("linux_banner") != BASE + banner_offset:
        raise ValueError("Recovered kallsyms do not line up with the raw Image")
    if len(symbols) != 103919:
        raise ValueError("Unexpected number of recovered symbols")
    (output / "kallsyms.txt").write_text("".join(
        f"{address:016x} {name[0]} {name[1:]}\n" for address, name in symbols))
    addresses = sorted(set(named.values()))
    names_at = {}
    for name, address in named.items():
        names_at.setdefault(address, name)

    def label(address):
        i = bisect_right(addresses, address) - 1
        if i < 0:
            return ""
        at = addresses[i]
        return f"{names_at[at]}+0x{address-at:x}"

    disassembler = Cs(CS_ARCH_ARM64, CS_MODE_ARM)
    function_info = {}
    disassembly_dir = output / "disassembly"
    disassembly_dir.mkdir(exist_ok=True)
    for name in FUNCTIONS:
        if name not in named:
            continue
        address = named[name]
        following = addresses[bisect_right(addresses, address)]
        size = following - address
        if not 0 < size <= 65536 or address < BASE or following > BASE + len(image):
            raise ValueError(f"Invalid function range: {name}")
        code = image[address - BASE:following - BASE]
        rows = [f"// {name} VA=0x{address:x} Image offset=0x{address-BASE:x}",
                "// Static disassembly; next-symbol boundary, not DWARF extent."]
        calls = []
        for insn in disassembler.disasm(code, address):
            annotation = ""
            if insn.mnemonic in ("b", "bl") and insn.op_str.startswith("#"):
                target = int(insn.op_str[1:], 0)
                annotation = " // " + label(target)
                if insn.mnemonic == "bl":
                    calls.append(label(target))
            rows.append((f"{insn.address:016x}: {insn.bytes.hex()}  "
                         f"{insn.mnemonic} {insn.op_str}{annotation}").rstrip())
        (disassembly_dir / f"{name}.S").write_text("\n".join(rows) + "\n")
        function_info[name] = {"address": hex(address), "image_offset": hex(address-BASE),
                               "bytes_to_next_symbol": size, "sha256": sha256(code),
                               "direct_calls": calls}
    groups = {
        "schedutil": r"sugov_.*", "ego": r"ego_.*", "psi": r"psi_.*",
        "mglru": r"lru_gen_.*", "kernelsu": r"ksu_.*", "susfs": r"susfs_.*",
        "zram": r"zram_.*", "lz4kd": r"lz4kd_.*", "erofs": r"(?:z_)?erofs_.*",
        "lzo_rle": r"lzorle.*", "ems": r"(?:ems_.*|select_eco_cpu|ontime_.*)",
    }
    group_symbols = {group: sorted(n for n in named if re.fullmatch(pattern, n))
                     for group, pattern in groups.items()}
    text_config = config.decode()
    config_values = dict(re.findall(r"^(CONFIG_\w+)=(.*)$", text_config, re.M))
    config_values.update({n: "n" for n in re.findall(
        r"^# (CONFIG_\w+) is not set$", text_config, re.M)})
    conflicts = []
    for cfg, symbol in (("CONFIG_PSI", "psi_memstall_enter"),
                        ("CONFIG_LRU_GEN", "lru_gen_look_around"),
                        ("CONFIG_KSU", "ksu_handle_execveat"),
                        ("CONFIG_KSU_SUSFS", "susfs_init"),
                        ("CONFIG_EROFS_FS", "erofs_fill_super")):
        if symbol in named and config_values.get(cfg) != "y":
            conflicts.append({"config": cfg, "embedded_value": config_values.get(cfg, "absent"),
                              "compiled_symbol": symbol, "address": hex(named[symbol])})
    # Include version strings and build paths as leads, not source provenance.
    strings = list(re.finditer(rb"[\x20-\x7e]{8,}", image))
    clues = [{"offset": hex(m.start()), "text": m.group().decode()} for m in strings
             if re.search(rb"LongPlus|KernelSU|SUSFS|susfs version|runnervm|/home/.*kernel|/build/.*kernel|^v\d+\.\d+.*legacy$", m.group(), re.I)]
    (output / "identity-strings.json").write_text(json.dumps(clues, indent=2) + "\n")
    _, _, text_offset, image_size, flags = struct.unpack_from("<IIQQQ", image)
    # This specific Image has one appended FDT. Decode it for hardware evidence.
    dtb = image[image_size:]
    if dtb[:4] != b"\xd0\x0d\xfe\xed" or struct.unpack_from(">I", dtb, 4)[0] != len(dtb):
        raise ValueError("Expected one complete appended donor FDT")
    decoded = subprocess.run(["dtc", "-I", "dtb", "-O", "dts"], input=dtb,
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True)
    (output / "donor.dts").write_bytes(decoded.stdout)
    (output / "dtc-warnings.txt").write_bytes(decoded.stderr)
    pelt_offset = named["runnable_avg_yN_inv"] - BASE
    pelt = struct.unpack_from("<16I", image, pelt_offset)
    half_life = round(-math.log(2) / math.log((pelt[1] + 1) / 2**32))
    # MOVZ/MOVK x8 at these validated instructions construct the returned tag.
    susfs_at = named["susfs_show_version"] - BASE
    susfs_version = 0
    for delta in (0x78, 0x80, 0x88):
        instruction = struct.unpack_from("<I", image, susfs_at + delta)[0]
        immediate = (instruction >> 5) & 0xffff
        shift = ((instruction >> 21) & 3) * 16
        susfs_version |= immediate << shift
    susfs_version = susfs_version.to_bytes(8, "little").rstrip(b"\0").decode("ascii")
    manifest = {
        "archive_sha256": sha256(raw), "image_sha256": sha256(image),
        "archive_entries": entries, "image_bytes": len(image),
        "arm64_header": {"text_offset": hex(text_offset), "image_size": image_size,
                         "flags": flags, "bytes_after_image_size": len(image)-image_size},
        "appended_fdt": {"offset": hex(image_size), "bytes": len(dtb),
                         "sha256": sha256(dtb),
                         "root_compatible": re.search(rb"compatible = ([^;]+);", decoded.stdout)[1].decode()},
        "banner": image[banner_offset:image.index(b"\0", banner_offset)].decode().strip(),
        "verified_constants": {
            "pelt_table_offset": hex(pelt_offset), "pelt_yN_inv": [hex(v) for v in pelt],
            "inferred_pelt_half_life_periods": half_life,
            "susfs_returned_version_tag": susfs_version,
            "susfs_tag_instruction_offsets": [hex(susfs_at+d) for d in (0x78, 0x80, 0x88)],
        },
        "ikconfig": {"start": hex(start), "end": hex(end), "sha256": sha256(config),
                     "warning": "Embedded config contradicts compiled symbols; not authoritative for final build",
                     "conflicts": conflicts},
        "kallsyms": {"count": len(symbols), "validated_base": hex(BASE),
                     "banner_offset_validated": hex(banner_offset),
                     "offsets": hex(finder.kallsyms_addresses_or_offsets__offset),
                     "names": hex(finder.kallsyms_names__offset),
                     "relocations": len(finder.elf64_rela or [])},
        "symbol_groups": group_symbols, "functions": function_info,
        "tools": {name: version(name) for name in ("vmlinux-to-elf", "capstone")},
        "limits": ["Static evidence does not prove runtime settings or device stability",
                   "df777a05 is an archive hash prefix, not a verified source commit",
                   "No exact LongPlus source revision identified; no donor object code linked into ALice"],
    }
    (output / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(json.dumps({"symbols": len(symbols), "conflicts": conflicts,
                      "groups": {g: len(v) for g, v in group_symbols.items()},
                      "output": str(output)}, indent=2))


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    analyze(args.archive, args.out)
