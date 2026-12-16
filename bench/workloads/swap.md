# Workload: swap

Dense avoidance: every agent crosses the centre at once. Used by `kin-bench` and by the KIN vs RVO2-3D
head-to-head; re-created for RVO2-3D alone in `../rvo2-3d/rvo2_side.cpp`.

| Parameter | Value |
|---|---|
| Agents | 1,024 |
| Start | the same jittered lattice as `counterflow.md` (same generator and seed), initial velocity 0 |
| Goal | each agent's point reflection through the centroid of the starting positions |
| Preferred velocity | towards the goal at 1.5 m/s; within 1.5 m of the goal, the vector to the goal (so it slows down). Recomputed in double precision before every tick, outside the timed region |
| Radius / max speed | 0.4 m / 2 m/s |
| Time horizon | 2 s (KIN hierarchical mode: long horizon 6 s) |
| Neighbour distance / max neighbours | 4 m / 16 |
| Time step | 0.1 s |
| Ticks | 30 warm-up, 300 timed |
| Threads | 1 and 4 |

On KIN's trajectory about 960 of 1,024 agents are deflected per tick and the infeasible-LP (minimax)
fallback runs about 400 times per tick. It is the three-dimensional analogue of the antipodal "sphere"
example shipped with RVO2-3D.

Expected deterministic outputs, summed over the 300 timed ticks: RVO2-3D 112,404 overlapping pairs,
deepest 0.106 m; KIN 120,188 pairs, deepest 0.102 m (see `../../results/`).
