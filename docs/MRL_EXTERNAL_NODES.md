# MRL 外部節點回填（External Nodes Backfill）

> origin_signature: MrLiouWord · namespace: MRL · 登錄檔：`registry/MRL_EXTERNAL_NODES.json`
> 首次回填 2026-12-23。環境：雲端沙盒探測，非 DL580 實機。只增不改（LAW-2）。

## 0. 這份登錄在做什麼

一年來由外部 AI（ChatGPT／Codex、Claude、Copilot 等）從母體衍生出去的部署、API 節點、資料庫、金流掛鉤，散在 Cloudflare、OpenAI chatgpt.site、Stripe、GitHub 四處，沒有一處回鏈根源倉庫。本登錄把它們**索引回母體**：不搬程式，只記錄「原名、位置、來源、關係、探測結果、MRL 身分標籤」，讓每個節點都能被追回（Trace）也能被重放（Replay）。

對齊 Root Owner 2026-12 定義：**細胞可以來自外部世界；器官由 MRL 自己定義；各層保留原始身分、來源、版本與關聯。** 外部託管方（Cloudflare、OpenAI、Stripe、GitHub）只承載，不取得母體身分。

## 1. 六步分類（檢查分類員流程）

| 步 | 做法 | 登錄欄位 |
|----|------|------|
| 發現 | Cloudflare API 列 Workers／D1／KV／R2；Stripe API 列商品、價格、webhook；GitHub 列倉庫；線上探測 `/health` 與 `/` | `original_name`、`url`、`created_on` |
| 辨識 | 判定 kind：服務、Worker、資料庫、webhook、商品群、倉庫 | `mrl_identity`（`MRL_NODE_SERVICE` / `MRL_NODE_CF_WORKER` / `MRL_NODE_CF_D1` / `MRL_NODE_CF_KV` / `MRL_NODE_CF_R2`） |
| 尋親 | 名稱相近、Stripe `metadata.worker`、health 回傳欄位 | `likely_owner_worker`、`stripe_worker_edges`、`relation_hint` |
| 標籤 | 保留原名，加 MRL 身分與 `name_family` | `name_family`（root / particle-tools / mrl-named / flow-named / solution-vertical / other-named / auto-generated-name） |
| 連結 | webhook ↔ 服務、商品 ↔ Worker（名稱對應，INFERENCE）、D1/KV/R2 ↔ Worker | `stripe_webhook_endpoints`、`stripe_worker_edges`、`owner_evidence` |
| 驗證 | 每個 Worker 兩次 HTTP 探測；是否帶 MRL 簽章 | `probe.*`、`status` |

證據等級沿用 IP-010：探測與 API 讀數為 **FACT**；名稱對應為 **INFERENCE**；看不到的一律 **待找回**，不標「不存在」。

## 2. 回填結果（2026-12-23）

| 類別 | 數量 | 已對上 MRL 簽章 | 回鏈根源 |
|------|------|------|------|
| Cloudflare Workers | 188 | 157（health 回傳 `origin_signature`/`mrl_asset`；其中 154 個同時 health 200） | 1（mrliouword-root） |
| ‑ 其中 particle-* 工具群 | 108 | — | 0 |
| ‑ mrl-* / mrliou* 命名 | 61 | — | 1 |
| ‑ 垂直解決方案（careos / kiosk / shengai） | 4 | — | 0 |
| ‑ 隨機命名（Cloudflare 自動取名） | 3 | — | 0，用途待辨識 |
| Cloudflare D1 / KV / R2 | 15 / 20 / 10 | — | 1（mrliouword-root-events-kv） |
| 自有網域線上服務 | 5（Club、Destiny、App、api、APIWorks） | 4 | 0 |
| 無回應服務 | 1（mrliouhan.ai，路由規格之官方後端） | — | 待找回 |
| Stripe webhook 端點 | 4（App、APIWorks、Club、Destiny） | — | 根源帳本端點**未登錄** |
| Stripe 商品 ↔ Worker 關係邊 | 26（22 對上同名 Worker） | — | — |
| GitHub 倉庫（非 fork、MRL 相關，觀測到的） | 23（另 1 個同名 fork 列為來源） | — | 1 |

探測狀態分三種：`已對上原始檔`（線上且帶 MRL 簽章）、`線上但簽章待找回`、`待找回（探測非 200）`。

## 3. 重要發現

1. **帳本分裂有四條支流**：四個 Stripe webhook 各接各的服務，根源 worker 不在清單內。回填後關係已登錄，但金流仍未匯流；匯流需 Owner 在 Stripe 加根源端點並放密鑰（見帳本 §9.8）。
2. **Destiny 已有 5 項商品、1 個 webhook，但沒有付款連結**，用 server checkout，根源 `/pricing` 目錄無法直接列出；Club 在 Stripe 找不到任何標記商品，推定用動態 price_data。兩者來源倉庫待 Owner 指認。
3. **`app.mrliouword.com` 的 Stripe webhook 對未簽章 POST 回 200**（12-15 實測），是目前唯一的安全風險點，停用或補驗簽待 Owner 決定。
4. **157 個 Worker 帶 MRL 簽章**，代表外部 AI 產出時大多遵守了標記規則；但 **187 個 Worker 的來源倉庫待找回**（根源 worker 已對上本倉庫 `wrangler.toml`），GitHub 觀測到的 24 個 MRL 倉庫只能以名稱給出候選對應。
5. **Stripe 粒子服務目錄的 45 項商品**，`metadata.files` 指向的原始檔（seed_core.py、gate.py、EchoPersona_Card.pdf 等）位置待找回；這些是本體材料，優先級高於載體。

## 4. 怎麼重放（Replay）

```bash
# 單一 Worker
tools/mrl_nodes_probe.sh particle-registry
# 全部（名單取自 registry）
python3 -I -c 'import json;[print(w["original_name"]) for w in json.load(open("registry/MRL_EXTERNAL_NODES.json"))["cloudflare_workers"]]' \
  | xargs -P 16 -I{} tools/mrl_nodes_probe.sh {} > /tmp/probe.tsv
```

重放結果與登錄檔 `probe` 欄位比對，差異只能**追加**新版探測，不得覆寫首次紀錄。

## 5. 下一步（依序）

1. Owner 指認 Club、Destiny、App、APIWorks 四個服務的來源倉庫 → 回填 `source_repo`，並在 `MRL_REPOSITORY_MAP` 標 `backlink_pending → backlinked`。
2. 以 Cloudflare Workers Builds 設定或各專案 `wrangler.toml` 回填其餘 187 個 Worker 的 `source_repo`。
3. 粒子服務目錄 45 項的原始檔找回後，依外部名映射規則入 `ingest/`，本體材料優先。
4. 4 個隨機命名 Worker 與 D1 `mrliouword-db`（13.9 MB）用途辨識。
5. `mrliouhan.ai` 狀態確認：是未部署、DNS 未指、還是已棄用。
