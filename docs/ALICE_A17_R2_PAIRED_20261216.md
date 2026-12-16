# S8+ R2 / One UI 9 paired integration — 2026-12-16

Approved scope: Android 17 interface, graphics, camera, charging, thermal,
power/memory, radio/DSDS, audio/connectivity/media, sensors/biometrics/input,
security/TEE and boot/storage/module compatibility.

Pinned kernel ancestor: 22cd05595fbac42de8b52c7b26fd8b005b4ab99b
Pinned prior vendor source: 23f89db645143d37a644deb237f8670136ad141d
The prior vendor is a comparison source, NOT the newly supplied image.

Device-reported working boot inspected directly:
- full partition: 41943040 bytes; SHA256 cec0fd2e82fc082619dccca9e5255b4a3a4c447c21de48019ee24821f674fd29
- release: 4.4.302-Alice-S8P-LP-R2-KSU-LZ4KD+
- kernel SHA256 bbdb1dcd206cd267fbf2c7f847d3bb4e0cde195f0c0738ff77eae0faf1779537
- ramdisk SHA256 0acad424dbd7eb133c8d315fad4e112a3cc1fb8991b5dafcf2949092035466a2
- DTB SHA256 2b13ccd59aa01caa43f1dad94d647649f511a37463cdd356d745ddc939d026e3
- previous R2 CI run 46304771404, successful, artifact hash equivalence not yet established.
- Preserve current R2 EGO, PSI, LZ4KD, native KSU and SELinux. MGLRU is disabled in the actual boot; do not enable it in the stable candidate.

Current vendor upload: SHA256 4be40a037472a0070cc5d18799462cb4450009329cac2088fae02e0b33eb2182.
Transfer list v4, one full new range, 115984 blocks, 475070464 bytes.
Observed decoded 403046422 bytes; Brotli stream not finished.
Missing 72024042 decoded bytes. Do not zero-pad, flash, or substitute prior vendor.
The exact One UI 9 SYSTEM and corresponding policy/mapping must also be verified.

Gates:
1. Complete input verification using Vendor-45-/tools/a17_r2_input_gate.py.
2. Reconstruct complete vendor, inventory and preserve metadata; compare to pinned vendor source.
3. Compile the exact Android 17 combined policy with native secilc (no bypass),
   check VINTF/FCM, native linker dependencies and graphics buffer ABI.
4. Only patch evidenced incompatibilities; preserve board-specific drivers,
   modem/TEE/camera assets, voltage/temperature safeguards.
5. Run paired CI only after gates 1–4; compile fresh kernel and matching DTB,
   repack with verified working ramdisk; build actual EROFS vendor and verify metadata.
   Export boot.img, vendor.img, SHA256SUMS and source/input provenance.
6. Hardware acceptance remains separate; retain original boot/vendor and recovery.

Status: INPUT_BLOCKED. No new firmware image built or certified. No runtime
kernel/HAL change in this commit. Do not treat older successful CI as Android 17 proof.
