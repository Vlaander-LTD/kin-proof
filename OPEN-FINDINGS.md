# KIN open findings

Known bugs, open review findings and unmeasured claims, mirroring the "Scope and maturity" section of
https://www.vlaander.com/products/kin/#scope. Copied verbatim from the catalogue data of 2026-12-06.

## Maturity

No maturity notice is published for KIN.

## Pending (open)

- The AVX-512F path is compiled and reviewed but has never been executed; it stays opt-in until kin_tests simd_bit_identity passes on AVX-512 hardware.
- The GitHub Actions workflow mirrors the commands run locally but has not been run on GitHub.

## Claims not measured by Vlaander

None: every figure published for KIN is measured by Vlaander.

## Fuzzing per release

Fuzzing runs in the private source repository; only the summary is published here.

| Release | Date | Targets | Fuzz hours | Crashes | Notes |
|---|---|---|---|---|---|
| (none yet) | | | | | No release of this proof repository has been made. |

## How this list changes

A finding is removed only when the fix is in the archive buyers receive (new SHA-256 in `catalog.json`)
and, where it can be, a regression test is in `acceptance/`. Report a new one as described in `SECURITY.md`.
