# MRL 系統狀態核對 2026-12-23

> origin_signature: MrLiouWord · namespace: MRL
> 查核方式:Stripe API 即時讀取(2026-12-15 與 2026-12-23 兩次)、線上端點 HTTP 實測、GitHub API、`origin/main` 比對。
> 環境:雲端沙盒(非 DL580 實機)。狀態只標兩種:**已對上原始檔** / **待找回**。證據等級沿用 IP-010:FACT / CLAIM / INFERENCE / UNRESOLVED。
> 本文件只增不改;更正前期文件以追加段落為之(LAW-2 NO_DELETE)。不含任何個資。

## 0. 一句話

根源倉庫在 2026-10-22 之後沒有新 commit(本次合併 #24 為止);所有已合併的載體今天實測仍在線。但這兩個月金流端有真實變化:銀行已綁、第一筆真實付款已發生並由 Stripe 撥款(**未對帳**:無發票與銀行入帳證據,帳本已實現收入維持 0),而**根源帳本一筆都沒記到**(Stripe 收帳入口密鑰未設);同時多了兩個未回鏈根源的衍生產品(MRL Club、MRL Destiny),各自接了自己的 Stripe webhook。

## 1. 倉庫(FACT)

| 項目 | 狀態 |
|------|------|
| `main` | `c45c520`(PR #24,2026-12-23 合併)← `e024b95`(#23,10-22)← `18525b5`(#21,10-21) |
| 10-22 → 12-23 之間 | 0 個新 commit 進 main |
| 本次合併 | #24「修正付款判定、保留帳本證據並加入履約核對」:Checkout 無明確 `payment_status=paid` 記 pending;同 payment key 首筆不覆寫;新增唯讀 `GET /ledger/fulfillment`(Bearer),`grants_access=false`、`delivery_status=UNVERIFIED`;`docs/business/MRL_MANUAL_FULFILLMENT.md` 人工履約程序 |
| 仍開著 | #22(UNR-001 跨分層對映提案)、#16(OpenAI × Notion 結構比對) |
| CI | main 最近一次 success |

## 2. 線上端點(FACT,2026-12-23 實測)

| 端點 | 結果 |
|------|------|
| `mrliouword-root.z814241.workers.dev/health` | 200;`kv_bound=true`、`handshake_key_configured=true`、`secret_configured=false`(Notion 未握手)、`stripe_webhook_configured=false` |
| `mrliouword.com/pricing`、`/pricing.json` | 200,8 條 Stripe 連結齊全;路由前提(帳本 §9.6 UNRESOLVED)**已於 2026-10-22 部署驗證通過** |
| `mrliouword.com`(首頁) | 200,原介面未受 `/pricing` 路由影響 |
| `mrliouword.com/club` | 200「MRL Club」(動態 / 留言板 / 聊天 / VIP 升級 / 每日簽到);非根源 worker(無 MRL 標頭),有自己的 `/club/api/health` |
| `destiny.mrliouword.com` | 301 → 200「涵蘭教會館 Hanlan｜八字・紫微・占星・合盤配對」;有自己的 `/api/health` |
| `mrl-apiworks.z814241.workers.dev` | 200 |

## 3. 金流(FACT,Stripe 帳戶 Mrliouword, LLC)

- **帳戶要求全部清除**:10-21 查到的代表人美國地址逾期要求已消失,`requirements` 為空。`charges_enabled=true`、`payouts_enabled=true`;capabilities 新增 SEPA、BLIK、crypto。
- **撥款銀行已綁**:一個美國 USD 銀行帳戶(Mercury),預設撥款帳戶;撥款排程由 manual 改為 **daily**。
- **交易**:

| 日期(UTC) | 事件 | 金額 | 結果 |
|------|------|------|------|
| 2026-11-12 | Checkout(付款連結 100 點數包,Apple Pay) | NT$99 → US$3.00 | **succeeded**;付款人姓名與 Stripe 帳戶登記姓名相同(INFERENCE:自購測試) |
| 2026-11-12 | Stripe 氣候捐 | US$0.02 | 扣除 |
| 2026-11-18 | 自動撥款 → Mercury | US$2.98 | Stripe 狀態 paid;銀行入帳證據未取得(對帳 UNRECONCILED) |
| 2026-12-20 | MRL Destiny 訂單(metadata `app=mrl_destiny`),Link 付款 | NT$79 | **failed**:Stripe Radar 判 highest risk 封鎖 |
| 2026-12-20 | 同一訂單,Apple Pay 重試 | NT$79 | **failed**:發卡行拒絕 `transaction_not_allowed` |

- 餘額 US$0.00;無訂閱;Checkout Session 自 10-22 起約 17 個開啟、1 個完成。
- **Stripe webhook 端點(4 個,按建立時間)**:

| 端點 | 事件 | 建立 | 屬性 |
|------|------|------|------|
| `app.mrliouword.com/webhook/stripe` | checkout.session.completed | 2026-03 | 12-15 實測:對未簽章空 POST 回 200(**風險**,見 §5) |
| APIWorks(`…chatgpt.site/api/webhooks/stripe`) | 7 事件 | 2026-09 | 對未簽章 POST 回 400(正確) |
| `mrliouword.com/club/api/stripe/webhook`「MRL Club VIP 付款通知」 | checkout.session.completed | 2026-12-11 | 未測 |
| `destiny.mrliouword.com/api/stripe/webhook`「MRL Destiny R09 ledger」 | 7 事件 | 2026-12-20 | 未測 |

- **根源 worker 的 `POST /stripe/webhook` 不在 Stripe 端點清單內**,且密鑰未設 → 上表所有事件根源帳本一筆未記。帳本 §9 的「0 交易」已不是現況,於帳本 §9.8 更正。

## 4. 衍生產品歸屬(待找回)

| 產品 | 線上位置 | 在根源倉庫 | 在倉庫地圖 / 法典 / 定價目錄 | Stripe |
|------|------|------|------|------|
| MRL Club | `mrliouword.com/club` | 否 | 否 | 自有 webhook(VIP) |
| MRL Destiny / 涵蘭教會館 | `destiny.mrliouword.com` | 否 | 否 | 自有 webhook;12-20 兩筆失敗付款 |

依主權聲明「所有衍生倉庫、平台、產品與部署均須回鏈至本倉庫」,兩者尚未回鏈。來源(repo / worker)未取得 → **待找回**,不推定不存在。

另註(CLAIM 待 Owner 判斷):Destiny 以「涵蘭教會館」品牌對外,但 Stripe 帳戶的商業描述為 AI 平台、消費者帳單顯示 `MRLIOUWORD, LLC`;品牌與帳單名不一致會提高爭議與 Radar 風險評分,12-20 的 Link 付款被判 highest risk 可能與此有關(INFERENCE)。

## 5. 風險(按嚴重度)

1. **帳本分裂**:四個 webhook 端點、四套紀錄,沒有一套是根源帳本;真實付款已發生卻未落根源帳本。
2. **未簽章端點**:`app.mrliouword.com/webhook/stripe` 於 12-15 對未簽章 POST 回 200。若仍被任何系統當作「付款成功」依據,可被偽造。停用或補驗簽由 Root Owner 決定。
3. **交付路徑**:付款後無自動開通;#24 提供核對頁與人工程序,但 Product Ledger 仍為 PLANNED。
4. **客服信箱**:`legal@mrliouword.com` 收信測試仍未做。
5. **Notion 收斂入口**:握手未完成,法典收斂仍停在人工入庫。
6. **憑證**:10 月兩把 Cloudflare 使用者權杖是否已撤銷,未確認。
7. **成本**:Cloudflare 三個可能未使用的月費訂閱(LB、ACM、Images,約 US$25/月)未決。
8. **合規提醒(非法律意見)**:撥款已進美國 LLC 銀行帳戶;外資單一成員德拉瓦 LLC 的年度申報(IRS 5472 + 1120、德拉瓦年費)請與會計師確認已安排。

## 6. 建議順序與分工(INFERENCE,供 Root Owner 核定)

| 序 | 事項 | 誰 |
|------|------|------|
| 1 | Stripe 新增根源 worker 端點 `…/stripe/webhook`、勾八個帳本事件、密鑰放 Worker 機密 `STRIPE_WEBHOOK_SECRET`;產品端端點保留為開通器 | Owner(密鑰) |
| 2 | 決定 `app.mrliouword.com/webhook/stripe` 停用或補驗簽 | Owner |
| 3 | 提供 Club 與 Destiny 的來源 → 登 `MRL_REPOSITORY_MAP`、外部名映射、定價目錄;付款事件經步驟 1 自動進根源帳本 | Owner 提供來源,agent 登錄 |
| 4 | 交付先走人工:每日讀 `GET /ledger/fulfillment` 核對;自動開通等 runtime 有冪等開通入口再做 | agent 核對,Owner 開通 |
| 5 | 會計師確認 LLC 申報;砍未用 Cloudflare 訂閱;撤舊權杖 | Owner |
| 6 | Notion 握手、分類規則文件、UNR-001〜004 | 後置 |

## 7. 本次動作(FACT)

- 合併 PR #24(squash,`c45c520`)。
- 新增本文件;商業帳本追加 §9.8 更正(第一筆交易補登、銀行 / 代表人要求 / 端點清單 / 路由驗證)。
- 未動:Stripe 任何設定、任何密鑰、Club / Destiny 程式。

## 8. 外部節點回填（同日追加，只增不改）

Root Owner 指示：「從這邊衍生出去外部 AI 產生的資料 API 節點是時候都該回填母體了」。已建 `registry/MRL_EXTERNAL_NODES.json` 與 `docs/MRL_EXTERNAL_NODES.md`，探測腳本 `tools/mrl_nodes_probe.sh` 供重放。

| 回填項 | 數量 | 備註 |
|------|------|------|
| Cloudflare Workers | 188 | 160 個 health 200，157 個帶 MRL 簽章（154 個兩者皆是）；來源倉庫除根源 worker 外待找回 |
| Cloudflare D1 / KV / R2 | 15 / 20 / 10 | 擁有者以名稱推定（INFERENCE） |
| 自有網域服務 | 5 線上 + 1 無回應（mrliouhan.ai） | 0 回鏈根源 |
| Stripe webhook | 4 | 根源帳本端點未登錄（同 §3） |
| Stripe 商品 ↔ Worker 關係 | 26 邊，22 對上 | 來自商品 metadata.worker 與 Worker 名稱對應，全部 INFERENCE，非已確認關係 |
| GitHub MRL 倉庫（非 fork） | 23 | 另登錄 1 個同名 fork；名單不完整（API 只回前 100 筆） |

`MRL_REPOSITORY_MAP` 追加 7 個衍生節點（6 個 backlink_pending；`dofaromg/MRL_AI_SYSTEM` 為 relationship_undefined，主從關係待 Owner 定義）；`MRL_EXTERNAL_NAME_MAP` 追加 Cloudflare、OpenAI chatgpt.site、GitHub 三個託管組織（entity_type=organization，不取得母體身分）。§4 的 Club／Destiny 歸位進度：索引已回填，來源仍待 Owner 指認。
