# MRL 商業帳本（Commercial Ledger）v1.0 — WP-11 / WP-19

> 落實 [MRL World Model Engineering Plan](https://app.notion.com/p/3c38eeeec5b581be907ad10f49a51f1a)
> 第 4 節「三條 Ledger」之第三條:**Commercial Ledger — 誰取得什麼權利、支付什麼、使用什麼。**
> 搭配 [IP 登錄簿](../protection/MRL_IP_REGISTRY.md)（IP Ledger）與
> [商業化策略](MRL_COMMERCIALIZATION.md)（Product Ledger）。
>
> **證據紀律**（計畫第 8 節）:`FACT / CLAIM / INFERENCE / UNRESOLVED`。
> `Forecast ≠ Revenue`、`Payment Config ≠ Transaction`、`Historical ≠ Current Live`。
> **目前狀態:尚無付費交易**,本檔為**待填模板 + schema**,第一筆交易發生時依此登錄。

- 權利人（現任）：Mr.liou / GitHub `dofaromg`（在移轉完成前有權授予商業權利）
- 建立日期：2026-08-25
- 狀態：**ACTIVE（模板就緒，尚無交易資料）**

## 1. 商業保護核心鏈（計畫第 4 節）

```text
IP_ID  →  Product_ID  →  License_ID  →  Order_ID  →  Payment_ID  →  Customer_ID
                                                            ↓
                                                     Usage Evidence
                                                            ↓
                                                     Revenue Evidence
```

每一筆商業關係都應能從 Customer 一路回溯到它用到的 IP 資產（IP Ledger 的 IP-0xx），
並附上使用與收入的可查證證據。

## 2. Product Ledger（販售什麼）— 目前定義

> 來源:[商業化策略](MRL_COMMERCIALIZATION.md)。此處只登錄「已定義可售」的產品線；
> 尚未上線者狀態為 `PLANNED`。

| Product_ID | 產品 | 方案 | 對應 IP | 狀態 |
|------------|------|------|---------|------|
| PRD-API | `mrliouhan.ai` API（金鑰制） | Free / Pro / Enterprise | IP-009、IP-005 等 | **PLANNED**（計費計量未落地） |
| PRD-SAAS | FlowMemory SaaS | Free / Pro | IP-002、IP-003 | **PLANNED** |
| PRD-LICENSE | MRL 定義系統授權/白牌 | 年約議價 | IP-001、IP-005、IP-010 | **PLANNED** |

## 3. License / Entitlement Ledger（誰取得什麼權利）

Schema（每筆授權一列）:

| 欄位 | 說明 |
|------|------|
| `License_ID` | 唯一識別（如 `LIC-2026-0001`） |
| `Customer_ID` | 對應第 5 節客戶 |
| `Product_ID` | 對應第 2 節產品 |
| 授權範圍 | 方案、額度上限、席次、允許用途 |
| 期間 | 起訖日 / 是否自動續約 |
| 狀態 | `active / suspended / expired / revoked` |
| 依據 | 條款版本（ToS/SLA 版本號）、簽署或點擊接受紀錄 |

**目前資料：無（尚無授權發放）。**

## 4. Order / Payment Ledger（支付什麼）

Schema:

| 欄位 | 說明 |
|------|------|
| `Order_ID` | 訂單識別 |
| `Payment_ID` | 金流交易識別（MoR/金流商回傳） |
| `Customer_ID` / `License_ID` | 關聯 |
| 金額 / 幣別 / 稅 | 含稅務處理（見商業化策略第 3 節，會計師核實） |
| 金流商 | Paddle / Lemon Squeezy（MoR）/ 綠界 / Stripe 等 |
| 狀態 | `pending / paid / refunded / disputed / failed` |
| 發票 | 統一發票號碼 / 開立日 |

**目前資料：無（尚無訂單與交易）。**
> 提醒:金流商設定完成 ≠ 有交易（`Payment Config ≠ Transaction`）。

## 5. Customer Ledger（誰）

Schema:

| 欄位 | 說明 |
|------|------|
| `Customer_ID` | 唯一識別 |
| 類型 | Free / Pro / Enterprise |
| 主體 | 個人 / 公司（B2B 需統編、簽約窗口） |
| 聯絡 | 帳號 email、支援管道 |
| 合規 | 是否需 DPA、資料落點要求 |
| 狀態 | `active / churned / trial` |

**目前資料：無。**
> 個資處理依 [隱私政策](../legal/PRIVACY_POLICY.md);最小蒐集、可刪除。

## 6. Usage & Revenue Evidence（使用什麼 / 收入證據）

- **Usage Evidence**：每筆計費單位（API 呼叫數或 token 數）之計量紀錄。
  **前置條件**：gateway 層需先落地用量計量（商業化策略第 2 節)——**尚未實作,狀態 UNRESOLVED**。
- **Revenue Evidence**：金流商對帳單 + 發票 + 銀行入帳,三方對得起來才算 Revenue。
  `Forecast ≠ Revenue`——預估、報價、MRR 推算都不得登錄為已實現收入。

| 指標 | 目前值 | 等級 |
|------|--------|------|
| 已實現收入 | 0 | FACT |
| 付費客戶數 | 0 | FACT |
| 用量計量是否上線 | 否 | FACT（待落地 → UNRESOLVED 為前置） |

## 7. 啟用此帳本的前置（依商業化 90 天路線圖）

第一筆交易發生前需先完成:
- [ ] gateway 用量計量落地（否則 Usage/Revenue 無法舉證）
- [ ] 金流商串接 → **2026-10-21 更新**:Stripe(Mrliouword, LLC)帳戶已 live、收帳入口已建(§9);「建議先 MoR」已取代。仍待:綁撥款銀行、webhook 密鑰、測試投遞(§9.5)
- [ ] ToS / SLA / Privacy 經律師審後正式發布並版本化
- [ ] 定價頁上線

## 8. 維護規則

- 交易發生**當下即登錄**,不事後補記;每筆保留可查證證據（金流回傳、發票、對帳）。
- 本帳本**只增不改**;更正以新列/新版本追加，保留原紀錄（呼應計畫第 10 節）。
- 每筆 Customer 應能回溯到其 License → Product → IP 資產,形成完整血緣。

## 9. 收帳現況與收帳入口(2026-10-21 查核,只增不改)

> 回答 Root Owner 的提問:「收費盈利跑到誰那裡?」並建立收帳入口。
> 證據來源:Stripe API 即時查核(2026-10-21),除另註 INFERENCE/UNRESOLVED 外皆為 **FACT**。
> 不登錄任何個資(地址、電話、IP);帳戶細節以 Stripe 儀表板為準。

### 9.1 錢進哪裡(FACT)

| 項目 | 現況 |
|------|------|
| 收款主體 | **Mrliouword, LLC**(美國德拉瓦州單一成員 LLC;Stripe Standard 帳戶,國別 US,預設幣別 USD;主要營業地登記為台灣) |
| 收費流向 | 客戶付款 → **該 LLC 的 Stripe 餘額**。Stripe 餘額屬 LLC,LLC 屬 Root Owner;**目前不會自動進任何人的銀行**:帳戶**尚未綁定任何撥款銀行帳戶**(external_accounts = 0),撥款排程為 **manual** |
| 收款能力 | `charges_enabled = true`、`payouts_enabled = true`;capabilities:card_payments / link_payments / transfers 皆 active |
| 帳戶待辦(past_due) | Stripe 要求**帳戶代表人提供美國地址**(錯誤碼 `invalid_value_other`:目前代表人所在國別不被接受);尚未停用,但屬逾期要求,不處理有日後受限風險 |
| Treasury 財務帳戶 | 一個 USD storage 財務帳戶,狀態 **pending**(Atlas 開戶流程中) |
| 餘額 | USD 0.00(available / pending 皆 0) |

### 9.2 商品與交易(FACT)— `Payment Config ≠ Transaction`

| 指標 | 值 |
|------|----|
| Products | 66(64 active、2 inactive,含 `MRL-APIWORKS-BYOH-DEPLOY-V1` 未發布) |
| Prices | 61,全部 TWD 計價(一次性 + 月繳/年繳) |
| Payment Links(live) | 8 個 active |
| Customers | 1(創辦人通行證,永久免費) |
| Checkout Sessions | 11,**全部 expired / unpaid** |
| Charges / PaymentIntents / Invoices / Subscriptions / Payouts / Balance Transactions | **0 / 0 / 0 / 0 / 0 / 0** |
| 既有 Webhook 端點 | 2:`app.mrliouword.com/webhook/stripe`(checkout.session.completed)、`mrl-zhizhang-apiworks.mr-liou.chatgpt.site/api/webhooks/stripe`(7 個事件);兩者**是否仍在線並落帳:UNRESOLVED** |

**結論(FACT)**:商品目錄與付款連結已 live,但**至今 0 筆交易、0 收入**;第 6 節「已實現收入 0」維持不變。

### 9.3 收帳入口(本次建立)

- 根源倉庫 worker `mrliouword-root` 新增 **`POST /stripe/webhook`**:驗 Stripe 簽章 → 正規化為第 4 節 schema → 寫入 KV `MRL:ledger:payment:<Payment_ID>:<event_id>`(永久、只增、不覆寫、外包 MRL 資產信封 `source=MRL_EXT_STRIPE`),以及 **`GET /ledger/payments?k=`** 供操作者讀取。細節見 `workers/notion-webhook/README.md`「收帳入口」。
- 登錄事件 8 個:`checkout.session.completed / async_payment_succeeded / async_payment_failed`、`invoice.paid / payment_failed`、`refund.created`(單筆退款 delta)、`charge.refunded`(累計值,標 `amount_kind=cumulative`)、`charge.dispute.created`。`Payment_ID` 只放真正的 PaymentIntent(訂閱 checkout、帳外收款為 null,相關 id 放 refs);另存 `tax`;`metadata` 只留對帳白名單鍵。
- 單元測試 `workers/notion-webhook/test/stripe_webhook.test.mjs`(CI 守門):驗簽(正確 / 竄改 / 過期 / 缺漏 / 多重 v1)、schema 映射(含訂閱 / 爭議 / 退款 / 帳外收款)、不存 email 原文與白名單外 metadata、去重鍵晚於帳本寫入、操作者讀取(Bearer)、未設密鑰或未綁 KV 503。
- 外部來源別名:`MRL_EXT_STRIPE` 已登錄 `registry/MRL_EXTERNAL_NAME_MAP.json`。

### 9.4 金流路線決定(INFERENCE,供 Root Owner 核准)

第 5 節商業化策略建議「起步用 MoR」,寫於尚無公司主體時。**現況已有美國 LLC + Stripe live 帳戶 + 完整目錄**,另起 Paddle/Lemon Squeezy 只會分散帳本;建議**以 Stripe(Mrliouword, LLC)為正式收帳主體**,MoR 不再列為起步選項。台灣客戶需統一發票者,日後另評估綠界/藍新並回寫本節。

### 9.5 只有 Root Owner 能親辦的三件事(KYC / 銀行 / 機密)

1. **綁撥款銀行帳戶**:Stripe 儀表板 → 設定 → 銀行帳戶與排程 → 新增 LLC 可收 USD 的帳戶(美國銀行或支援 USD 的台灣外幣帳戶,依 Stripe 支援清單),並決定撥款排程(目前 manual)。沒有這步,收到的錢只會停在 Stripe 餘額。
2. **清掉逾期要求**:補代表人美國地址,或改由符合條件者擔任代表人(Atlas 客戶可洽 Stripe 支援)。
3. **接上收帳入口**:Stripe → Developers → Webhooks → 新增端點 `…/stripe/webhook`、勾第 9.3 節八個事件 → 端點簽章密鑰放進 Worker 機密 `STRIPE_WEBHOOK_SECRET`(值進金庫,名字進程式;不貼聊天)。`GET /health` 的 `stripe_webhook_configured: true` **只代表密鑰已設,不代表 Stripe 會送事件過來**;完成的判準是:在 Stripe 該端點頁按「傳送測試事件」(`checkout.session.completed`)回 200,且 `GET /ledger/payments`(帶 `Authorization: Bearer <MRL_HANDSHAKE_KEY>`)看得到對應登錄。

完成 1–3 後,第一筆付款會自動出現在 `GET /ledger/payments`,並依第 8 節規則同步補登第 4/5 節表格。

### 9.6 定價頁(2026-10-22 建置)— 把付款連結接上官網

- **位置**:`https://mrliouword.com/pricing`(路由 `mrliouword.com/pricing*` → worker `mrliouword-root`;workers.dev 同路徑亦可達)。目錄資料 `workers/notion-webhook/src/pricing.js`,`GET /pricing.json` 回同一份(MRL 資產標記)。
- **接上的 8 條 Stripe 付款連結(FACT,2026-10-22 以 line items 核對)**:

| 頁面項目 | 價格 | Payment Link | Price |
|------|------|------|------|
| MRL AI Pro 月費 | NT$499/月 | `plink_1TsLQLCpDvQ01veflZHUOXxb` | `price_1TWs0BCpDvQ01vefGDdm8GnN` |
| MRL AI Enterprise 月費 | NT$1,999/月 | `plink_1TsLQQCpDvQ01vefid1J4ZIp`(舊連結 `plink_1TY1OzCpDvQ01vef830GbIUh` 同品) | `price_1TWs0PCpDvQ01vefYvJZpqxQ` |
| MRL AI 月費(早期方案) | NT$299/月 | `plink_1TsLQcCpDvQ01veflQDL28xv` | `price_1TGxGaCpDvQ01vef8FU00LPO` |
| 100 點數包 | NT$99 | `plink_1TsLQWCpDvQ01vefgjhFDVc8`(舊連結 `plink_1TY1OuCpDvQ01vef8pi0g2MB` 同品) | `price_1TWs0dCpDvQ01vef9mp6nzLg` |
| 500 點數包 | NT$399 | `plink_1TY1OxCpDvQ01vefHmDpjZqw` | `price_1TWs0qCpDvQ01vefuvY01HrO` |
| 1,000 點數包 | NT$699 | `plink_1TsLQiCpDvQ01vefMmy9zS1P` | `price_1TsJ3uCpDvQ01vef9N7ni4WE` |

- **MRL APIWorks 方案**(DL580 主權自架/一次性建構費、Pro US$29 月起、私有雲洽談)連到 `mrl-apiworks.z814241.workers.dev` 的方案與聯絡區塊;其 Pro 結帳由該站自行開 Stripe Checkout(美金)。
- **沒有付款連結的 58 項商品**(粒子服務、引擎、解決方案等)不在頁上編造按鈕;要上架時先在 Stripe 建 Payment Link 再加入目錄。
- **證據等級**:連結/價格/收款方為 FACT;各方案「功能描述」逐字取自 Stripe 商品描述(案主自寫),屬 **CLAIM**(設定 ≠ 交付,例如 Enterprise 的 20 席、SLA 99.9%,需對應實際產品與 `MRL_SLA.md`)。
- **路由前提(UNRESOLVED 至部署驗證)**:`mrliouword.com` zone 需與部署帳號同一 Cloudflare 帳號,且 Workers Builds 的部署 token 具 Workers Routes 權限;否則改在儀表板手動加路由 `mrliouword.com/pricing*` → `mrliouword-root`。
- **交付路徑(UNRESOLVED,Codex 審查提出)**:8 條付款連結在本頁建置前即已 live、任何人持連結皆可付款;本頁只是讓人找得到。付款後**沒有自動開通**:頁面明示「人工開通,1 個工作天內依 Stripe 付款通知處理」,收帳入口(§9.3)會把每筆付款記進帳本供操作者處理。第 2 節 Product Ledger 仍為 PLANNED、用量計量未落地(§6)——Root Owner 需決定:接受人工開通上線,或先下架 CTA 至交付流程就緒。
- **客服信箱(UNRESOLVED)**:`legal@mrliouword.com` 的 Email Routing 尚未通過收信測試(`MRL_OPERATIONS.md`);頁面改以「回覆 Stripe 收據信」為主要管道(送達 Stripe 帳戶登記的支援信箱),信箱列為次要。驗證通過後回寫本節。
- **SLA**:Enterprise 卡片的「SLA 99.9%」已標「依合約議定;SLA 文件尚為草案」,與 `MRL_SLA.md` 一致。

### 9.7 定價與履約補核（2026-10-23 批次，只增不改）

origin_signature: MrLiouWord

- 本批[公開觀測證據](MRL_PRICING_FULFILLMENT_AUDIT_20261023.json)確認 `/pricing`、`/pricing.json`、八條 Stripe 結帳頁及 APIWorks 站可取得 200；六個付款商品價格一致。公開呈現不等於交易成功或授權交付。
- **更正 §9.6 的推定**：正式 Worker `/health` 本批回 `stripe_webhook_configured=false`，僅 KV 與操作者金鑰已綁。依現行程式，該入口缺密鑰回 503，因此不能認定「每筆付款會記進本帳本」。歷史 webhook 是否運作仍 UNRESOLVED，Stripe 連線需重新驗證，私有帳本本批未讀；舊節的零交易／零授權不代表現時值。
- 本批未取得任何商品的客戶授權、點數入帳、服務使用或客服實收回執；不推論其他系統無實作。[人工履約程序與逐產品判定](MRL_MANUAL_FULFILLMENT.md)列出可操作的查帳步驟、Owner 映射 gate、真正 runtime 開通證據及各方案驗收要求。BYOH 歷史工程證據保留，不能代替特定客戶節點驗收。
- 本次工程提供受 Bearer 保護的唯讀 `GET /ledger/fulfillment`，保留原付款信封並對映八連結；不發放授權、不入帳點數、不修改原始交易或定價。不以人工程序文件冒充已履約。
- 收費入口、交付時限及產品承諾由 Root Owner 裁定。客服、收據回覆/取消路徑與正式 webhook 投遞仍需實測；本批未寄信、付款、部署或授予客戶權限。

### 9.8 更正與補登(2026-12-23 查核;只增不改)

> 依第 8 節規則,以下為對 §9.1–§9.6 的**追加更正**,原文保留。來源:Stripe API 即時讀取(2026-12-15、2026-12-23)。本節不含個資。

**更正 §9.1(帳戶)**:代表人美國地址的逾期要求已清除,`requirements` 為空;已綁撥款銀行(美國 USD 帳戶,Mercury,預設);撥款排程 manual → **daily**;Treasury 財務帳戶 pending → open。

**更正 §9.2(交易)**:「0 交易」已非現況。第一筆成功付款補登如下。**定性:證據補登,不是第 4 節的正式交易登錄**(第 8 節「當下即登錄、不事後補記」仍有效;本筆由 Stripe API 查核取得,非經 `/stripe/webhook` 落帳,根源收帳入口密鑰至今未設;待 webhook 落帳或 Owner 核定後才轉正式登錄):

| 欄位 | 值 |
|------|----|
| Order_ID | `cs_live_a0Oj1Dzvo2xViiI9xQJlGMUWLpkBGyxfXPoF2PTSO53ypkVYBjAxc2AVQM` |
| Payment_ID | `pi_3UaxLFCpDvQ01vef0MnEMf6Q`(charge `ch_3UaxLFCpDvQ01vef0zWhNHkD`) |
| Customer_ID | 無 Stripe customer 物件(guest checkout);付款人姓名與帳戶登記姓名相同 → INFERENCE:Owner 自購測試 |
| 商品 | 100 點數包,Payment Link `plink_1TY1OuCpDvQ01vef8pi0g2MB`(舊連結),price `price_1TWs0dCpDvQ01vef9mp6nzLg` |
| 金額 | NT$99;結算 US$3.00(匯率 0.0303419);Stripe 氣候捐 US$0.02;撥款 `po_1UdJ69CpDvQ01vefbroXmJYc` US$2.98,2026-11-18 paid |
| 日期 | 付款 2026-11-12(UTC) |
| 狀態 | 金流商狀態 paid;**對帳 UNRECONCILED**(第 6 節三方對帳:金流商對帳單 ✓、發票 ✗ 未開立、銀行入帳 ✗ 未取得 Mercury 入帳證據;Stripe payout `paid` 不等於銀行收據);**履約 UNVERIFIED**(依 `MRL_MANUAL_FULFILLMENT.md`;自購測試是否需開通由 Owner 判定) |
| 證據 | Stripe 收據 URL 存於 Stripe;balance transaction `txn_3UaxLFCpDvQ01vef0zR1q3zc` |

另兩筆**失敗**嘗試(不構成交易,登錄為證據):2026-12-20,metadata `app=mrl_destiny`、`order_id=ord_05cf52beb76ac30ad4`,NT$79;Link 付款被 Radar 判 highest risk 封鎖;Apple Pay 重試遭發卡行拒絕 `transaction_not_allowed`。

第 6 節指標:已實現收入 **維持 0**(US$3.00 為金流商已撥款但**未對帳**:無發票、無銀行入帳證據,依第 6 節不得登為已實現收入;三方對上後再追加更正);付費客戶數 **維持 0,UNRESOLVED**(付款人為 Owner 僅為姓名相符的 INFERENCE,待 Owner 確認;確認為自購則為 0,否則為 1);用量計量 仍未上線。

**更正 §9.2(webhook 端點)**:由 2 個增為 **4 個**:新增 `mrliouword.com/club/api/stripe/webhook`(MRL Club VIP,2026-12-11)與 `destiny.mrliouword.com/api/stripe/webhook`(MRL Destiny R09 ledger,2026-12-20)。根源 worker 端點**不在清單內**。`app.mrliouword.com/webhook/stripe` 於 2026-12-15 實測對未簽章空 POST 回 200(風險,待 Owner 決定停用或補驗簽)。

**更正 §9.6(路由前提)**:UNRESOLVED → **已驗證**:2026-10-22 main 部署後 `mrliouword.com/pricing`、`www.…/pricing`、`/pricing.json` 皆 200,首頁未受影響。

**新增待歸位產品**:MRL Club、MRL Destiny(涵蘭教會館)兩個衍生產品不在根源倉庫、倉庫地圖、法典與定價目錄;來源待找回(見 `docs/MRL_SYSTEM_STATUS_2026-12-23.md` §4)。

**本次合併**:PR #24(`c45c520`)— 付款判定修正、首筆證據不覆寫、`GET /ledger/fulfillment` 核對頁、人工履約程序。
