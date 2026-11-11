# 第1ランの作業台帳（最終）

全ファイルの担当・共有API変更・最終統合: Codex。委任・並行編集・マージ待ちなし。通常の可逆な判断は依頼の範囲で実施した。

| 作業 | 状態 | 変更範囲・証拠 | 完了条件・残り |
|---|---|---|---|
| M0入力・環境 | 完了 / PASS | tools/probe_environment.py、reports/environment*.json、docs/ENVIRONMENT.md | 指定数・IDの一致、実行可能/不可を明記 |
| 正データ変換 | 完了 / PASS | data/runtime_rules.json、tools/sync_data.py、game/content/master/ | 原データを保持、生成物ハッシュ一致 |
| 状態・日次・成長 | 完了 / PASS | game/src/domain/ | 独立入力・二重防止・小数成長・個別重点/休養/7日予約 |
| 自動試合・声援 | 完了 / PASS | domain/seeded_rng・match_simulator・match_rules・cheer_resolver | 得点間CP、デュース、3先取、同入力の再現 |
| コマンド統合 | 完了 / PASS | game/src/application/game_session.gd | revision・日付・ID、失敗原状維持、7日合法進行 |
| 記録分離 | M1記録API完了 / PASS | domain/result_ledger.gd | T/P独立、出場区分、マネ競技拒否。全24成果評価はM2以降 |
| 保存・読込み | M1ローカル処理完了 / PASS | game/src/infrastructure/ | 全状態・乱数往復、2MB、版/ID/型/範囲、前世代・破損保持 |
| 日本語UI・仮素材 | 実装済 / 構造PASS、実描画BLOCKED | game/src/ui/、assets/、tests/ui_runner.gd | 91状態・437 assertions。実画面の目視証拠待ち |
| フォント・権利台帳 | 実装・字形検査完了 | tools/build_font.py、game/assets/fonts/、ASSET_MANIFEST.json | 欠字0・再生成一致、実表示未検証 |
| ロジック試験 | 完了 / PASS | game/tests/test_runner.gd、reports/m1_tests.* | 10分類・1,884 assertions、0失敗 |
| import・Web出力 | 完了 / PASS | tools/run_checks.py、tools/export_web.py、reports/ | 本体4.7.2、単一スレッド、exit 0、配布ZIP |
| ブラウザ・実機・実描画 | BLOCKED | reports/browser_probe.json、native_render_initial.log | ポリシー/HTTP/X11の環境制限。未実施をPASSにしない |
| 最終台帳・対応表・納品 | 完了 | docs/STATE・TASKS・TRACEABILITY・DECISIONS、reports/verification_summary.md、release/ | FR35/AC39維持、実装/検証/未検証/未制作を分離 |
| ソース配布候補 | 完了 / PASS | release/table-tennis-m1-source.zip、reports/source_archive.json | ゲーム・データ・試験・素材72ファイルが最終試験版とSHA一致、ZIP整合確認 |
| ローカルgit commit | BLOCKED | reports/git_commit.log | .gitが読み取り専用。書込み可能な通常シェルでadd/commitが必要。pushなし |
| M1総合ゲート | 保留 | docs/STATE.md | 計算条件PASS、動作画面の証拠取得後に再判定 |
| M2以降 | 今回範囲外・未着手 | シナリオ、イベント、公式大会、24成果判定、奥義、年間、完成素材 | M1総合ゲートPASSが依存条件 |
