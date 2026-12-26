# MRL 根源倉庫雲母體備份紀錄（Dropbox）

> mrl_asset: true · namespace: MRL · origin_signature: MrLiouWord · 只增不改（LAW-2 NO_DELETE）

## 1. 目的與範圍

Root Owner 指示：所有資料檔案最後都要上傳銜接 Dropbox 雲母體備份存檔，確認穩定保存用戶與系統資料。本紀錄登錄 2026-12-26 對 `main` 提交 `3014956` 的逐檔鏡像備份，以及每一檔的獨立雜湊驗證結果。

三問：本體／載體 → 載體層（備份不改動任何本體定義）；對應階段 → Trace 與 Replay（每檔可由雜湊追溯並重放還原）；驗收證據 → Dropbox `content_hash` 與本機 sha256 逐檔比對，非通用例子。

## 2. 備份位置（Dropbox）

| 項目 | 值 |
|------|-----|
| 根目錄 | `/MRL_Mother_Anatomy/MRL_ROOT_BACKUP/` |
| 權威鏡像 | `2026-12-26_main_3014956/`（逐檔，目錄結構與倉庫一致） |
| 倉庫提交 | `3014956`（main，2026-12-26） |
| 追蹤檔案數 | 99（提交共 101 個追蹤檔，其中 `examples/` 2 檔未納入，見 §5） |
| 總位元組 | 616,628 |
| 逐檔驗證 | 99／99 通過（98 檔直接比對；`registry/MRL_EXTERNAL_NODES.json` 以 6 段位元組切片比對） |
| 舊基底 | `2026-12-26_4ddab6f/`（26 檔 + `revisions_b16c09d/`），保留不刪 |
| 退件區 | `snapshot/_rejected/`（base64 快照錯誤片段 p0.bad1、p0.bad2、p3.bad1、p4.bad1），依 LAW-2 移置不刪 |

## 3. 驗證方法

1. 本機以 `git ls-files` 取得 99 個追蹤檔，逐檔計算 sha256 與 Dropbox content_hash（每 4 MiB 區塊 sha256 後再 sha256 串接；所有檔案 < 4 MiB，故等於 sha256(sha256(bytes))）。
2. 以 Dropbox `create_file` 逐檔上傳（UTF-8 文字；全部 99 檔皆為文字檔，二進位 0 檔），回傳 `size` 與本機位元組數逐檔核對。
3. 以 Dropbox `download_link` 取回每檔 `content_hash`，與步驟 1 比對。
4. 超過單次輸出上限的 `registry/MRL_EXTERNAL_NODES.json`（151,860 B）改以 6 段連續位元組切片上傳至 `registry/_raw_split_3014956/`，每段獨立比對 content_hash；本機已驗證 `cat part1..6 | cmp` 與原檔完全一致。

### 3.1 `MRL_EXTERNAL_NODES.json` 切片與重組

| 段 | 原檔行 | 位元組 | sha256 | Dropbox content_hash（已核對） |
|----|--------|--------|--------|------|
| `MRL_EXTERNAL_NODES.json.part1of6` | 1–800 | 28,807 | `5aedfe16511e521cbb275129fc00a44604697e24e82e192ba759ab457acb60a8` | `e949c0401eeb7f7bdc9dbf5c86f37bb37f9daf4034e2179a32feb2b047c67a0f` |
| `MRL_EXTERNAL_NODES.json.part2of6` | 801–1600 | 24,564 | `9b75e1f5ff5da2a905601eb0b7cc5e537f0b3fe2672e5e45eddc32ad833475dc` | `3d9de6ac9b5108d4a69a53ca2bf39140736e35dd8ebcf38123ea0999c5db9841` |
| `MRL_EXTERNAL_NODES.json.part3of6` | 1601–2400 | 25,310 | `86ed01006fc67d05acf163898a5293b1dece6a518380fee775375292c7b9007e` | `9f20e555942e731e7e5e46c57f804c66aa3e6be14d5e9206fedd89d73096742d` |
| `MRL_EXTERNAL_NODES.json.part4of6` | 2401–3200 | 25,585 | `10b6b2396292f0c989b175ee9c60c0908b01f886c6ed3901c4d507475deac419` | `2ca2f9785547de28630a0c6d1de12a80356c1d97da50b0b3d378a05480b6e9fd` |
| `MRL_EXTERNAL_NODES.json.part5of6` | 3201–4000 | 25,480 | `c020633139b18699d80665103536601525f432bd4ce4f6e73882aaad689b1a7b` | `2f3601485d74a427042655ff18510fc07a4f1544452a55cb6cbb9cbb5563a070` |
| `MRL_EXTERNAL_NODES.json.part6of6` | 4001–4673（末行無換行） | 22,114 | `57be5fbb52d5476e0154414908816dca8c37bf4a8600ec55887c727fe0a1e950` | `ff24e7ab26f9e723179f6461111611157de817db48bf205744b4b1fada9d0b09` |

重組命令（在 `_raw_split_3014956/` 內執行）：

```bash
cat MRL_EXTERNAL_NODES.json.part1of6 MRL_EXTERNAL_NODES.json.part2of6 \
    MRL_EXTERNAL_NODES.json.part3of6 MRL_EXTERNAL_NODES.json.part4of6 \
    MRL_EXTERNAL_NODES.json.part5of6 MRL_EXTERNAL_NODES.json.part6of6 > ../MRL_EXTERNAL_NODES.json
sha256sum ../MRL_EXTERNAL_NODES.json   # 還原到 registry/MRL_EXTERNAL_NODES.json，與重放腳本路徑一致
# 期望：947e9861332076b79afb95ba496a8b5492ec3416c32017babc46ea144e4b140b  (151860 bytes)
```

另有 `registry/_verified_parts_b16c09d/`：前一版（b16c09d）的 3 段邏輯切片（帶 `_part` 包裝、不可位元組串接）與其 SHA256SUMS，作為歷史對照保留。

## 4. 逐檔驗證表（main 3014956）

| 檔案 | 位元組 | sha256 | Dropbox content_hash | 結果 |
|------|--------|--------|----------------------|------|
| `.github/CODEOWNERS` | 97 | `d639d036f48ce176292d864e2241ced068851b2a8aa32a3ace20a4c72e7bfb14` | `3cb6742a0f45b6a15ebd178e15ff83a0ce120bda9766069a2f93f95f2d9654c1` | 通過 |
| `.github/ISSUE_TEMPLATE/custom.md` | 126 | `a062d66844de4e399924f13739309fcd6fa478edca7a6733ba2f9bdb85b9f45d` | `4f6365f915361481cddbcb0e1492e3a08926f11349e622c99c85be85b573c101` | 通過 |
| `.github/workflows/ci.yml` | 1,700 | `085daccce0518ea02afe03c29bdf5f23963f0873c2c7391b4d5d81b4882075d9` | `0b8e3d99426d6551bc39e464ce95e8d2204dcba1c0c55d0e78ad30b1565e5988` | 通過 |
| `.github/workflows/mrl-health-probe.yml` | 825 | `8998bf1018779a3b452df57e58ae2d796479d9148700dc186885db70295771e8` | `e064981ff58c5156cef07f63cf9b189feb6c56fb56815ae960e6d22eb6fc4915` | 通過 |
| `.gitignore` | 135 | `4da499dc26d771021687cff2f8bb3b12b892035ad981f0d45182d37787f58777` | `2e783e6582ec3389e12657f8dd48254d35249d9a018da67c5b863289a71acb15` | 通過 |
| `LICENSE.md` | 1,590 | `a87c2e5ea865bf2825febd0d08bc69922e94bd3b2b4b8bb5f30de017047d311f` | `283e944ef8a3efee885ff08f10935315322992fe95323cfd274b70be22c720ec` | 通過 |
| `MRL_Pipeline_MANIFEST.json` | 3,253 | `2728ec3e6ab5355316ad438741f1e4dc56d001c6ba34dfc521133b3baff83be2` | `f72162926f6ea39221e6afb4845fc6a2254dc828f76bd7b3cf312fab0cb373f1` | 通過 |
| `README.md` | 5,028 | `11eb83df90d3e938b4aab6298c3ceedd3f56122757f41798c45cda66f9aeb22b` | `7ed5cb9c5a946db12e943f67facd7e2db3edd4d8cc8fce13f59863edf2fb96c1` | 通過 |
| `SECURITY.md` | 908 | `60add2cad21e604f9a0e6af57b1ef166e9a3a8e00eddf80e9cd5da1d86493e1d` | `ecf683fa80fa3926e336427ac89eb77e0052921dae99b4ee65cc547507d2049b` | 通過 |
| `cli/main.py` | 3,350 | `c65d21b5861c9165623e8aedee8da91d6fc2b3a8a3b6c6606649b21a7166e9c5` | `02b31abf3e795549db680ca80c52b83400c3f56315669bc540a56ad70a53eb0e` | 通過 |
| `docs/MRL_CLOUDFLARE_SETUP.md` | 3,252 | `90085e80c27cecdea62192de09b59c7cfbbe54b7652b3c90a7143dcc59f20e49` | `8d276a27f6189971cf64899057b8b5809d02d15da7863b73b86944bd7ba77108` | 通過 |
| `docs/MRL_EXTERNAL_NAMING.md` | 3,325 | `059a7fc08122bb920b1b499e67317c7542975f5de6c1ba422821951eb4131b13` | `d94f418ad0e0f7e607764b2a468bc7885157dcd235edebdd445a031a87edf32d` | 通過 |
| `docs/MRL_EXTERNAL_NODES.md` | 5,682 | `148c21dd780b092971443ff700511aad3aa93577bd5fda156897c18bd626965f` | `e60b743479020fe20fb0167fdd7139b07a46d2903b470357bff6e41de82297fd` | 通過 |
| `docs/MRL_OPERATIONS.md` | 5,734 | `ff6884e808035a01a628cf9ce530263d3d77b36bc622817dacf6faa33ce04240` | `1fbc5970584021a33981edc6bf420718365f272fffb35d8cb217e578fcd911b2` | 通過 |
| `docs/MRL_PARTICLE_CODEX.md` | 5,168 | `e7e1987d8d992439d518ba8aca2324e33f62496e655c0543b478935171f887d9` | `28993495417ce7be60671deb7c51aeb084f49fbb04a22921527983c9213ce655` | 通過 |
| `docs/MRL_PARTICLE_LANGUAGE.md` | 1,979 | `babadaafb5b755e103d54ee10ba9c15a6cc41269ee599c43c6b1110467785343` | `4858cea5559edfd53d41c30703c4e85c436568301c62296b9a6503e67ff19816` | 通過 |
| `docs/MRL_PLATFORM_ROUTING.md` | 2,553 | `4ccfdfa460111e24057ca3c21393f6f93b972b0af0edd5a1f3d1d52a1dd7b57d` | `a64a54c80c208faf2998846d715727b1b421a3cdbd9720b300b2d5f047fcd776` | 通過 |
| `docs/MRL_RUNTIME.md` | 1,444 | `fe502a1a6562ecfd2fb5f3887dd43b4beff326c6b25f6cb4d47d7b302520a160` | `a3fe34308903d4cf785f749da22b49926e715198fb2d2a6d8f0c96084402afe6` | 通過 |
| `docs/MRL_SYSTEM_STATUS_2026-10-18.md` | 3,158 | `3f38cf706812fd806c61a553b9a518d8f5d63a0e52ca661eaab9c421907d1af2` | `e90e9d58ce990ffce91cafe78eef15dbb3a6ba083eb10326044af7075d4ebded` | 通過 |
| `docs/MRL_SYSTEM_STATUS_2026-10-21.md` | 5,326 | `f8b4e7ac9157818a3f4b84b3bbf92a7a609720d42c751f7052f594783ffae32d` | `576d0db749b528998cf0577480abafbaf37086e1db6de2028ba9ac4663bbb848` | 通過 |
| `docs/MRL_SYSTEM_STATUS_2026-12-23.md` | 8,883 | `dd5e52518217d47ae9e36cf961c9b6a863b50e99edc7afdce26b7e5919b5bf7d` | `f15b24c6b3c16a7d20d6f6297dbc4c401c95687180a3f1f9f58c1b279effeddb` | 通過 |
| `docs/MRL_工程規範_v1.0.md` | 2,320 | `949a69e072e131756a81ae6484056a06244adfd940b1179ed075e9f4ad7e28cc` | `f6ec5c165f250f3967fd2b53fd79e5fa9f5a73674dc297f1125c1c6f03cfbd7e` | 通過 |
| `docs/MRLiou_Particle_World_Canonical_Chain_v1.0.md` | 7,185 | `374ee0cba6b7a470eb85c423bf0989eba37c95895aa10cacb03aa45db0ab8d8b` | `5de5521efacc3ddb1847396437fa253528b09e3cc3e89a6a6bd56e5dc63871d1` | 通過 |
| `docs/NAMING.md` | 3,475 | `2abe1008cadb4c9a22ebe33b3d86274230b60f962270001c37f33ed10c690ff3` | `6e6e60094d5bbfbd352e823b2727449e205f4e2db07a1787d9d0514385073c73` | 通過 |
| `docs/SOVEREIGNTY.md` | 2,286 | `d34cfba32db98c7178108c22972d47210dee748a9c5706225f70627e46f546bc` | `c5d6fed4ae94893c2383d4ba6dbb3dcce8ee42cc218c4891c3aa2eb2b93b83e1` | 通過 |
| `docs/SYSTEM_POSITIONING.md` | 3,260 | `bceb3fc93ce4bdac186c3eea469a285ef0d78ce528dd73deff8d5be14824cadf` | `faa3d59e53d1497c8a17d52121c862dc7c545db85d8118af629dea8d8faa3296` | 通過 |
| `docs/business/MRL_COMMERCIALIZATION.md` | 7,130 | `e10578e71b182769cfa2ce02d124755bc314e068804672e566508453d9191aa5` | `7abafe46fac2a16ef608d71624f563ac678f925f05747fbd7d944338ba8a1f1f` | 通過 |
| `docs/business/MRL_COMMERCIAL_HISTORICAL_EVIDENCE_BACKFILL_20260905.md` | 16,030 | `1ac5751bf69a9a3e22ca1c3b8b1e8020b406871e74165fcdce66de2db2faa07c` | `91ac45aec46187ceb1fa489ea1b63c04f6d3073715edf39c4372bdcc5beb596e` | 通過 |
| `docs/business/MRL_COMMERCIAL_LEDGER.md` | 18,280 | `296978d6f579947f953c154697537f4e6ac38d8846d7df663ba225bba60b2611` | `202a0ac3adcb9cab376f21f8ce442c827dd964dfca8cb48a8c04a8ecf1343c5f` | 通過 |
| `docs/business/MRL_MANUAL_FULFILLMENT.md` | 8,439 | `d7eb373eac0bf69b9d768a3bd0a57d0290ae7bc554be309c58b5a61c015efd66` | `a85d4e385cb1b2a5ca1b368226f5eb6457acb5551823fda82292d389fb384cb1` | 通過 |
| `docs/business/MRL_PRICING_FULFILLMENT_AUDIT_20261023.json` | 20,200 | `c03b249e688fd3c6e7764fd1c442dcd4aa11434fbad86d47fb809f9e2ed989ad` | `de41075220be3b6db1eced7bdb88bfb5813545b202e2c4ed38da55a444dfb45b` | 通過 |
| `docs/business/MRL_PRICING_FULFILLMENT_DELIVERY_20261023.json` | 3,533 | `96d943665fffac00156af5cd02dd9f033fca8e354ab557327e5ac4dbf0c65abc` | `0a628ff94a2661584cc70dbfac21530cadbaf2c6a16d993ed6fc4f5b6e870531` | 通過 |
| `docs/business/MRL_SLA.md` | 2,443 | `ec03b7875d59dcdc5c0a5f798504d73d015e5b0dec6e7316a90242f006cf7bb9` | `4e51965eef59768809c0e4246e25d48fb15de6c3009b3ff11acf4df768c06798` | 通過 |
| `docs/history/MRL_OPENAI_AN_ALIEN_MIND_OBSERVATION_HISTORY_20260907.md` | 12,933 | `a2d7f3aa9f07250e36d52a62a642ad45d31594714c7189d6dcbf75a5f06b81fb` | `e1569f774f291b6d98522d6809d16442d0365b5c2964a00a5aefb681b487f8cb` | 通過 |
| `docs/legal/PRIVACY_POLICY.md` | 3,505 | `56a3086e2fc6e4ed5f9c8b47597fd7b25c61ef58fe16e384c26ad41426170ddc` | `2404fb686d95ebbb159dc72ed827138a8e9fd5268936ac426ac8d1523e140589` | 通過 |
| `docs/legal/TERMS_OF_SERVICE.md` | 2,709 | `718566d1cd4ac13cb7a9b0ddb7c2dba6c4bf0541167cb86fc96b122170b86548` | `90c67ec26822c0f6a5ae44da8284822440ffefd14df8c31bceed7cc47e5bb402` | 通過 |
| `docs/protection/MRL_CAPABILITY_MAPPING.md` | 4,356 | `981798d803195a27324200d625ba5f5bb71dcaef1868d1653665510494d7b331` | `5b214a75ed56d71d5fe3aad6f967b9128606248fcd70abe032b714451304f976` | 通過 |
| `docs/protection/MRL_IP_REGISTRY.md` | 9,337 | `52242e7aecc3ac5a14d8b5d4146e0c64656daa73d2f42c5afea62df22aa19790` | `98f96c15cea575deb1d02a0e1e6b3868c9ea4fe16bc8dda4eed577e65283f503` | 通過 |
| `docs/protection/MRL_SECURITY_BASELINE.md` | 4,555 | `4212b98d79dfa7bd352c4543a1c4f7876b44b53e98187dda31656d1cc4711c81` | `f16181856c088e391477b108cb72f6fccbefb3bfbf35004e30005f827bdcf3c2` | 通過 |
| `docs/protection/MRL_TRADE_SECRET_INVENTORY.md` | 3,276 | `bf32992d03cf0f60a8312154a59811c5d6e3f3dcf787e8eb25476cd0fe30d6a7` | `5c7374414ce1ef7073c2400bf2e9a706a26237e4150a6363493ac98f42da4865` | 通過 |
| `ingest/2026-07-25/definition/MrliouAI_CoverageMap_v1_0_0.md` | 2,492 | `e373a467459c5ee71e76d538447e0fbd61e2d9b84f4b71b508650e021592b600` | `fd52519d2c623f0b4ffb4615b27ea239df5ef909917173dbb687f51cfcd87ce9` | 通過 |
| `ingest/2026-07-25/pipeline/logic_pipeline.py` | 1,452 | `811b34825355c0056f6b0ee9bf683d3f945639876ff75f549239b9efb5026664` | `3693789a5fe11c63a52488a10d7e3a9483d5c57c2fddd9f54df2ac8e235013a9` | 通過 |
| `ingest/2026-07-25/pipeline/pipeline_sync_localfs.json` | 661 | `6eb54e0eaa53568febfa067b4548d991c3a5dd3313ea75afac276b3d3ce73a10` | `18d53976f1db68f6718540181bc6793a4326e55512e6fffb43f96e43a0a4b6f2` | 通過 |
| `ingest/2026-07-25/registry/asset_registry.json` | 1,555 | `16970e3e323812761220cb2fa2b596cc314545db56b2bafc434ff82f51f625e1` | `90242fb487974ade1c5322a01b383e5be17a6e0d7352c64b64d26016cb70815d` | 通過 |
| `ingest/2026-07-28/analysis/Syncthing_檔案分析說明_v1.0.md` | 4,829 | `19c9aad85ad316a7f654184bb89427091c5aa343c364af46b9be2cee7f7e7572` | `73c16611786c35ca0f4f371ba88cf7775eb275ee1a018b149c676863e79d9587` | 通過 |
| `ingest/2026-10-21/MANIFEST.json` | 4,872 | `8716b0871ea3822de3e6012f35719b8afae523a67007951d676c510547148974` | `6fe8cac420b84067315e5adf5250fc0d6d7685467d98754cccd575af0e2a7622` | 通過 |
| `ingest/2026-10-21/extracts/MRL_Blueprint.definitions.json` | 3,781 | `3f33b81a9fa32c5245e26bac949b9b6565e04e7d5c3f32dda827d27c256e4869` | `c98f8d8fe2afb87c70e3837591fad66511106bd44930d5f9a646b9ed1e7c2211` | 通過 |
| `ingest/2026-10-21/extracts/MRL_FormalCore.definitions.json` | 3,719 | `f46b69f758118cf5cbdf492f01e526311a71ca4f5ce8d69259681545fe616b35` | `0f48585bd959ac987a913cf5372d86069a85eda35d602675a4c3845410a31b93` | 通過 |
| `ingest/2026-10-21/extracts/MRL_L1_Gate.definitions.json` | 5,962 | `dfaf9c7efd79cf49cc6b57c865ed488a14fbe26902cc1ad3202263687506b2ff` | `38ad820639fcdff259375936c0e8c5f39aedb9fb73e43710dc8cef7887cd72aa` | 通過 |
| `ingest/2026-10-21/extracts/MRL_L1_Gate_ParticleRuntime_lineage.md` | 2,796 | `c6a6baaa319b4fae8a6e72587cb4840e8b8ef757c940aaf72379c8f02168ad2f` | `b2b0481fef8d7f78dd614baa6b38d3c9150ac0a2ebecaf5e057e78289e6c77a2` | 通過 |
| `ingest/2026-10-21/extracts/MRL_ParticleUniverse_Blueprint_v1_0.outline.md` | 3,049 | `2d5b3e6a60a4fcb75ded2cd36108611424f58595ec125deb95a5451d8f475654` | `1007d6d14972fddeea532ba1d440c852021a9e7aa4f5687c6d8d72dcfcd3bffd` | 通過 |
| `ingest/2026-10-21/extracts/MRL_ReversibleCore_Formalization.outline.md` | 2,587 | `d9bf2fe748a70dca4f5ef8b2552b9f78fdaf414233b2d94257498a3e6ff2353a` | `2371b751b418eeae4902de7b5afb0b0386b02da74387307398c7f99cd048f0fb` | 通過 |
| `ingest/2026-10-21/extracts/_l1_v1_3_file_sha256.json` | 751 | `b728c1e4859d19bc05c83964abe876fc500f29b461c1c3065c5237da7c46b709` | `47c7727ab75da1ccfa3d1617f5a552bde8c9949cd0eefd1931c0ee5645a5b5fd` | 通過 |
| `ingest/2026-10-21/raw/PARTICLE_ESSENCE_INDEX_v2.json` | 7,679 | `1a7b38c1fa99018ac419ca99309a28d5c7e55e8f55d828f4ca4b94fb0639a870` | `fd11e1ba698855c3a16c11a7d7490273a1856186a02a585a75c7bf3c775d80b3` | 通過 |
| `mrl_language/__init__.py` | 163 | `5e7ef99b55f6998be379575d5f98b7b4f08bd2f343cb61a8cfe643659237e469` | `2e13f1f8dbdc08b6863db1ff9ff4f7367f37f90348c5f54fdecfdde46ddcc76a` | 通過 |
| `mrl_language/__main__.py` | 83 | `887fbb10f13e911e249612d1a440fd096d1e63fb208ed3db4de71e05fc264aab` | `e848826e08e45752c54a4a6c99a007eae356ff5004a0f1488a783eb3cf9d1967` | 通過 |
| `mrl_language/core.py` | 4,306 | `a275c32540d6c56cb8dfae733b15867ac5c08514416561420827ad6bd7052843` | `6696cb29b58c4f93539ed9ed3144dac5073f752afc714b7a25090e180b13461f` | 通過 |
| `mrl_language/verify.py` | 2,702 | `3c07c195c4193905dd166b42e3c5a877dae0222d228ec6a1616a71c7b29fd01a` | `2beeb1f0eb896ebc03061e1aac133a05733d80d59a565877ffffaa56f5b9cae2` | 通過 |
| `mrl_pipeline/__init__.py` | 874 | `80ca047a2941ce2e49ca0d4942bff7f2fdc511ad45288bc225a1df831dc97136` | `c241cb77b9601174a77a675754bb86e62239b6100f6dca64e092838cca150d73` | 通過 |
| `mrl_pipeline/bridge.py` | 1,558 | `105473225ed6cf2a7143e96019a2419008ded0ee9dfa2e8e566d3114ef8e05c8` | `7c311baad09ca45237c9cce9078729412b96baea14a3cf37c2bb2645269077d1` | 通過 |
| `mrl_pipeline/codex.py` | 7,766 | `f7c0ca7ca23e198a6fbcd2b76ef8901a145370a73550e2d223e458784ee0256e` | `d483d2f273b94e125d2607f008c9f6d984ccbe64d013e31b2b231dd76a890127` | 通過 |
| `mrl_pipeline/context.py` | 1,496 | `d85c6f2a4256dc4e9752d5622fc27d2c970d050f914759b81364106ea2198e66` | `7ea42771a075e243ede2c7c163b3019db603eb15ca4eaabe727a83c5d41a8c83` | 通過 |
| `mrl_pipeline/fsutil.py` | 3,111 | `eb2e3852bd834c59361a4192534050d76de1a603a9c4987f5f4942009c402a5a` | `73c429e76b72078f8af0812cce897d7843dbf1495c8674587744f0b3b6b34536` | 通過 |
| `mrl_pipeline/graph.py` | 5,262 | `c5047b78e8dd11adc3b9a4ef1471177b249495a49847a0740a6a32c4ecc9fe72` | `94eaa5e208992b24322a4bd4ca28cd19778fdea23d4b61bff4e2341a8134c874` | 通過 |
| `mrl_pipeline/runners/__init__.py` | 1,397 | `796cdf8dcd115864e0a9ba1dc8b9d92b693a0029256935feca1d698cfa37fda7` | `8169116d536616afca775a9e52b5f4deb649ec3364aba270c1db30f0f5c86639` | 通過 |
| `mrl_pipeline/runners/audit.py` | 2,784 | `cc66a55d8195f7ab99638753b927db97906423995048f3ff6f86771c16823f4c` | `6504e82616ff951b10f99047e5b4658700ab129d3a660a5137955d8c7b5f951c` | 通過 |
| `mrl_pipeline/runners/converge.py` | 4,301 | `49df962c680d1179483955f8ae3e1bb92ae5868f036c4e6ade04a1a04c38f065` | `3d8e58059c7af24d3ca2ed50cd9b8d49a35e546ecda5e7b10e6b49ee1b0a27b9` | 通過 |
| `mrl_pipeline/runners/rebuild.py` | 1,919 | `5101901ab38f4c3e08bf03822dd5d5e08be1e6d4fbbbf23d3876f4ba2b197860` | `487749a6cac4349c2cc59a98341b49683e644d15b211a923ab433c972cbed794` | 通過 |
| `mrl_pipeline/runners/repair.py` | 1,711 | `3e753ecd8be9a50480eee2d9dac32ab1193b35028985aaae29e9fbe0dc2a7707` | `a637a8e3956c0d5565a4cd85f7a34e8205363257396f7463df6084b577200d67` | 通過 |
| `mrl_pipeline/stages/__init__.py` | 257 | `a472e1a4c4b5c0efcb868c6dd9e1a9803036228cd72faed307c6a41fd8539152` | `26a751094894e5e15ab0eb8339b5e833299b32e8fe7b0617106b4df3f23fc3e4` | 通過 |
| `mrl_pipeline/stages/stage_clean_snapshot.py` | 1,983 | `a2895bba556713c673d18ee73dd4d5c15600b97e7947fc906dda608b49d85d9a` | `65d904a51b85937120d2583bffbe502c344a6b2f084eb5a9819b2ee8abedfaad` | 通過 |
| `mrl_runtime/__init__.py` | 192 | `8ae2265cb40be2182c3a6881e968f87c35f676e423818053102a108294cb6f52` | `9192d54ef2910b5d91529482ff6675fb1905333bca34ce5248635e0f990e82bc` | 通過 |
| `mrl_runtime/__main__.py` | 80 | `3d2438ae92f4746e9ffaa1f837b1fe803f6281091d1f31f8c95643716f257d9a` | `a0af8ee7df6268e9aebe4197fac490d000a803796f5070e7560d6680713233dd` | 通過 |
| `mrl_runtime/anthropic.py` | 3,303 | `312cb57987b9bcb40ea8544c9848ff71e59f919fe36c0226cd0ff769dd1fcec6` | `ce25de1fa38e2ea8f833258db905ca1ce0e292b7a0de41b17a6caebd2630672e` | 通過 |
| `mrl_runtime/cli.py` | 2,039 | `fee14b8c5f28c711eed8cffb50d303b87af08f2803c725b4b557f017da1c52f1` | `bcc2727ae1119a4f8be57ec3229fa307bf63e62afbfea49cadd86910ecbcd259` | 通過 |
| `mrl_runtime/runtime.py` | 2,654 | `f51704de51401541342d8e5e2e1e9a6fb59bb1b91eaceec54546fae61deb2ca8` | `4da567cc194183067f8f520f730c89399990bfa52ae9a656f8a7c3b318d2d334` | 通過 |
| `ops/status-worker/README.md` | 1,379 | `728cf847d0ff317139ebfbcce11867f02e57d58f214e1544f4b11c40dbbece66` | `625ae0829833e53f96a01f21d9a052a6696495430ab683190b9c0cc7231255f1` | 通過 |
| `ops/status-worker/src/index.js` | 6,589 | `fe72db949f6caeb4ba2a211f2536b2fd4e864c26d8488d987aa975d074237ae8` | `20800fa84ac4e42a32ffe3c7d8f58184cdfe54fb86f04181fe63029af83b2a54` | 通過 |
| `ops/status-worker/wrangler.toml` | 461 | `7249f700d5b612469da02d69f502f0db701314c7040fc5c1b90bd60c73b0f212` | `01998220848ced59e07d65bf761e315ea44c1b086f6b5ce91077e3cbf2569e05` | 通過 |
| `registry/MRL_CANONICAL_SYNC_v1.0.yaml` | 2,210 | `87a8961648d9a8845539a342aa3f134d85d4126958086cfb78ea4086186eb4c8` | `8f6f5d6dabf785acb3d3be9cb210423235f492d1b2f4de04cb7f8161aee68b1f` | 通過 |
| `registry/MRL_EXTERNAL_NAME_MAP.json` | 6,150 | `f02144c771f1c4ed40db7a07003b1ec806bbed50a5efd983ea7e69b19f969073` | `b8a732e65b953f4aeea9322a2c7a2bfb43be6d85d56a43b39b602f9864cae2cc` | 通過 |
| `registry/MRL_EXTERNAL_NODES.json` | 151,860 | `947e9861332076b79afb95ba496a8b5492ec3416c32017babc46ea144e4b140b` | （6 段切片，見 §3.1） | 通過（切片） |
| `registry/MRL_PARTICLE_CODEX.json` | 49,992 | `570193aee38fbec7b03fa38c06823cd8d41eaadbe08a4e8136c5880677ab89d7` | `55464acb235840ad119b701c09a568c311240a36422449fcf1c7bdc8dddaf454` | 通過 |
| `registry/MRL_REPOSITORY_MAP.json` | 3,140 | `94fa235fa1cebe7a9ea3931a1e998c5237beab1c08632962822d7c4e15499c4a` | `21a997dc04157c6ee404043bd0b6f7ac23a9d5971beddd99fec52105a51946b9` | 通過 |
| `scripts/cloudflare/setup_openai_domain_verification.sh` | 4,905 | `b9bda159e73b7a9fb8e91eee0114e127e8497f130b54f0f73b892e75b00d5db2` | `90c711582dc002502fb41dac00f9be68ff7261bd411fb5a412c93c36cbb7aaa8` | 通過 |
| `tests/test_mrl_codex.py` | 6,029 | `a4638e29ad0a4021292e9c7b1530ec25d88d4d838c7ea52b93731c77682bf8ec` | `0dfb7415940c7e539ece7c6445de68ed27b38aead3dc396e53340a2bb3fd8755` | 通過 |
| `tests/test_mrl_language.py` | 3,446 | `ae437fa98828bf8f5b45a1ade95434a25cad4516582631c395673d6824ee1842` | `7c0b8ef7d0da1ee76fbafbd1f3a5de037cd69946504e22601a72fafaf824c34b` | 通過 |
| `tests/test_mrl_pipeline.py` | 5,017 | `27768b471a98a5cad09e487eab5311ca086eaeef8e4101d66240576b2941f153` | `95104a28121b301a626cc62aa6d7a47fe5fa5fb990b8c4e9793c2de0f3010d4b` | 通過 |
| `tests/test_mrl_runtime.py` | 4,744 | `6e3153b0152b043b78ef25de3ad56ad3e81ea86cc01a754c8a67d1d223eb1fac` | `9a44d7ccd8afeafb3e8054007ae83b6cf87e85ea70b35beb3ff1d3ef31385fe4` | 通過 |
| `tools/mrl_nodes_probe.sh` | 1,067 | `ed74d6f1f7efa178b3bfbb4d9750fc7ce89fd98ae2ffe1b2a144f90cc3fc2892` | `d286f45f824a58f02eae0f848343546685d6eab5898a3a3bd190af6783f6811a` | 通過 |
| `workers/notion-webhook/README.md` | 7,631 | `31fcae535954cc8e9449204c8e90d1264b4f2222f313a9a2d55695b51e6337ed` | `34824e81cbdb1d5f1754a3435c9fa098851872cd77448b1d12450782904bd932` | 通過 |
| `workers/notion-webhook/src/fulfillment.js` | 2,139 | `18d2860e12123fee94896b6e2c606ecb41fa39338e7af87e316b0ba70559bc6f` | `80fafc2ec0b4443daa94708f914f4c85fc912812c44dd42c90038ca4a65a8ef8` | 通過 |
| `workers/notion-webhook/src/index.js` | 24,829 | `a32e2c38729c3d42cca9d3ba7eb8039bdf75c8647c39ab373049b57ac329b9fb` | `8821d4d39d465ee9a783b12248ec5821da884d3b373be1276b004482d1e5c45d` | 通過 |
| `workers/notion-webhook/src/pricing.js` | 14,187 | `0338521d5cb17c813662c4c66b8de800d9f1900a64b6f3bcba1b29fa32b5471a` | `83fa6bf48d7d2e2d4adc18670a5f706591ba0555b95ef391cf3998b16370f823` | 通過 |
| `workers/notion-webhook/test/fulfillment.test.mjs` | 6,990 | `3e918cc1541d3886cd98126be64fd4d7fa767e218bd4414f7027b64c87c9f850` | `b2eb69db25515915c8e2c4bb7b65724d81cf13f2635149c86813e2c4b06adfdb` | 通過 |
| `workers/notion-webhook/test/pricing.test.mjs` | 2,893 | `18e60822b8dbddeb8cc21532e604281c2ebe47db21f15989c98c7d17aa21d741` | `7eb3ab2e29958d631efcd28e2d61230b45e7594af267c5d107865b2822a9f82e` | 通過 |
| `workers/notion-webhook/test/stripe_webhook.test.mjs` | 12,222 | `098bb1b2321e875cafb284d5ad5ffe2ced470b1018f6ea79ababe6da035e607b` | `492ad29be1064d9eaa6e0b8048d62baba9e01547fcc5eefb452c9bf50b8682e1` | 通過 |
| `workers/notion-webhook/wrangler.toml` | 1,865 | `bd6d04c75e72d283f06d3205ed69405f532f08fc0e23bd58e706dc2703ef662f` | `f597ed8f12f248c1a1df3e034dca4452cc2b82131e395881f83c7d24d059c6ce` | 通過 |
| `wrangler.toml` | 1,989 | `c9fc75bd0be675ac4d1274ffc7d718c7102b9b429144f170ab00f93ea2d4ba4a` | `7f1b9d62d37cc66b4b92b856925442c98e13790244851d24a7be5968b5aa79f9` | 通過 |

## 5. 排除與未完成

- `examples/`（2 個追蹤檔，約 19 MB Jupyter 筆記本）未納入本次鏡像；屬示範材料，非本體亦非帳本，列為下一排程（需非文字上傳通道）。
- `snapshot/` 下的 base64 tar 快照僅 p1、p2 通過驗證，其餘片段未上傳；逐檔鏡像已完整覆蓋，快照屬冗餘包裝，不再補齊。
- Dropbox 鏡像為靜態快照，不會隨 main 自動更新；每次合併後需重跑本流程並追加新目錄（命名規則 `YYYY-MM-DD_main_<sha7>`）。

## 6. 證據等級

- FACT：上述每檔 size 與 content_hash 皆由 Dropbox API 回傳並與本機比對。
- 本紀錄不含任何個資、帳戶 ID、金鑰或私有來源路徑。

## 7. 修訂

- 2026-12-26 r2：依 PR #27 審查更正重組命令輸出路徑（還原至 `registry/`），並明示 101 個追蹤檔中 `examples/` 2 檔未納入。Dropbox `VERIFICATION/` 另存 ERRATA。
- 2026-12-26 r3（排程自檢 11:35Z）：`examples/` 2 檔仍未鏡像。位元組上傳通道（put_file）重試一次仍回 -32021（host 未宣告檔案上傳能力）；兩檔以 base64 圖片為主體，文字通道逐字轉寫在本 session 曾驗證失敗，故不以文字切片硬上。Dropbox 已建 `2026-12-26_main_3014956/examples/` 與 `PENDING_UPLOAD.md`（含下列 sha256 供上傳後比對）。狀態：待上傳（FACT），非不存在。可行通道：Owner 本機直接上傳至該目錄，或由具檔案上傳能力的 session 執行 put_file。
  - `examples/MRL_EXT_QC_InputStructure_v1.ipynb` 155590 B sha256 `41344d42b607ba0a6e203c33dfe348a286d0eb68755eceba0c4795186ac30cb5`
  - `examples/MRL_EXT_Vision_Spatial3D_v1.ipynb` 19318243 B sha256 `695c2e0d28fe89e1ce42b2e91c793381b5348038c4e2f5996588fdd9497c7520`
