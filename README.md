# KIN: Kinematics Core — 3D Differentiable ORCA IP

A C++20 source library that resolves, once per tick, a collision-avoiding velocity for every agent of a three-dimensional cohort using Optimal Reciprocal Collision Avoidance, with three extensions: analytic Jacobians, hierarchical time horizons, and the two combined.

**Status:** Available
**Licence and price:** https://www.vlaander.com/products/kin/ ("License this")
**Source archive SHA-256 (what a licensee receives):** `86eff68a5bd168f03bb6513b5c17e2eb5062139be1a6d4fa236a70288138c11e`

## What this engine is

The engine's description on vlaander.com, copied verbatim (catalogue data of 2026-12-06):

The asset implements the standard two-case ORCA algorithm from the published description (no third-party ORCA code is used or derived from) and adds three extensions: a differentiable mode returning closed-form analytic Jacobians of each resolved velocity with respect to every input of the agent and its neighbours; hierarchical multi-horizon planning, where each neighbour pair chooses its time horizon from its closing speed inside the half-space kernel, so there is still exactly one linear programme per agent per tick; and a combined differentiable-hierarchical mode whose Jacobians include the horizon selector's derivative.

Without derivatives, a pipeline that differentiates through ORCA has to fall back on finite differences, with their noise floor and extra solves. Here a Jacobian costs one small KKT solve per agent, step() performs no heap allocation, and the solver in the production planner is the same code that returns the gradients at training time.

Verification on the delivered code: 12,016 of 12,016 feasible linear programmes and 2,500 of 2,500 infeasible (minimax) cases agree with a separately written long-double reference solver; analytic Jacobians agree with finite differences at 640 of 640 random configurations; 17 of 17 test targets pass on GCC and Clang (18 of 18 with the Python binding), and 17 of 17 under ASan+UBSan and TSan; 1.37 million fuzz executions found no crash. The code is written to MISRA C++:2023 guidance, not certified.

## KIN against RVO2-3D: what Vlaander measured

Vlaander ran KIN and RVO2-3D (https://github.com/snape/RVO2-3D, Apache-2.0, commit
`c726b3c537639ca2cf202c49bcae0f6b7889f344`) on the same machine, with the same compiler, on the same two
1,024-agent workloads. The published result, from the product page (catalogue data of 2026-12-06):

- **Versus RVO2-3D on the same machine**: 1.2–3.7× faster across both scenarios at 1 and 4 threads
  (2.2–3.7× in two quiet-window runs from the delivered archive; 1.2–2.2× in the run recorded in the
  source's docs/bench-2026-10-08.txt); per-agent velocities within 0.0009 m/s, 0 agents over 1 cm/s.
- Treat the ratio as indicative. RVO2-3D's own timing varied between runs from identical builds
  (single-thread counterflow 3,125 µs on 2026-10-08, about 5,000 µs on 2026-10-09) while KIN's times
  agreed within about 13%; the cause was not established.
- RVO2-3D computes in single precision and KIN in double; the residual velocity differences are float
  round-off.
- In the swap workload KIN ended with about 7% more overlapping agent pairs than RVO2-3D (120,188 vs
  112,404 summed over 300 ticks; deepest 0.102 m vs 0.106 m). Neither library is safer here.
- The machine: AMD EPYC 7763, GitHub Codespace (shared Azure VM), 4 vCPU on 2 physical cores, 15 GiB.
  It was shared with other workloads. KIN's AVX-512 path has never been executed (this CPU has no
  AVX-512); a machine with more physical cores has not been measured.

Where to read more:

| | |
|---|---|
| Method, timing boundary, every row of every run, limits | [`bench/rvo2-3d/README.md`](bench/rvo2-3d/README.md) |
| The two workloads, with every parameter | [`bench/workloads/`](bench/workloads/) |
| Raw logs of Vlaander's runs, unedited except as stated | [`results/`](results/) |
| Rebuild and rerun the RVO2-3D side yourself | `bench/rvo2-3d/run.sh` (below) |
| The benchmark write-up on vlaander.com | https://www.vlaander.com/benchmarks/kin/ and the [KIN vs RVO2-3D comparison](https://www.vlaander.com/compare/kin-vs-rvo2-3d/) |

### Rerun the RVO2-3D side

```bash
bench/rvo2-3d/run.sh            # clones RVO2-3D at the pinned commit into a temp dir, builds, runs
bench/rvo2-3d/run.sh "" --scenario swap --threads 1,2,4
```

Needs git, a C++20 compiler with OpenMP (Vlaander used GCC 14.3) and about a minute. The harness,
`bench/rvo2-3d/rvo2_side.cpp`, contains no KIN code; it re-creates the workloads and times
RVO2-3D's `doStep()` exactly as Vlaander's head-to-head did, and prints rows in the same layout as the
raw logs. The overlap counts depend only on the workload and RVO2-3D, so they are a check that you are
running the same workload: with GCC on x86-64, swap should give 112,404 overlapping pairs and a deepest
overlap of 0.106 m, counterflow 0 and 0 (another compiler or architecture may round differently).
Timings depend on your machine.

### Rerun the KIN side

The KIN side needs the KIN source, which ships to licensees only. The delivered archive contains
`build/kin-bench` (built by its CMake) and `scripts/bench_rvo2.sh`, which fetches RVO2-3D at the same
commit and runs both libraries in one process, including the per-agent agreement check. A licensee can
rerun the latency figures at their own agent count and density in a few minutes; the figures hold for
the machine above only.

## How to buy, and get the KIN side

- **Price:** 1,600 USDC ($1,600), one price, paid once, for a source-code licence. Terms and the
  Licence Agreement: https://www.vlaander.com/products/kin/ ("License this").
- **Who buys:** a business. A person at the buying company, its authorised signatory, gives the
  company's details, signs the Licence Agreement and pays. Vlaander verifies the business, then
  delivers the source archive, whose SHA-256 is pinned at the top of this file and in
  [catalog.json](https://www.vlaander.com/catalog.json).
- **AI agents:** an agent can get a free quote, without a key or sign-up, from Vlaander's MCP server
  at `https://api.vlaander.com/mcp/catalog?src=github` (Streamable HTTP): `get_engine` with `KIN` for the
  evidence, `request_quote` with `{"product":"KIN"}` for a firm price valid 24 hours. A quote commits
  no one; an agent cannot sign or pay, the person at the buying company does.

## What is public here, and what is not

| Public in this repository (Apache-2.0, see `LICENSE`) | Not public |
|---|---|
| Interfaces: a description in prose, no declarations yet (`interfaces/`) | The engine's source code |
| The RVO2-3D side of the head-to-head, rebuildable (`bench/rvo2-3d/`) | The KIN side of the head-to-head harness |
| The black-box acceptance suite skeleton (`acceptance/`) | Build logs from the sealed source |
| The benchmark harness skeleton, workloads and result schema (`bench/`) | Debug symbols |
| Raw logs of Vlaander's benchmark runs (`results/`) | |
| The workflows that build, test, benchmark and scan (`.github/`) | |
| Every claim, labelled measured or stated (`CLAIMS.md`) | |
| Known bugs and unmeasured claims (`OPEN-FINDINGS.md`) | |

RVO2-3D is not included; `bench/rvo2-3d/run.sh` downloads it from its upstream repository.

The source code is delivered under a commercial Licence Agreement, after payment and business
verification, as an archive whose SHA-256 is pinned above, in [catalog.json](https://www.vlaander.com/catalog.json) and in
Schedule 1 of the Licence Agreement. The Apache-2.0 licence covers only the files in this repository.

## Verification before and after you buy

Planned, not yet built for KIN: each release of this repository is to publish a capped evaluation image
built inside CI from the sealed source (the source itself never enters this repository, its logs or its
artifacts), and attested benchmark results. No release has been made, so no evaluation image or attested
result exists yet; `bench/harness/engine.sh` and `acceptance/cases/` are skeletons. Until then, the
evidence before purchase is the method and raw logs here and the RVO2-3D side you can rerun.

Once a release exists:

```bash
gh attestation verify results/<date>-bench.json -R Vlaander-LTD/kin-proof
gh attestation verify oci://ghcr.io/vlaander-ltd/kin-eval:<version> -R Vlaander-LTD/kin-proof
docker run --rm ghcr.io/vlaander-ltd/kin-eval:<version> ./acceptance/run.sh
```

After purchase, check the archive you receive:

```bash
sha256sum KIN.tar.gz   # must equal source_sha256 in catalog.json
```

## Claims and findings

- [`CLAIMS.md`](CLAIMS.md): every published figure, labelled "Measured by Vlaander" or "Stated, not measured".
- [`OPEN-FINDINGS.md`](OPEN-FINDINGS.md): known bugs, open review findings and unmeasured claims, dated.
- The product page is the reference: https://www.vlaander.com/products/kin/. If this repository and the product page disagree, the product page is newer; please report the difference.

## Security

See [`SECURITY.md`](SECURITY.md). Do not report vulnerabilities in public issues.

---

Vlaander LTD, RC 8298878, Federal Republic of Nigeria. `CLAIMS.md`, `OPEN-FINDINGS.md` and the engine description above were rendered from the Vlaander catalogue by `apps/web/scripts/new-proof-repo.ts` in Vlaander-Shop; edit the catalogue there. The RVO2-3D sections, `bench/rvo2-3d/`, `bench/workloads/` and `results/` were written for this repository.
