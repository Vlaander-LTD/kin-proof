# Results

## Raw logs of Vlaander's runs

These are the logs behind the KIN figures in `CLAIMS.md`. Dates come from the timestamps inside each log
(UTC) and, for the 2026-10-08 log, from the KIN commit that recorded it; they agree with the folder names.

| File | What it is | Taken | SHA-256 of the original |
|---|---|---|---|
| `2026-10-08/bench-2026-10-08.txt` | `kin-bench` then `kin-vs-rvo2`, KIN development tree, recorded in KIN commit `b129ce3` (2026-10-08 13:53:50Z) as `docs/bench-2026-10-08.txt` | 13:39–13:40Z | `c9c2110e6d49a4defbdc22de0249619a1db2f6494e18976c81ce5ca6e3b91f43` |
| `2026-10-09/bench-kin.log` | `kin-bench --scenario all`, delivered archive | 13:38Z | `ef4f937aa9d625fd1a308605ba5a0cd44a9aa34c71b95285f11d02f9b18f2c1b` |
| `2026-10-09/bench-rvo2-1.log` | `scripts/bench_rvo2.sh … --scenario all`, delivered archive. **Excluded** (load rose from 0.52 to 4.89 during the run) | 13:40Z | `be86208cf8d39a548458323f34960166e15e3999b5d2b9b0d93a21663d864410` |
| `2026-10-09/bench-rvo2-2.log` | the same, run 2 | 13:43Z | `74c40451ace7c8fe2fcaf810809a1b0dd4e6017bc67d2f2799e0fd0ff36d8642` |
| `2026-10-09/bench-rvo2-3.log` | the same, run 3 | 13:45Z | `129d4eecab4f261a33958352c5a547999e9845dd4998881a151fe573c473bd9b` |
| `2026-12-16-rvo2-side-check/rvo2-side.log` | `bench/rvo2-3d/run.sh` from this repository, a check that the public harness reproduces the RVO2-3D overlap counts; its timings are not a published figure | 02:06Z | (written here) |

The 2026-10-09 runs used the delivered archive with SHA-256
`0b89c03cdf51ca0d15c6c57457fc34e306c9270a0a3b86f216cbe969e9452d60`, packed from KIN commit `b129ce3`,
unpacked and mounted read-only, built in a Debian 12 container with GCC 14.3 (the `# cmd:` line of each
log). Every log records `/proc/loadavg` before and after the run.

**What was changed.** `2026-10-08/bench-2026-10-08.txt` and `2026-10-09/bench-kin.log` are byte-identical
to the originals. In the three `2026-10-09/bench-rvo2-*.log` files, the Ninja build lines that named a KIN
source file, and the line that links KIN's library, are replaced by `[n/18] [KIN build step: file name removed]`; nothing else is changed. The SHA-256 above is
of the unredacted original, which Vlaander keeps and can show a licensee. `SHA256SUMS` lists the files as
published here.

## Attested results (none yet)

One JSON file per benchmark run, named `<YYYY-MM-DD>-bench.json`, matching `bench/bench.schema.json`.
Each file is produced by `.github/workflows/bench.yml` on an ephemeral runner and attested by GitHub
Actions; a maintainer adds it here by pull request. Verify one with:

```bash
gh attestation verify results/<date>-bench.json -R Vlaander-LTD/kin-proof
```

The `source_sha256` in each file must equal `source_sha256` for KIN in https://www.vlaander.com/catalog.json at the
time of the run. A result measured on an earlier archive keeps that archive's hash.
