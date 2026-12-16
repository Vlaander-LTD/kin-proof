# KIN interfaces

Declarations only: public headers, API signatures, OpenAPI documents or `.proto` files that describe how
a licensee's code talks to KIN. No implementation is published here.

Add a file only if it contains declarations and nothing that would let someone rebuild the engine. Each
file states the source commit it was extracted from.

No declaration file has been added for KIN yet. In prose, the public surface a licensee's code uses, as far
as it is needed to read the benchmark's timing boundary (`../bench/rvo2-3d/README.md`):

- **C++20 API** (`namespace kin`): a `Solver`, created once from a `Config` (maximum agent count, time
  step, neighbour distance, maximum neighbours, SIMD level `Auto`, `Scalar` or `Avx2`, thread count).
  `Solver::step(count, inputs, outputs)` takes per-agent positions, velocities, preferred velocities,
  radii, maximum speeds and time horizons, and writes one resolved velocity per agent (and, in the
  differentiable modes, Jacobians). It returns a `Status`; an overlapping call on the same solver returns
  `Busy`. `step()` does not move agents: the caller integrates positions.
- **C99 ABI**: the same operations through an opaque solver handle, status codes and a single header.
- **Python** (optional): a pybind11/NumPy module over the same solver.

The headers themselves ship with the source archive.
