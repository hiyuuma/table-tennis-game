# 第7ラン M4-4 作業台帳

Codexが執筆・実装・共有設定・最終統合、Museが検収・コミット。委任なし。制作時の節目はreports/m4_4_authoring/production_milestones.mdに保持。

| 作業 | 状態 | 証拠・範囲 |
|---|---|---|
| C21→C22→C23→C25 | 全4名完了 | production.json。1名ずつ本文・統合・年度・条件・推敲を完了 |
| 新8系統・84イベント | 制作・実到達済 | 共通、独立した恋愛/友情、奥義、成功/未完、T/P、当該関係 |
| 全24名・48系統・513イベント | 本文完成 | 576/576名目枠定義。未到達T/PはUNRESOLVED |
| 統合・保存 | 検証済 | 24 owners・24評価対象、0.3.0/schema 3・保存先を維持 |
| 既存40＋新8系統 | 最終版で48/48 PASS | m4_4_all_48_routes.json。同版の全年度記録を保持。M4の42系統は実保存再生済みのチェックポイントを照合して引継ぎ |
| 両校団体全国不出場 | 追加18年度PASS | C15〜C23のR/F。今回追加は6年度 |
| 年間3パターン・24奥義 | 最終版回帰PASS | m3_tests.json / m3_playthroughs.json |
| 全体検査 | 18段階PASS | checks.json。11完了段階、M4の42系統・168保存・追加17年度を証拠照合して保持。残り1年度と全21名の条件を既存関数で実行し、後続6段階も完了 |
| 条件・競合・保留・期限 | PASS | 新T/P336表示、出場126表示、職務42表示、対戦・所属校差分。実到達と分離 |
| yomiyasu | 4稿の推敲・照合完了 | story_review/m4_4_index.json、各review.md / verify.log |
| フォント | 1,336文字・欠字0 | font_check.json |
| 撮影 | 新16状態の準備済、実描画はMuseへ | capture_m4_4_preparation.json。既存92状態も準備 |
| Web | 書出し・PCK検査・ZIP照合済 | web_export.json |
| ソースZIP | 梱包・原本照合済 | source_archive.json。最終台帳を含めて再梱包・全件SHA照合 |
| 原資料・既存本文・runtime・presets | 保持確認済 | m4_4_preservation.json |
| 完成絵・音の制作と組込み | 素材フェーズ | 今回範囲外 |
| PC最適化・FR/AC全件対応・RC・正式native梱包 | 最終ラン | Windows/Linuxプリセット保持。Windowsが主成果物 |
| ブラウザ・永続保存・実機・実タッチ・性能 | 未検証 | 今回実行しない |
| コミット | コミット待ち | Muse担当。.git読取専用、公開・push・課金・外部送信なし |

全体の制限はSTATE、FR35件・AC39件の要件別残件はTRACEABILITYを参照。本文完成とゲーム全体のリリース完了を分ける。

## 第8ラン（Codex終了記録、コミットはMuse）

| 対象 | 状態 | 証拠・範囲 |
|---|---|---|
| 30肖像＋体育館・話者追従・ホーム・小見出し | 実装済み | 原PNG不変、上端45%をcontain。欠落/読込不可の代替図を維持 |
| 台帳・import・Godot読込み | 検証済み | production 31、全台帳39項目。素材108項目PASS |
| 全checks | 21段階PASS | 新規実行18、M2/M3/M4はソースと証拠SHAを照合して保持3 |
| 本文・ゲーム・保存互換 | 保持確認済み | 123保護ファイルと31原画は開始時SHA一致。48系統/513イベント、版不変 |
| 撮影準備 | 32状態PASS | イベント10名×2サイズ20、ホーム2、代替8、試合部品2 |
| 実描画・顔/はみ出し/文字の目視 | BLOCKED_ENVIRONMENT / 未検証 | PNG 0。Xvfb待受ソケット不可。capture_art.pyで再開 |
| Web/Windows/Linux試作 | 書出し・PCK検査・ZIP照合PASS | 各PCKの31画像ピクセルSHAと日次/保存往復を確認。native_export.json / web_export.json |
| Linux exe / Windows exe | headless起動PASS / 未検証 | Linuxは3フレーム起動。描画とWindows実起動の検収ではない |
| ソースZIP | 最終梱包記録を参照 | source_archive.jsonをサイズ・SHA・全エントリー照合の正とする |
| ブラウザ・永続保存・実機・性能 | 未検証 | 105,079,922 bytesのWeb生成物。50MB目標への圧縮/分割は未実施 |
| 表情差分・他背景・CG・BGM/SE | 未制作 | 基本立ち絵30＋体育館に含めない |
| 年度末ホームの旧「残り21人」説明 | 範囲外の既存残件 | home_screen.gd:12。指定小見出しとは別箇所、今回は未変更 |
| コミット・正式RC・最終FR/AC検収 | Muse / 最終ラン | Codexはコミット・公開・push・課金をしていない |

自動検査と実描画を分離して `reports/checks_in_progress.json` に再開情報を残した。全変更・保持証拠・書出しの詳細は `reports/run8_delivery.md`。
