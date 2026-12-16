# KIN claims

Every figure published for KIN on https://www.vlaander.com/products/kin/, copied verbatim from the catalogue data of 2026-12-06.
Each one is labelled:

- **Measured by Vlaander**: produced by Vlaander from the source archive buyers receive, on the hardware recorded below. A licensee can rerun it after delivery; from the first attested run on, the result file is in `results/`.
- **Stated, not measured**: as given in the catalogue, not measured by Vlaander, and not a guarantee. Third-party or catalogue information is provided for general identification only and has not been independently verified by Vlaander. It is not a promise, warranty, representation or guarantee of present or future performance.

## Performance

- **Tick latency at 1,024 agents (AVX2, grid, 4 threads)**: 685 µs median with no avoidance active (counterflow); 1,083 µs with about 960 agents deflected per tick (swap) (*Measured by Vlaander*)
- **Speed-up over single-thread scalar brute force**: 4.98× (counterflow); 6.56× (swap) (*Measured by Vlaander*)
- **Versus RVO2-3D on the same machine**: 1.2–3.7× faster across both scenarios at 1 and 4 threads (2.2–3.7× in two quiet-window runs from the delivered archive; 1.2–2.2× in the run recorded in the source's docs/bench-2026-10-08.txt); per-agent velocities within 0.0009 m/s, 0 agents over 1 cm/s (*Measured by Vlaander*)
- **LP oracle agreement**: 18,000 generated cases: all 12,016 feasible ones agree with a separately written long-double reference solver (worst error 8e-8) and all 5,984 infeasible ones are detected; 2,500/2,500 minimax fallbacks optimal (*Measured by Vlaander*)
- **Jacobian vs finite differences**: 640/640 random configurations agree (320 single-horizon, 320 hierarchical); every mismatch at constructed boundary points is a genuine kink and is flagged (*Measured by Vlaander*)
- **Test and sanitizer gate**: 17/17 on GCC 14.3 and Clang 16 (Release; GCC also Debug), warnings as errors; 18/18 with the Python binding; 17/17 under ASan+UBSan and TSan (GCC 14.3 and Clang 16) (*Measured by Vlaander*)
- **Fuzzing**: 1,374,779 executions on the delivered code (two harnesses, 5 minutes each, ASan+UBSan), 0 crashes (*Measured by Vlaander*)

## Value

- **Gradient accuracy in training**: Closed-form analytic Jacobians in place of finite-difference wrappers; they agree with central differences at 640 of 640 random configurations, and non-differentiable points are flagged rather than hidden. (*Measured by Vlaander*)
- **Tick latency**: 685–1,083 µs per tick at 1,024 agents (AVX2, grid, 4 threads) and 4.98–6.56× over single-thread scalar, measured by Vlaander on the hardware above; 1.2–3.7× faster than RVO2-3D on the same machine; the spread comes from RVO2-3D's own timing varying between runs, not from KIN. (*Measured by Vlaander*)
- **Correctness assurance**: 12,016/12,016 feasible and 2,500/2,500 infeasible LP cases agree with a separately written long-double reference solver; 1.37 million fuzz executions on the delivered code, zero crashes. (*Measured by Vlaander*)

## Assurance

- **Warnings**: 0 warnings with the strict -Werror set on GCC 14.3 and Clang 16, Release and Debug (checked by Vlaander) (*Measured by Vlaander*)
- **Sanitizers**: 17/17 test targets passing under ASan+UBSan (GCC 14.3 and Clang 16) and under TSan (Clang 16; GCC 14.3 with LLVM libomp), no reports (*Measured by Vlaander*)
- **Fuzzing**: libFuzzer + ASan+UBSan, 2 harnesses (solver, C ABI) seeded from fuzz/corpus: 1,374,779 executions on the delivered code in two 5-minute runs, zero crashes (*Measured by Vlaander*)
- **Oracle agreement**: 12,016/12,016 feasible and 2,500/2,500 minimax cases against a separately written long-double reference solver — passing (*Measured by Vlaander*)
- **Tests**: 16 property/unit sections, a C99 ABI program and a Python binding test: 18/18 passing (*Measured by Vlaander*)
- **Test coverage**: Lines 93.5%, functions 85.7%, branches 82.3% of the library code in src and include, from the project's own test suite (ctest 17/17 passing; the Python binding is off by default and was not built). The AVX-512 path did not run, because the host has AVX2 only: vec_avx512.hpp is at 0% and kernels_avx512.cpp at 14%. g++ 13.3 and gcovr 8.8, measured by Vlaander on the delivered archive, 16 November 2026 (*Measured by Vlaander*)
- **Determinism**: Bit-identical outputs across thread counts, grid vs brute force, and scalar vs AVX2 (memcmp-tested); AVX-512 untested (*Measured by Vlaander*)

Rows on the product page that carry no figure are descriptions and are not repeated here.

## How the measured figures were produced

- **Date**: 2026-10-09
- **Hardware**: AMD EPYC 7763, GitHub Codespace (shared Azure VM), 4 vCPU (2 cores), 15 GiB
- **Toolchain**: GCC 14.3, -O3, CMake Release, library flags as shipped (-ffp-contract=off; AVX2 unit -mavx2 -mno-fma), OpenMP (libgomp), Debian 12 container; tests also built with Clang 16
- **Source archive measured (SHA-256)**: `0b89c03cdf51ca0d15c6c57457fc34e306c9270a0a3b86f216cbe969e9452d60`
- **Method**: Built from the delivered source archive. kin-bench: 1,024 agents, 300 timed ticks after 30 warm-up ticks, steady_clock around each step(), median reported. Two scenarios: counterflow, interleaved lanes that never conflict, so no agent is deflected and it measures the fixed per-tick cost (neighbour search, half-space construction, LP check); and swap, every agent crossing the centre to its mirror position, so about 960 of 1,024 agents are deflected and the minimax fallback runs about 400 times per tick. kin-vs-rvo2: RVO2-3D fetched at a pinned commit and compiled with the same compiler, -O3 and OpenMP; KIN step plus position update timed against RVO2-3D's doStep(); agreement checked by feeding identical float-rounded state into both at seven ticks.

Notes:

- Measured on the archive above. The archive delivered since 21 October 2026 (SHA-256 86eff68a5bd168f03bb6513b5c17e2eb5062139be1a6d4fa236a70288138c11e) was rebuilt from it with only its LICENSE file rewritten for licensing; the code, tests and benchmark tools are byte-identical.
- The catalogue's figures (257 µs per tick and 17.6× over single-thread scalar) predate this build and were not reproduced; they came from the counterflow scenario only, in which no agent is ever deflected. The engine Vlaander delivers is the one measured here.
- The VM was shared (1-minute load average 0.6–2.7 during these runs) and has 2 physical cores, on which 4 threads scale about 2.6× over 1; a machine with more physical cores has not been measured.
- Differentiable mode costs 1.7× (counterflow) to 3.3× (swap) the plain solve.
- In the swap run KIN ended with about 7% more overlapping agent pairs than RVO2-3D (120,188 vs 112,404 summed over 300 ticks; deepest 0.102 m vs 0.106 m). Both are ORCA in a fully jammed centre at dt 0.1 s; the trajectories diverge only by round-off, and neither library is safer.
- The RVO2-3D ratio spans 1.2–3.7× because RVO2-3D's own timing varied between runs from identical builds (single-thread counterflow 3,125 µs in the run recorded in docs/bench-2026-10-08.txt, about 5,000 µs in the 2026-10-09 runs), while KIN's times agreed within about 13% (the widest pair: single-thread AVX2 grid counterflow, 1,994 µs on 2026-10-08 and 1,757 µs on 2026-10-09); the cause was not established, so treat the ratio as indicative.
- RVO2-3D computes in single precision and KIN in double; the residual velocity differences are float round-off.
- The AVX-512 path was not measured: this CPU has no AVX-512.
