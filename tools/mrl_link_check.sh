#!/usr/bin/env bash
# MRL 連結建構資料庫重放（Replay 用）— origin_signature: MrLiouWord
# 用法：tools/mrl_link_check.sh            → 檢查倉庫內部 Markdown 連結、線上端點、/pricing 付款連結與 /pricing.json 一致性
#      tools/mrl_link_check.sh --external → 另外探測 registry/MRL_LINK_INDEX.json 內所有 external_urls（約 250 次 GET）
# 只讀、不寫任何外部狀態；輸出不含個資。結果請以「只增不改」方式追加到 registry/MRL_LINK_INDEX.json 的 verification_runs。
set -u
cd "$(dirname "$0")/.." || exit 1
fail=0
echo "== internal markdown links"
python3 -I - <<'PY' || fail=1
import re,os,glob,sys
bad=0;total=0
for f in ['README.md']+glob.glob('docs/**/*.md',recursive=True)+glob.glob('registry/*.md'):
    s=open(f,encoding='utf-8').read()
    s=re.sub(r'```.*?```','',s,flags=re.S)   # 去除程式碼區塊
    s=re.sub(r'`[^`\n]*`','',s)              # 去除行內程式碼（文件中的範例不算連結）
    for m in re.finditer(r'\]\(([^)\s#]+)(?:#[^)]*)?\)',s):
        t=m.group(1)
        if t.startswith(('http://','https://','mailto:')): continue
        total+=1
        if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(f),t))):
            bad+=1; print("  BROKEN",f,t)
print(f"  total={total} broken={bad}")
sys.exit(1 if bad else 0)
PY
echo "== live endpoints"
for u in https://mrliouword-root.z814241.workers.dev/health https://mrliouword.com/pricing https://www.mrliouword.com/pricing https://mrliouword.com/pricing.json https://mrliouword.com/ https://mrliouword.com/club/api/health https://destiny.mrliouword.com/api/health https://app.mrliouword.com/ https://api.mrliouword.com/ https://mrl-apiworks.z814241.workers.dev/; do
  c=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 15 "$u" 2>/dev/null) || c=ERR
  printf "  %s %s\n" "$c" "$u"; [ "$c" = "200" ] || fail=1
done
echo "== stripe payment links on /pricing vs /pricing.json"
tmp="$(mktemp)"; tmpj="$(mktemp)"; trap 'rm -f "$tmp" "$tmpj"' EXIT
curl -sS --max-time 20 https://mrliouword.com/pricing 2>/dev/null | grep -oE 'https://buy\.stripe\.com/[A-Za-z0-9]+' | sort -u > "$tmp"
curl -sS --max-time 20 https://mrliouword.com/pricing.json 2>/dev/null | grep -oE 'https://buy\.stripe\.com/[A-Za-z0-9]+' | sort -u > "$tmpj"
n_html=$(wc -l < "$tmp"); n_json=$(wc -l < "$tmpj")
if ! diff -q "$tmp" "$tmpj" >/dev/null; then echo "  SET MISMATCH between /pricing and /pricing.json:"; diff "$tmp" "$tmpj" | sed 's/^/    /'; fail=1; fi
while read -r l; do c=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 15 "$l" 2>/dev/null) || c=ERR; printf "  %s %s\n" "$c" "$l"; [ "$c" = "200" ] || fail=1; done < <(sort -u "$tmp" "$tmpj")
printf "  html=%s json=%s\n" "$n_html" "$n_json"
if [ "$n_html" != "8" ]; then fail=1; fi
if [ "${1:-}" = "--external" ]; then
  echo "== external urls from registry/MRL_LINK_INDEX.json（class=ok 者須回 200，否則 FAIL）"
  while read -r cls u; do
    c=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 15 -A "MRL-link-check/1.0" "$u" 2>/dev/null) || c=ERR
    printf "  %s %s %s\n" "$c" "$cls" "$u"
    if [ "$cls" = "ok" ] && [ "$c" != "200" ]; then echo "    REGRESSION: was ok"; fail=1; fi
  done < <(python3 -I -c 'import json;[print(i["class"],i["url"]) for i in json.load(open("registry/MRL_LINK_INDEX.json"))["external_urls"]["items"]]')
fi
if [ "$fail" = 0 ]; then echo "== result: PASS"; else echo "== result: FAIL"; fi
exit "$fail"
