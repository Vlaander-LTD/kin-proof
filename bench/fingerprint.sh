#!/usr/bin/env bash
# Prints a JSON description of the machine a benchmark ran on (the "host" object in bench.schema.json),
# so a result can be compared only with results from comparable hardware. No secrets, no hostnames.
set -euo pipefail

cpu_model="$(awk -F': ' '/^model name/ {print $2; exit}' /proc/cpuinfo 2>/dev/null || true)"
[[ -n "$cpu_model" ]] || cpu_model="$(uname -m)"
mem_kib="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo 2>/dev/null || echo 0)"
os_name="unknown"
if [[ -r /etc/os-release ]]; then
  # shellcheck source=/dev/null
  os_name="$(. /etc/os-release && echo "${PRETTY_NAME:-unknown}")"
fi
virt="$(systemd-detect-virt 2>/dev/null || echo unknown)"
governor="$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo unknown)"

jq -n \
  --arg cpu_model "$cpu_model" \
  --argjson logical_cpus "$(nproc)" \
  --argjson memory_mib "$((mem_kib / 1024))" \
  --arg kernel "$(uname -r)" \
  --arg arch "$(uname -m)" \
  --arg os "$os_name" \
  --arg virtualization "$virt" \
  --arg cpu_governor "$governor" \
  --arg runner_label "${BENCH_RUNNER_LABEL:-vultr-bench}" \
  '{cpu_model: $cpu_model, logical_cpus: $logical_cpus, memory_mib: $memory_mib, kernel: $kernel,
    arch: $arch, os: $os, virtualization: $virtualization, cpu_governor: $cpu_governor,
    runner_label: $runner_label}'
