# MRL 根源倉庫（MRL Root Repository）

本倉庫 `dofaromg/mrliouword-root` 為 MRL 系統目前已確認的**根源倉庫**，其 `main` 分支為治理與定義的 single source of truth。

> 倉庫改名紀錄與舊網址轉址驗證狀態見 `registry/MRL_REPOSITORY_MAP.json`。

## ROOT Authority

- Root Owner：Mr.liou / `dofaromg`
- Origin Signature：`MrLiouWord`
- Canonical Namespace：`MRL`
- 根源修改權、命名權、授權權與最終解釋權由 Root Owner 保留。
- 所有衍生倉庫、平台、鏡像、Agent、產品與部署均須回鏈至本倉庫。

## 官方平台拓撲

```text
MRL Internal Products
  → mrliouhan.ai        # 官方後端／API／服務層（正在轉移回自有控制）
  → mrliouword.com      # 官方前端／入口／呈現層
  → User / Device / Browser

DL580
  → MRL Definition Runtime
  → Registry / Law / Particle / Build / Verification
  → 驅動 mrliouhan.ai 後端能力
  → 由 mrliouword.com 對外呈現
```

## 核心文件

| 文件 | 內容 |
|------|------|
| [MRL 主權聲明](docs/SOVEREIGNTY.md) | Root Owner 權限、根源地位、協作邊界與變更原則 |
| [MRL 系統定位](docs/SYSTEM_POSITIONING.md) | GitHub 根源層、DL580 定義執行層、後端與前端定位 |
| [MRL 命名規則](docs/NAMING.md) | `MRL` 前綴、檔案、模組、倉庫、分支與版本規範 |
| [MRL 外部材料命名規則](docs/MRL_EXTERNAL_NAMING.md) | 外部來源一律轉 `MRL_EXT_` 品牌別名；映射表在 `registry/MRL_EXTERNAL_NAME_MAP.json` |
| [MRL 粒子法典](docs/MRL_PARTICLE_CODEX.md) | 工作區定義層收斂後的 canonical 定義集；容器在 `registry/MRL_PARTICLE_CODEX.json`，經 `mrl-notion-webhook` 收斂、Root Owner 核准入典 |
| [MRL 粒子語言模組](docs/MRL_PARTICLE_LANGUAGE.md) | 三世界粒子循環的可執行封包與可逆狀態轉換基礎 |
| [MRL Claude 執行模組](docs/MRL_RUNTIME.md) | 透過 MRL 三世界封包執行 Claude 文字對話的本機 CLI |
| [MRL 官方平台路由](docs/MRL_PLATFORM_ROUTING.md) | `mrliouhan.ai → mrliouword.com` 的官方路由與遷移規則 |
| [MRL 營運規範](docs/MRL_OPERATIONS.md) | 正式信箱、uptime 監控／status page、DL580 備援與災難復原 |
| [MRL 系統狀態核對](docs/MRL_SYSTEM_STATUS_2026-10-18.md) | GitHub、CI、部署、營運與待驗證項目的證據化盤點 |
| [MRL 系統狀態核對 2026-10-21](docs/MRL_SYSTEM_STATUS_2026-10-21.md) | 本體入典(31 粒子)、入庫批次 `ingest/2026-10-21`、Notion／安全待辦之全系統復盤 |
| [MRL 系統狀態核對 2026-12-23](docs/MRL_SYSTEM_STATUS_2026-12-23.md) | 金流實況(第一筆付款、銀行已綁、4 個 webhook 端點)、根源帳本未落帳、Club／Destiny 待歸位、風險與分工 |
| [MRL 外部節點回填](docs/MRL_EXTERNAL_NODES.md) | 188 Workers／45 資料庫／5 線上服務、1 無回應／4 webhook／Stripe↔Worker 關係之索引回填；登錄檔 `registry/MRL_EXTERNAL_NODES.json`，重放腳本 `tools/mrl_nodes_probe.sh` |
| [MRL 雲母體備份紀錄 2026-12-26](docs/MRL_BACKUP_LOG.md) | main `3014956` 的 101 個追蹤檔中 99 檔（不含 `examples/` 2 檔）逐檔鏡像至 Dropbox `MRL_ROOT_BACKUP/2026-12-26_main_3014956/`，99／99 content_hash 比對通過；含切片重組命令、排除項與下一排程 |
| [MRL 連結建構資料庫](docs/MRL_LINK_INDEX.md) | 根源倉庫全部連結與端點的統一索引與實測（內部 67／0 失效、外部 254／201 為 200、Dropbox 抽驗 12／12、Stripe 8／8）；登錄檔 `registry/MRL_LINK_INDEX.json`，重放 `tools/mrl_link_check.sh` |
| [Cloudflare 連線設定](docs/MRL_CLOUDFLARE_SETUP.md) | API Token 政策與 OpenAI 網域驗證流程 |
| [隱私權政策（草案）](docs/legal/PRIVACY_POLICY.md) | 對外服務的隱私權政策草案，待法律審閱 |
| [服務條款（草案）](docs/legal/TERMS_OF_SERVICE.md) | 對外服務的使用條款草案，待法律審閱 |
| [安全政策](SECURITY.md) | 漏洞回報管道與處理承諾 |
| [授權條款](LICENSE.md) | 專有授權；商業授權洽 legal@mrliouword.com |
| [商業化策略](docs/business/MRL_COMMERCIALIZATION.md) | 商業模式、定價、公司/商標/金流方向與 90 天路線圖 |
| [SLA（草案）](docs/business/MRL_SLA.md) | 付費方案的可用率承諾與服務抵扣 |
| [商業帳本](docs/business/MRL_COMMERCIAL_LEDGER.md) | WP-11/19:客戶／授權／訂單／付款／用量／收入的登錄鏈與 schema；§9 收帳現況(Stripe `Mrliouword, LLC`)、收帳入口 `POST /stripe/webhook`、定價頁 `mrliouword.com/pricing`(§9.6) |
| [IP 登錄簿](docs/protection/MRL_IP_REGISTRY.md) | WP-11:原創資產 IP Ledger、著作權、商標候選 |
| [安全基線](docs/protection/MRL_SECURITY_BASELINE.md) | WP-10:憑證管理、供應鏈、Guardrails、暴露收斂 |
| [營業祕密盤點](docs/protection/MRL_TRADE_SECRET_INVENTORY.md) | WP-11:祕密性邊界與合理保密措施 |
| [能力映射總表](docs/protection/MRL_CAPABILITY_MAPPING.md) | 外部成熟機制 → MRL 工程層映射的真實歷史紀錄（實事求是,external ≠ MRL 已實作） |

## 目錄定位

- `docs/`：MRL 根源治理、定義、命名與平台規格
- `ingest/`：待比對來源、證據、外部材料與版本鏈
- `examples/`：非 canonical 的實驗與示例
- `main`：Root Owner 核准後的 canonical 狀態

## 協作方式

所有變更先進入工作分支與 Pull Request；只有 Root Owner 核准後才可合入 `main`。AI 與外部平台只能提出、執行經授權的變更，不取得 ROOT 身分。
