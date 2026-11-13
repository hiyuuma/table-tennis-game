# 第9ラン RC1 作業台帳

CodexがUI・PC操作・期限通知・検証・梱包・共有設定/最終統合を担当。Museが実描画検収とコミットを担当する。委任なし。過去台帳は `reports/run9_start/docs/TASKS.md` に保持。

| 作業 | 状態 | 証拠・残り |
|---|---|---|
| ワイド肖像/本文2列、ホーム、1920対応 | 実装済み・構造検査PASS | UI241配置1131項目、実描画は引継ぎ |
| Enter/Space/Tab/矢印/Escとマウス | 実装済み・合成入力PASS | PC403項目、OS実操作未検証 |
| 期限通知の決着 | 実装済み | FR07/FR32、AC07/AC32/AC33対象。専用画面・期限3日前/終了理由/次の操作 |
| quick画面操作、保留オート保存、演出簡略 | 実装済み | 既存保存形式/ゲーム計算不変 |
| 30/24/48/53/24/513、原稿/素材保持 | 確認済み | run9_preservation.json、167保護ファイルと原実セーブ42件 |
| 23段階フル検査 | 実行中 | 再起動前11PASSを保管、再開後は継承0で最初から実行。checks_in_progress.jsonを正とする |
| AC21補足C14両系統 | PASS | run9_independent/result.json、15項目・通常年度2件 |
| RC80撮影状態の構造準備 | 事前PASS、最終段階待ち | capture_rc_preparation.json、390/1280/1920 |
| 実描画/目視 | BLOCKED_ENVIRONMENT | 新PNG0。Xvfbソケット制限、LinuxはImageMagickも不足。run9_visual_handoff.md |
| Windows/Linux/Web ZIP・実PCK照合 | PASS | native_export.json / web_export.json |
| Linux ZIP展開後の単体起動 | headless PASS | run9_linux_standalone.json。実画面は未撮影 |
| FR35/AC39全74行 | 対応案作成済み、最終検査へ束縛待ち | run9_traceability.json DRAFT、対象外扱い0 |
| 最終文書・ソースZIP・4成果物ハッシュ照合 | 残作業 | フル検査完了後に確定 |
| Windows実機/ブラウザ/実タッチ/性能 | 未検証 | 原要件の対象外に変更しない |
| 表情差分/追加背景/CG/専用奥義演出/BGM/SE | 未制作 | 原要件の削減なし |
| コミット/push/公開/課金 | 実施しない | コミットはMuse |
