#!/usr/bin/env bash
# MRL 連結建構資料庫重放（Replay 用）— origin_signature: MrLiouWord
# 用法：tools/mrl_link_check.sh            → 檢查倉庫內部 Markdown 連結、登錄檔 live_endpoints、/pricing 付款連結與 /pricing.json 一致性
#      tools/mrl_link_check.sh --external → 另外探測 registry/MRL_LINK_INDEX.json 內所有 external_urls（約 250 次 GET）
# 只讀、不寫任何外部狀態；輸出不含個資。結果請以「只增不改」方式追加到 registry/MRL_LINK_INDEX.json 的 verification_runs。
set -u
cd "$(dirname "$0")/.." || exit 1
REG=registry/MRL_LINK_INDEX.json
fail=0
tmpd="$(mktemp -d)"; trap 'rm -rf "$tmpd"' EXIT

echo "== registry"
if ! python3 -I - "$REG" "$tmpd" <<'PY'; then echo "  registry load FAILED"; fail=1; fi
import json,sys
reg,out=sys.argv[1],sys.argv[2]
d=json.load(open(reg,encoding='utf-8'))
eps=d.get('live_endpoints') or []
ext=(d.get('external_urls') or {}).get('items') or []
if not eps or not ext: raise SystemExit("registry has empty live_endpoints or external_urls.items")
with open(f"{out}/endpoints.txt",'w') as f:
    for e in eps: f.write(f"{e['http']} {e['url']}\n")
with open(f"{out}/external.txt",'w') as f:
    for i in ext: f.write(f"{i['class']} {i['url']}\n")
print(f"  live_endpoints={len(eps)} external_urls={len(ext)}")
PY

echo "== internal markdown links"
python3 -I - <<'PY' || fail=1
import re,os,glob,sys
def strip_code(s):
    # 1) 移除圍欄程式碼區塊：開頭 ``` 或 ~~~（長度 >=3），結尾須同字元且長度 >= 開頭
    out=[];fence=None
    for line in s.split('\n'):
        if fence is None:
            # 開啟圍欄：反引號圍欄的資訊字串不得含反引號（CommonMark）；~~~ 圍欄不限
            m=re.match(r'^\s{0,3}(`{3,})(?!.*`)|^\s{0,3}(~{3,})',line)
            if m: fence=m.group(1) or m.group(2); continue
            out.append(line)
        else:
            # 關閉圍欄：只能是同字元、長度不短於開頭、其後僅空白
            m=re.match(r'^\s{0,3}(`{3,}|~{3,})\s*$',line)
            if m and m.group(1)[0]==fence[0] and len(m.group(1))>=len(fence): fence=None
    s='\n'.join(out)
    # 2) 移除行內程式碼：反引號串長度相符者成對
    return re.sub(r'(?<!`)(`+)(?!`)(.+?)(?<!`)\1(?!`)','',s,flags=re.S)
bad=0;total=0
for f in ['README.md']+glob.glob('docs/**/*.md',recursive=True)+glob.glob('registry/*.md'):
    s=strip_code(open(f,encoding='utf-8').read())
    for m in re.finditer(r'\]\(([^)\s#]+)(?:#[^)]*)?\)',s):
        t=m.group(1)
        if t.startswith(('http://','https://','mailto:')): continue
        total+=1
        if not os.path.exists(os.path.normpath(os.path.join(os.path.dirname(f),t))):
            bad+=1; print("  BROKEN",f,t)
print(f"  total={total} broken={bad}")
sys.exit(1 if bad else 0)
PY

echo "== live endpoints（依登錄檔 live_endpoints 的 http 期望值比對）"
if [ -s "$tmpd/endpoints.txt" ]; then
  while read -r want u; do
    c=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 15 "$u" 2>/dev/null) || c=ERR
    if [ "$c" = "$want" ]; then printf "  %s %s\n" "$c" "$u"; else printf "  %s (expected %s) %s  <-- MISMATCH\n" "$c" "$want" "$u"; fail=1; fi
  done < "$tmpd/endpoints.txt"
else echo "  no endpoints loaded"; fail=1; fi

echo "== stripe payment links on /pricing vs /pricing.json"
if ! curl -sS --fail --max-time 20 https://mrliouword.com/pricing -o "$tmpd/pricing.html" 2>/dev/null; then echo "  fetch /pricing FAILED"; fail=1; fi
if ! curl -sS --fail --max-time 20 https://mrliouword.com/pricing.json -o "$tmpd/pricing.json" 2>/dev/null; then echo "  fetch /pricing.json FAILED"; fail=1; fi
grep -oE 'https://buy\.stripe\.com/[A-Za-z0-9]+' "$tmpd/pricing.html" 2>/dev/null | sort -u > "$tmpd/links_html.txt" || true
grep -oE 'https://buy\.stripe\.com/[A-Za-z0-9]+' "$tmpd/pricing.json" 2>/dev/null | sort -u > "$tmpd/links_json.txt" || true
n_html=$(wc -l < "$tmpd/links_html.txt"); n_json=$(wc -l < "$tmpd/links_json.txt")
if ! diff -q "$tmpd/links_html.txt" "$tmpd/links_json.txt" >/dev/null; then echo "  SET MISMATCH between /pricing and /pricing.json:"; diff "$tmpd/links_html.txt" "$tmpd/links_json.txt" | sed 's/^/    /'; fail=1; fi
while read -r l; do c=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 15 "$l" 2>/dev/null) || c=ERR; printf "  %s %s\n" "$c" "$l"; [ "$c" = "200" ] || fail=1; done < <(sort -u "$tmpd/links_html.txt" "$tmpd/links_json.txt")
printf "  html=%s json=%s\n" "$n_html" "$n_json"
if [ "$n_html" -eq 0 ]; then echo "  no payment links found"; fail=1; fi

if [ "${1:-}" = "--external" ]; then
  echo "== external urls from $REG（class=ok 者須回 200，否則 FAIL）"
  if [ -s "$tmpd/external.txt" ]; then
    while read -r cls u; do
      c=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 15 -A "MRL-link-check/1.0" "$u" 2>/dev/null) || c=ERR
      printf "  %s %s %s\n" "$c" "$cls" "$u"
      if [ "$cls" = "ok" ] && [ "$c" != "200" ]; then echo "    REGRESSION: was ok"; fail=1; fi
    done < "$tmpd/external.txt"
  else echo "  no external urls loaded"; fail=1; fi
fi
if [ "$fail" = 0 ]; then echo "== result: PASS"; else echo "== result: FAIL"; fi
exit "$fail"
