# Workload: counterflow

Fixed per-tick cost, with no avoidance active. Used by `kin-bench` and by the KIN vs RVO2-3D head-to-head;
re-created for RVO2-3D alone in `../rvo2-3d/rvo2_side.cpp`.

| Parameter | Value |
|---|---|
| Agents | 1,024 |
| Start | 8 × 8 × 16 lattice, pitch 1.2 m, filled x fastest, then y, then z |
| Jitter | each coordinate + 0.3 m × (u − 0.5), u uniform in [0, 1): xorshift64 (shifts 13, 7, 17) seeded `0x0123456789ABCDEF`, top 53 bits / 2^53, drawn x, y, z per agent |
| Preferred and initial velocity | ±1.5 m/s along z: + where (column + row) is even, − where odd |
| Radius / max speed | 0.4 m / 2 m/s |
| Time horizon | 2 s (KIN hierarchical mode: long horizon 6 s) |
| Neighbour distance / max neighbours | 4 m / 16 |
| Time step | 0.1 s |
| Ticks | 30 warm-up, 300 timed |
| Threads | 1 and 4 |

The interleaved lanes never conflict, so no velocity obstacle is ever active: no agent is deflected and every linear programme returns the preferred velocity. What it
measures is neighbour search, half-space construction and the feasibility check, not avoidance.

Expected deterministic outputs: 0 overlapping pairs, deepest overlap 0, for both libraries.
