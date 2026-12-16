# How Vlaander measured KIN against RVO2-3D

This is the method behind the "Versus RVO2-3D on the same machine" figure in [`../../CLAIMS.md`](../../CLAIMS.md),
with every row of every run. Each number below is copied from a raw log in [`../../results/`](../../results/)
or from the catalogue text in `CLAIMS.md`; the file is named next to each table.

## What was compared

| | KIN | RVO2-3D |
|---|---|---|
| Code | The delivered KIN source archive (SHA-256 `0b89c03c…9452d60`, see `CLAIMS.md`) for the 2026-10-09 runs; for the 2026-10-08 run, the KIN development tree, whose log was committed in `b129ce3`, the commit the delivered archive was packed from (that commit changed only documentation) | https://github.com/snape/RVO2-3D at commit `c726b3c537639ca2cf202c49bcae0f6b7889f344`, Apache-2.0 (checked in its `LICENSE` at that commit) |
| Arithmetic | double | float |
| Neighbour search | exact K-nearest on a uniform grid, inside `step()` | k-d tree, inside `doStep()` |
| Threads | OpenMP, 1 or 4 | OpenMP, 1 or 4 (`omp_set_num_threads`) |
| SIMD | scalar or AVX2 (AVX-512 never executed: the CPU has none) | none |
| Compiler | GCC 14.3, `-O3`, CMake Release, KIN's flags as shipped | the same GCC, C++20, `-O3 -DNDEBUG`, `-fPIC`, OpenMP; RVO2-3D's own hardening flags not used |

Both ran in one process (`kin-vs-rvo2`, a harness in the KIN archive's `bench/`), built by the KIN
archive's CMake from an RVO2-3D checkout that `scripts/bench_rvo2.sh` clones at the pinned commit into a
scratch directory. RVO2-3D is not vendored in KIN or in this repository.

## Parameters

Both libraries get the same agents: radius 0.4 m, max speed 2 m/s, time horizon 2 s, neighbour distance
4 m, at most 16 neighbours, time step 0.1 s. Workloads: [`../workloads/counterflow.md`](../workloads/counterflow.md)
and [`../workloads/swap.md`](../workloads/swap.md), 1,024 agents each. 30 warm-up ticks, then 300 timed
ticks; median, p10 and p90 of the timed ticks are reported.

## The timing boundary

`steady_clock` is read immediately before and after the measured call, per tick.

- **RVO2-3D**: `RVOSimulator::doStep()`, which builds the k-d tree, queries neighbours, solves ORCA for
  every agent and updates positions.
- **KIN**: one call to the public `kin::Solver::step()` plus the caller's position update, because KIN
  does not integrate positions (see `../../interfaces/README.md`). In outline:

  ```cpp
  t0 = steady_clock::now();
  status = solver.step(n, inputs, outputs);   // neighbour search + ORCA for every agent
  for each agent: velocity = output velocity; position += 0.1 s * output velocity;
  t1 = steady_clock::now();
  ```

  The solver is created once per configuration, before the loop, with the parameters above, a SIMD level
  (scalar or AVX2) and a thread count (1 or 4).
- Outside the timed region, for both: setting the next tick's preferred velocities, copying positions out,
  and counting overlaps.

## The three measurements

1. **Agreement.** At ticks 0, 10, 30, 60, 100, 200 and 300 of KIN's own swap and counterflow
   trajectories, the state is rounded to float, so that both libraries see bit-identical inputs, and fed
   to both for a single step (KIN scalar, 1 thread; RVO2-3D 1 thread). Reported per checkpoint: agents
   deflected from their preferred velocity, max and mean |v_KIN − v_RVO2|, and agents differing by more
   than 1e-4 and 1e-2 m/s.
2. **Latency.** Each library runs its own 330-tick trajectory per configuration, timed as above.
3. **Overlap over the run.** After every timed tick, every pair with centre distance below r_i + r_j is
   counted (brute force, double precision) and the deepest overlap recorded; the count is summed over
   the 300 timed ticks.

## Runs

| Run | Log | 1-minute load (before → after) | Used |
|---|---|---|---|
| 2026-10-08 13:39Z, KIN development tree | `results/2026-10-08/bench-2026-10-08.txt` | 3.41 → 3.85 | yes: the 1.2–2.2× range |
| 2026-10-09 13:40Z, delivered archive | `results/2026-10-09/bench-rvo2-1.log` | 0.52 → 4.89 | **no**: see below |
| 2026-10-09 13:43Z, delivered archive | `results/2026-10-09/bench-rvo2-2.log` | 0.58 → 1.51 | yes |
| 2026-10-09 13:45Z, delivered archive | `results/2026-10-09/bench-rvo2-3.log` | 1.98 → 2.65 | yes |

Run 1 of 2026-10-09 is excluded: another workload started on the shared VM part-way through (load rose
from 0.52 to 4.89), RVO2-3D at 4 threads came out slower than at 1 thread (11,691 vs 6,942 µs), and KIN's
4-thread swap tick was 5,021 µs against 1,083 µs in `bench-kin.log` minutes earlier. Its ratios (up to
14.89×) are interference, not a measurement, and are not used anywhere. The log is kept so the exclusion
can be checked.

## Agreement (identical in every run)

From all four logs; swap:

| Tick | Deflected agents | max \|dv\| (m/s) | mean (m/s) | > 1e-4 m/s | > 1e-2 m/s |
|---|---|---|---|---|---|
| 0 | 1024 / 1024 | 3.58e-07 | 1.9e-08 | 0 | 0 |
| 10 | 1024 / 1024 | 4.16e-07 | 4.78e-08 | 0 | 0 |
| 30 | 1024 / 1024 | 2.96e-06 | 1.28e-07 | 0 | 0 |
| 60 | 1024 / 1024 | 1.88e-05 | 3.5e-07 | 0 | 0 |
| 100 | 1024 / 1024 | 0.000899 | 1.73e-06 | 2 | 0 |
| 200 | 981 / 1024 | 1.16e-05 | 2.52e-07 | 0 | 0 |
| 300 | 825 / 1024 | 1.6e-05 | 2.38e-07 | 0 | 0 |

Counterflow: 0 agents deflected and a difference of 0 at every checkpoint. This is the source of "per-agent
velocities within 0.0009 m/s, 0 agents over 1 cm/s". The residual is float round-off (RVO2-3D computes in
single precision).

## Latency, median µs per tick

"Ratio" is RVO2-3D's median at the same thread count divided by KIN's, as printed in the log.

### 2026-10-08 (`results/2026-10-08/bench-2026-10-08.txt`)

| Scenario | Configuration | median | p10 | p90 | Ratio |
|---|---|---|---|---|---|
| counterflow | RVO2-3D (float) 1T | 3124.8 | 3090.5 | 3483.1 | |
| counterflow | RVO2-3D (float) 4T | 1263.2 | 1246.5 | 1493.2 | |
| counterflow | KIN scalar grid 1T | 2521.2 | 2341.9 | 3289.8 | 1.24× |
| counterflow | KIN avx2 grid 1T | 1994.1 | 1813.9 | 2114.9 | 1.57× |
| counterflow | KIN scalar grid 4T | 930.7 | 884.8 | 2625.4 | 1.36× |
| counterflow | KIN avx2 grid 4T | 762.6 | 734.2 | 2150.5 | 1.66× |
| swap | RVO2-3D (float) 1T | 6074.8 | 5412.4 | 6689.9 | |
| swap | RVO2-3D (float) 4T | 2358.7 | 2163.1 | 4826.6 | |
| swap | KIN scalar grid 1T | 3673.5 | 3512.7 | 4186.5 | 1.65× |
| swap | KIN avx2 grid 1T | 3009.1 | 2862.7 | 3233.8 | 2.02× |
| swap | KIN scalar grid 4T | 1267.7 | 1224.7 | 1493.1 | 1.86× |
| swap | KIN avx2 grid 4T | 1071.5 | 1018.3 | 2653.4 | 2.20× |

### 2026-10-09, run 2 (`results/2026-10-09/bench-rvo2-2.log`)

| Scenario | Configuration | median | p10 | p90 | Ratio |
|---|---|---|---|---|---|
| counterflow | RVO2-3D (float) 1T | 5032.6 | 4997.0 | 5636.3 | |
| counterflow | RVO2-3D (float) 4T | 1899.7 | 1882.4 | 2367.1 | |
| counterflow | KIN scalar grid 1T | 2271.2 | 2213.5 | 2458.8 | 2.22× |
| counterflow | KIN avx2 grid 1T | 1757.5 | 1712.8 | 2034.4 | 2.86× |
| counterflow | KIN scalar grid 4T | 859.2 | 833.4 | 937.0 | 2.21× |
| counterflow | KIN avx2 grid 4T | 696.1 | 667.5 | 2887.3 | 2.73× |
| swap | RVO2-3D (float) 1T | 10688.6 | 9153.3 | 11892.5 | |
| swap | RVO2-3D (float) 4T | 3992.7 | 3511.0 | 8426.5 | |
| swap | KIN scalar grid 1T | 3374.1 | 3215.8 | 3534.5 | 3.17× |
| swap | KIN avx2 grid 1T | 2866.1 | 2705.5 | 2993.2 | 3.73× |
| swap | KIN scalar grid 4T | 1240.0 | 1180.5 | 1304.6 | 3.22× |
| swap | KIN avx2 grid 4T | 1073.5 | 1014.5 | 1307.5 | 3.72× |

### 2026-10-09, run 3 (`results/2026-10-09/bench-rvo2-3.log`)

| Scenario | Configuration | median | p10 | p90 | Ratio |
|---|---|---|---|---|---|
| counterflow | RVO2-3D (float) 1T | 5009.7 | 4992.0 | 5569.5 | |
| counterflow | RVO2-3D (float) 4T | 1908.3 | 1888.5 | 2234.8 | |
| counterflow | KIN scalar grid 1T | 2292.6 | 2235.1 | 2571.6 | 2.19× |
| counterflow | KIN avx2 grid 1T | 1772.3 | 1721.7 | 2094.6 | 2.83× |
| counterflow | KIN scalar grid 4T | 864.1 | 837.0 | 1142.8 | 2.21× |
| counterflow | KIN avx2 grid 4T | 697.7 | 669.1 | 1427.1 | 2.74× |
| swap | RVO2-3D (float) 1T | 10773.3 | 9231.7 | 11806.1 | |
| swap | RVO2-3D (float) 4T | 3966.6 | 3524.4 | 4882.2 | |
| swap | KIN scalar grid 1T | 3418.8 | 3194.9 | 3796.7 | 3.15× |
| swap | KIN avx2 grid 1T | 3015.0 | 2739.5 | 3906.8 | 3.57× |
| swap | KIN scalar grid 4T | 1273.7 | 1193.2 | 2718.1 | 3.11× |
| swap | KIN avx2 grid 4T | 1091.0 | 1032.2 | 1862.1 | 3.64× |

Across the three used runs the ratios span 1.24× to 3.73×: the published "1.2–3.7×". The two
2026-10-09 runs span 2.19× to 3.73× ("2.2–3.7×"); the 2026-10-08 run 1.24× to 2.20× ("1.2–2.2×").

## Overlap over the run (identical in every run)

| Scenario | Library | Overlapping pairs, summed over 300 ticks | Deepest overlap |
|---|---|---|---|
| counterflow | RVO2-3D | 0 | 0 |
| counterflow | KIN | 0 | 0 |
| swap | RVO2-3D | 112,404 | 0.106 m |
| swap | KIN | 120,188 | 0.102 m |

KIN has about 7% more overlapping pairs in swap. Both are ORCA in a fully jammed centre at dt 0.1 s; the
two trajectories diverge only by round-off, and neither library is safer.

## Limits

- **Shared VM.** A GitHub Codespace on Azure: AMD EPYC 7763, 4 vCPU on 2 physical cores (SMT), 15 GiB,
  shared with other workloads. Each log records `/proc/loadavg` before and after.
- **2 physical cores.** The 4-thread rows run on 2 cores with SMT. A machine with more physical cores has
  not been measured, for either library.
- **AVX-512 never executed.** KIN's AVX-512 path is compiled but this CPU has no AVX-512; it was not
  measured and is opt-in, not auto-selected.
- **The ratio is indicative.** RVO2-3D's single-thread counterflow median was 3,124.8 µs on 2026-10-08
  and 5,032.6 and 5,009.7 µs on 2026-10-09, from identical builds, while KIN's times agreed within about 13%. The
  cause was not established. Rerun both on your own hardware before relying on a ratio.
- **Precision differs.** RVO2-3D is single precision, KIN double; neither was changed to match the other.
- **One agent count and density.** 1,024 agents on a 1.2 m lattice with 16 neighbours; other sizes were
  not measured.

## What you can rerun

- **The RVO2-3D side, now:** `./run.sh [work-dir] [--scenario counterflow|swap|all] [--threads 1,4]`.
  `rvo2_side.cpp` is an independent, KIN-free re-creation of the RVO2-3D half of `kin-vs-rvo2`: the same
  workloads, the same RVO2-3D calls and timing boundary, the same output layout. It cannot reproduce the
  agreement check, which needs KIN. Its overlap counts are deterministic for a given compiler and
  architecture, so they check that you are running the same workload: with GCC on x86-64, swap 112,404
  pairs and 0.106 m, counterflow 0. A check run of this script on
  2026-12-16 (GCC 13.3 on the same type of Codespace) gave exactly those counts:
  `results/2026-12-16-rvo2-side-check/rvo2-side.log`. Its timings were taken only to show the script
  runs; they are not a published figure.
- **The KIN side, after delivery:** the archive's `scripts/bench_rvo2.sh [work-dir] --scenario all`
  builds `kin-vs-rvo2` with both libraries and prints the tables above, and `build/kin-bench --scenario all`
  prints KIN's own configurations.
