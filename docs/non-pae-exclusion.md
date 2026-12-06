# Non-PAE CPU exclusion

The OS-anything i386 image uses the Debian 12 Bookworm **686-pae** kernel
flavour. This requires the CPU to support Physical Address Extension (PAE),
which adds 36-bit memory addressing beyond the 4 GiB limit of plain 32-bit
x86.

## Why PAE is required

Debian 13 no longer ships the regular i386 kernel and installer path, so the
project's i386 target is pinned to Debian 12 Bookworm. Debian 12's default
i386 kernel flavour is **686-pae** — the non-PAE **586** flavour has been
dropped from the main kernel package set. Building a non-PAE kernel from
upstream would require a kernel-package or linux-source build pipeline the
project does not currently maintain.

## CPUs that are excluded

The following processors do **not** support PAE and cannot boot the current
OS-anything image:

- Intel Pentium Pro
- Intel Pentium II (all variants, including Celeron based on P6)
- Intel Pentium III (all variants, including early Celeron)
- Intel Pentium M Banias (some later Pentium M Dothan support PAE)
- AMD K6, K6-II, K6-III
- AMD Athlon (original Slot A, all variants)
- AMD Athlon XP through Thoroughbred; Barton cores do support PAE
- AMD Duron (all variants)
- VIA C3 (all variants; later VIA C7 supports PAE)
- Transmeta Crusoe and Efficeon
- Geode GX and LX (Geode NX does support PAE)

## CPUs that ARE supported

- Intel Pentium M Dothan and later
- Intel Atom (all 32-bit variants)
- AMD Athlon XP Barton and later
- AMD Athlon 64 and Sempron in 32-bit legacy mode
- VIA C7 and later
- Intel Core Solo / Core Duo / Core 2 Duo (32-bit mode)

## Verifying PAE support

Boot any Linux live USB and run:

    grep -o '\bpae\b' /proc/cpuinfo

If the output contains `pae`, the CPU can boot OS-anything. If it is empty,
the CPU is on the excluded list above.

The bundled `os-anything-hardware-check` utility reports the same information.

## Non-PAE fallback plan

There is no released non-PAE image. A community-maintained experimental
fallback may be explored in a future milestone. Options being considered:

1. A self-built `linux-image-586` package maintained by the project.
2. A rebuild using the Debian Ports i386 archive (community-maintained, no
   security guarantees).
3. A documented path to install Debian 11 Bullseye i386 (which still ships
   the 586 kernel) and then layer the OS-anything desktop config on top.

Until one of these is shipped, machines with non-PAE CPUs are not supported.
