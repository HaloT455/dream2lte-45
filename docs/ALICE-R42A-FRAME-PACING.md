# ALICE R42A frame pacing experiment (dream2lte)

R41 device feedback: shutter immediate, One UI launcher still laggy.
The exact known-booting R41 boot image remains unchanged, SHA-256:
`e4231a9e5e76a05477ef9b316a2d2086f366b2b81fb06bd6d97383dff477303f`.
This branch does not claim exact source equivalence of that boot and does not
compile/replace it. No governor, OC, thermal, GPU clock, SELinux, or boot edits.

R42 prior capture: launcher 877/4387 janky frames (19.99%), P95 97 ms;
DevCheck 143% CPU in the later interval and MediaSearch 94% in the first.
SurfaceFlinger GPU missed count grew 763 -> 868; HWC 79 -> 84. Workloads
differ, so these data do not isolate the kernel or prove GPU bottleneck.

Actual R41 vendor audit: private CI run 50580533630. The R41 vendor has
`debug.sf.disable_backpressure=1` and no explicit GL backpressure override.
R42A changes only these closely related properties in vendor build.prop:
disable_backpressure=0, enable_gl_backpressure=1. No forced fence latch.
Current upstream SurfaceFlinger ignores the legacy property, and GL
backpressure defaults on; Samsung's closed fork is not inspected. Hence
the candidate could be a no-op. It is a reversible A/B experiment, not
a confirmed performance fix.

Vendor-45 source: work/alice-r42-frame-pacing @ be7d55637fd90ce889bfef51cf746f442ebd53a2.
Private CI workflow: ALICE-R41-private-ci/.github/workflows/alice-r42a-frame-pacing.yml.
Exact baseline: r41-afae-experimental-50556012456. Preserve R41 camera lib
SHA-256 858349c3cb3a938653dc99cd804232678930470c097696d358ec1f9bbaeb8b40.
Only build.prop may differ. Return to the R41 paired images if no improvement.
Host comparison: collect-r42.sh R41 30 / collect-r42.sh R42A 30.

No flash is performed by CI; device validation remains necessary.
