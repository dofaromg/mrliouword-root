# MRL 連結建構資料庫（Link Index）

> mrl_asset: true · namespace: MRL · origin_signature: MrLiouWord · 登錄檔 `registry/MRL_LINK_INDEX.json` · 重放 `tools/mrl_link_check.sh`

## 1. 目的與三問

- **本體或載體**：載體層。登錄的是根源倉庫對內、對外、對備份、對金流的每一條連結與端點，以及最近一次實測結果，不碰法典與粒子定義。
- **對應階段**：Trace。每條連結從哪個檔案出發、指向哪裡、現在是否活著，可逐條回溯。
- **驗收證據**：倉庫內部連結逐一解析成檔案路徑；外部 URL 逐一 GET；Dropbox 以 content_hash 對比 `git show <sha>:<path>`；Stripe 付款連結從 `/pricing` 擷取後逐一 GET 並與 `/pricing.json` 數量比對。全部 FACT，不用通用例子。

## 2. 2026-12-28 核對結果

| 類別 | 結果 |
|------|------|
| 倉庫內部 Markdown 連結 | 67 條，0 失效 |
| 外部 URL（README／docs／registry／worker 原始碼／wrangler） | 254 條，201 條 200 |
| 其餘 53 條 | 32 條 Worker 根路徑 404（其中 16 條 `/health` 200，屬設計）、4 條 webhook 只收 POST、6 條第三方資產或主控台根路徑、5 條 GitHub 403（反爬，UNRESOLVED）、2 條證據檔內截斷字串、2 條 mrliouhan.ai 導向 Manus 登入、1 條文件連結黏連（已修）、其餘為導向 |
| Dropbox 鏡像 `2026-12-26_main_3014956/` | 抽驗 12 檔 content_hash 全部一致；全量 99／99 見 `MRL_BACKUP_LOG.md` §4 |
| 線上端點 | 11 個 200；`mrliouhan.ai` 302 → Manus OAuth |
| Stripe 付款連結 | 8 條全部 200，與 `/pricing.json` 的 8 條一致，收款方 Mrliouword, LLC |
| 登錄檔互參 | 名映射 11 條；節點登錄用到的 `MRL_EXT_*` 別名全部在名映射內；倉庫地圖有 2 個 GitHub 倉庫 URL 不在節點登錄（涵蓋差，非失效） |

## 3. 發現與處置

- **LINK-DEF-001（已修）**：`docs/MRL_PARTICLE_CODEX.md` 第 30 行 `](url)(World…` 括號黏連，URL 被解析成含 `)(World`。在 `)` 與 `(` 之間補一個空格，連結目標不變。
- **LINK-UNR-001**：GitHub 10 條 URL 經本 session 代理回 403。這是反爬或代理指紋，不能據此判定頁面不存在。Owner 本機開一次即可結案。
- **LINK-UNR-002**：`mrliouhan.ai` 在 `MRL_PLATFORM_ROUTING.md` 列為官方後端，實測 302 到 manus.im OAuth，為需登入的 Manus 託管應用。規格與現況不一致，待 Owner 指認後以附註更新文件。
- **LINK-UNR-003**：`MRL_PRICING_FULFILLMENT_AUDIT_20261023.json` 內 2 個截斷 URL 字串，屬證據原樣，依 LAW-2 不改。

## 4. 後續開發怎麼用

- 要找「某個服務的正式入口」：查 `live_endpoints`。
- 要找「某條付款連結對應什麼商品」：查 `stripe_payment_links.links`。
- 要找「某個 URL 被哪些文件引用、上次探測結果」：查 `external_urls.items[]` 的 `cited_in` 與 `http`。
- 要確認「備份在哪、怎麼驗」：查 `dropbox_backup`，重組命令見 `MRL_BACKUP_LOG.md` §3.1。
- 每次 main 合併後跑 `tools/mrl_link_check.sh`（加 `--external` 全量探測），把結果以新條目追加到 `verification_runs`，不覆寫舊紀錄。

## 5. 證據等級

全部 FACT，除 §3 三條 UNRESOLVED。不含個資、帳戶 ID、金鑰。
