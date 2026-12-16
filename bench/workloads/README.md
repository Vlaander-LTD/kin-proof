# Workloads

One file per workload, describing its inputs and parameters (sizes, rates, durations, pinning), read by
`engine_run` in `../harness/engine.sh`. Workloads are public so anyone can see exactly what was measured;
they must match the method recorded for each "Measured by Vlaander" figure in `CLAIMS.md`.

| Workload | Measures |
|---|---|
| [`counterflow.md`](counterflow.md) | Fixed per-tick cost; no agent is ever deflected |
| [`swap.md`](swap.md) | Dense avoidance; about 960 of 1,024 agents deflected per tick |
