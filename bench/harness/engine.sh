#!/usr/bin/env bash
# Engine-specific hooks for KIN, sourced by bench/build.sh and bench/run.sh. This is the
# skeleton: each hook fails until it is written for the engine. Keep the hooks quiet about the source
# (no file listings, no compiler output on stdout from engine_run).

# engine_build <src_dir> <build_dir>: build the benchmark targets from the extracted sealed source.
engine_build() {
  echo "engine_build is not written for KIN yet (bench/harness/engine.sh)" >&2
  return 2
}

# engine_run <build_dir> <workloads_dir>: run every workload and print a JSON array of
# {workload, metric, unit, value, samples, notes} objects on stdout (see bench.schema.json).
engine_run() {
  echo "engine_run is not written for KIN yet (bench/harness/engine.sh)" >&2
  return 2
}

# engine_toolchain: print a JSON object of the compiler and runtime versions used, e.g.
# {"cxx": "g++ 13.3.0", "cmake": "3.28.3"}.
engine_toolchain() {
  echo '{}'
}
