#!/usr/bin/env bash
# MRL 外部節點探測（Replay 用）— origin_signature: MrLiouWord
# 用法：tools/mrl_nodes_probe.sh <worker-name> [subdomain]   → 一行 TSV：name  health_http  root_http  signature_hit  health_service
# 批次：cut -f1 workers.tsv | xargs -P 16 -I{} tools/mrl_nodes_probe.sh {} > probe.tsv
# 只讀、不寫任何外部狀態；輸出不含個資（只取 service/name/worker 欄位）。
set -u
n="$1"; sub="${2:-z814241}"; base="https://$n.$sub.workers.dev"
tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
h=$(curl -sS -o "$tmp" -w "%{http_code}" --max-time 12 "$base/health" 2>/dev/null || echo ERR)
r=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 12 "$base/" 2>/dev/null || echo ERR)
sig=$(grep -o -m1 'MrLiouWord\|origin_signature\|mrl_asset' "$tmp" 2>/dev/null | head -1)
svc=$(python3 -I -c 'import json,sys
try:
    d=json.load(open(sys.argv[1])); print(d.get("service") or d.get("name") or d.get("worker") or "")
except Exception: print("")' "$tmp" 2>/dev/null)
printf "%s\t%s\t%s\t%s\t%s\n" "$n" "$h" "$r" "${sig:-}" "${svc:-}"
