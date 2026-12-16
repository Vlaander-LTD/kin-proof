// rvo2_side: the RVO2-3D half of Vlaander's KIN vs RVO2-3D head-to-head, rebuilt in public.
//
// Copyright 2026 Vlaander LTD. Licensed under the Apache License, Version 2.0 (see LICENSE).
//
// This program links only RVO2-3D (https://github.com/snape/RVO2-3D, Apache-2.0), fetched at a
// pinned commit by run.sh; it contains no KIN code. It re-creates the two workloads described in
// ../workloads/ (counterflow and swap, 1,024 agents) and times RVO2-3D's doStep() the way the
// kin-vs-rvo2 harness in the KIN source archive does:
//
//   * one RVOSimulator per run; every agent added with neighbour distance 4 m, K = 16,
//     time horizon 2 s, radius 0.4 m, max speed 2 m/s; time step 0.1 s;
//   * steady_clock around doStep() only (RVO2-3D's k-d tree build, neighbour query, ORCA and
//     position update); preferred-velocity updates and the overlap count are outside the timed region;
//   * 30 warm-up ticks, then 300 timed ticks; median, p10 and p90 of the timed ticks;
//   * after every timed tick, every agent pair with centre distance < r_i + r_j is counted, and the
//     deepest overlap is recorded (brute force, in double precision, outside the timed region).
//
// Output rows have the same layout as the RVO2-3D rows of kin-vs-rvo2, so they can be compared line
// by line with the raw logs in ../../results/. Overlap counts and depths depend only on the scenario
// and RVO2-3D's arithmetic, so they should match the logs exactly with the same compiler and flags;
// timings depend on the machine.
//
// Usage: rvo2-side [--scenario counterflow|swap|all] [--agents N] [--ticks T] [--warmup W] [--threads LIST]
//   LIST is comma-separated, default "1,4".
#include <omp.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

#include "RVOSimulator.h"
#include "Vector3.h"

namespace {

constexpr double kTimeStep = 0.1;       // s
constexpr double kNeighbourDist = 4.0;  // m
constexpr std::size_t kMaxNeighbours = 16U;
constexpr double kRadius = 0.4;         // m
constexpr double kMaxSpeed = 2.0;       // m/s
constexpr double kTimeHorizon = 2.0;    // s
constexpr double kSpacing = 1.2;        // m, lattice pitch
constexpr double kJitter = 0.3;         // m, full width of the uniform jitter per axis
constexpr double kCruise = 1.5;         // m/s, preferred speed in both workloads

enum class Workload { Counterflow, Swap };

const char* workload_name(Workload w) { return w == Workload::Swap ? "swap" : "counterflow"; }

// xorshift64 with a fixed seed, mapped to [0, 1) with 53 bits; the lattice jitter is drawn in
// x, y, z order for each agent, agents in x-fastest, then y, then z order (see ../workloads/).
class Jitter {
 public:
  double next() {
    state_ ^= state_ << 13U;
    state_ ^= state_ >> 7U;
    state_ ^= state_ << 17U;
    return static_cast<double>(state_ >> 11U) / 9007199254740992.0;
  }

 private:
  std::uint64_t state_ = 0x0123456789ABCDEFULL;
};

struct Cohort {
  Workload workload = Workload::Counterflow;
  std::size_t n = 0U;
  std::vector<double> x;     // positions, 3 per agent
  std::vector<double> v;     // initial velocities
  std::vector<double> pref;  // preferred velocities
  std::vector<double> goal;  // swap only

  void steer() {  // swap: head for the goal at 1.5 m/s, slowing inside 1.5 m of it
    if (workload != Workload::Swap) return;
    for (std::size_t a = 0U; a < n; ++a) {
      double d[3];
      double len2 = 0.0;
      for (std::size_t k = 0U; k < 3U; ++k) {
        d[k] = goal[3U * a + k] - x[3U * a + k];
        len2 += d[k] * d[k];
      }
      const double len = std::sqrt(len2);
      const double scale = len > kCruise ? kCruise / len : 1.0;
      for (std::size_t k = 0U; k < 3U; ++k) pref[3U * a + k] = scale * d[k];
    }
  }
};

Cohort build_cohort(Workload w, std::size_t n) {
  Cohort c;
  c.workload = w;
  c.n = n;
  c.x.assign(3U * n, 0.0);
  c.v.assign(3U * n, 0.0);
  c.pref.assign(3U * n, 0.0);
  c.goal.assign(3U * n, 0.0);
  Jitter jitter;
  double centroid[3] = {0.0, 0.0, 0.0};
  std::size_t a = 0U;
  for (unsigned layer = 0U; a < n; ++layer) {
    for (unsigned row = 0U; row < 8U && a < n; ++row) {
      for (unsigned col = 0U; col < 8U && a < n; ++col, ++a) {
        const unsigned cell[3] = {col, row, layer};
        for (std::size_t k = 0U; k < 3U; ++k) {
          c.x[3U * a + k] = static_cast<double>(cell[k]) * kSpacing + kJitter * (jitter.next() - 0.5);
          centroid[k] += c.x[3U * a + k];
        }
        if (w == Workload::Counterflow) {  // lanes along z, alternating direction like a checkerboard
          const double sign = ((col + row) % 2U == 0U) ? 1.0 : -1.0;
          c.pref[3U * a + 2U] = kCruise * sign;
          c.v[3U * a + 2U] = kCruise * sign;
        }
      }
    }
  }
  if (w == Workload::Swap) {  // goal: the point reflection through the cohort's centroid
    for (std::size_t k = 0U; k < 3U; ++k) centroid[k] /= static_cast<double>(n);
    for (std::size_t i = 0U; i < 3U * n; ++i) c.goal[i] = 2.0 * centroid[i % 3U] - c.x[i];
    c.steer();
  }
  return c;
}

RVO::Vector3 as_float3(const std::vector<double>& s, std::size_t a) {
  return RVO::Vector3(static_cast<float>(s[3U * a]), static_cast<float>(s[3U * a + 1U]),
                      static_cast<float>(s[3U * a + 2U]));
}

struct Result {
  double median = 0.0, p10 = 0.0, p90 = 0.0;
  unsigned long long overlap_pairs = 0U;
  double deepest = 0.0;
};

void tally_overlaps(const Cohort& c, Result& r) {
  const double contact = 2.0 * kRadius;
  for (std::size_t i = 0U; i < c.n; ++i) {
    for (std::size_t j = i + 1U; j < c.n; ++j) {
      double d2 = 0.0;
      for (std::size_t k = 0U; k < 3U; ++k) {
        const double d = c.x[3U * i + k] - c.x[3U * j + k];
        d2 += d * d;
      }
      if (d2 < contact * contact) {
        ++r.overlap_pairs;
        r.deepest = std::max(r.deepest, contact - std::sqrt(d2));
      }
    }
  }
}

Result run(Workload w, std::size_t n, int threads, unsigned ticks, unsigned warmup) {
  omp_set_num_threads(threads);
  Cohort c = build_cohort(w, n);
  RVO::RVOSimulator sim;
  sim.setTimeStep(static_cast<float>(kTimeStep));
  for (std::size_t a = 0U; a < n; ++a) {
    sim.addAgent(as_float3(c.x, a), static_cast<float>(kNeighbourDist), kMaxNeighbours,
                 static_cast<float>(kTimeHorizon), static_cast<float>(kRadius), static_cast<float>(kMaxSpeed),
                 as_float3(c.v, a));
    sim.setAgentPrefVelocity(a, as_float3(c.pref, a));
  }
  Result r;
  std::vector<double> us;
  us.reserve(ticks);
  for (unsigned t = 0U; t < warmup + ticks; ++t) {
    const auto t0 = std::chrono::steady_clock::now();
    sim.doStep();  // the timed region
    const auto t1 = std::chrono::steady_clock::now();
    for (std::size_t a = 0U; a < n; ++a) {
      const RVO::Vector3& p = sim.getAgentPosition(a);
      c.x[3U * a] = p.x();
      c.x[3U * a + 1U] = p.y();
      c.x[3U * a + 2U] = p.z();
    }
    if (t >= warmup) {
      us.push_back(std::chrono::duration<double, std::micro>(t1 - t0).count());
      tally_overlaps(c, r);
    }
    c.steer();
    for (std::size_t a = 0U; a < n; ++a) sim.setAgentPrefVelocity(a, as_float3(c.pref, a));
  }
  std::sort(us.begin(), us.end());
  r.median = us[us.size() / 2U];
  r.p10 = us[us.size() / 10U];
  r.p90 = us[us.size() * 9U / 10U];
  return r;
}

[[noreturn]] void usage() {
  std::fprintf(stderr,
               "usage: rvo2-side [--scenario counterflow|swap|all] [--agents N] [--ticks T] [--warmup W] "
               "[--threads 1,4]\n");
  std::exit(2);
}

}  // namespace

int main(int argc, char** argv) {
  std::size_t n = 1024U;
  unsigned ticks = 300U, warmup = 30U;
  std::string which = "all";
  std::vector<int> thread_counts = {1, 4};
  for (int i = 1; i < argc; ++i) {
    const char* arg = argv[i];
    if (i + 1 >= argc) usage();
    const char* val = argv[++i];
    if (std::strcmp(arg, "--scenario") == 0) {
      which = val;
    } else if (std::strcmp(arg, "--agents") == 0) {
      n = std::strtoul(val, nullptr, 10);
    } else if (std::strcmp(arg, "--ticks") == 0) {
      ticks = static_cast<unsigned>(std::strtoul(val, nullptr, 10));
    } else if (std::strcmp(arg, "--warmup") == 0) {
      warmup = static_cast<unsigned>(std::strtoul(val, nullptr, 10));
    } else if (std::strcmp(arg, "--threads") == 0) {
      thread_counts.clear();
      for (const char* p = val; *p != '\0';) {
        char* end = nullptr;
        thread_counts.push_back(static_cast<int>(std::strtol(p, &end, 10)));
        p = (*end == ',') ? end + 1 : end;
        if (thread_counts.back() < 1) usage();
      }
    } else {
      usage();
    }
  }
  if (n < 2U || ticks < 10U || (which != "all" && which != "counterflow" && which != "swap")) usage();

  std::printf("rvo2-side: %zu agents, %u timed ticks (+%u warm-up), RVO2-3D only\n", n, ticks, warmup);
  for (Workload w : {Workload::Counterflow, Workload::Swap}) {
    if (which != "all" && which != workload_name(w)) continue;
    std::printf("\n=== scenario: %s ===\n", workload_name(w));
    std::printf("%-24s %11s %9s %9s %13s %13s\n", "configuration", "median[us]", "p10", "p90", "overlap pairs",
                "max depth[m]");
    for (int th : thread_counts) {
      const Result r = run(w, n, th, ticks, warmup);
      char label[48];
      std::snprintf(label, sizeof label, "RVO2-3D (float) %dT", th);
      std::printf("%-24s %11.1f %9.1f %9.1f %13llu %13.3g\n", label, r.median, r.p10, r.p90, r.overlap_pairs,
                  r.deepest);
    }
  }
  return 0;
}
