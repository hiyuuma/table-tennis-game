# 第1ランの検証結果

2026-11-11、Godot `4.7.2.stable.official.ed1daf0bf`。M0 PASS、M1の計算ゲートPASS。実描画証拠が環境制約で取得できず、M1総合は保留。原要件の完成版全39ACを合格とはしていない。

| 実行 | 結果 | 証拠 |
|---|---|---|
| `python3 tools/validate_inputs.py` | passed / exit 0。人物30・対象24・学校6・関係53・ルート48・技能24・成果基準24・FR35・AC39 | input_validation.json、input_validation_run.log |
| `python3 tools/sync_data.py --check` | PASS。data正本と生成12 JSONの一致 | data_sync_check.log |
| Godot `--headless --path game --editor --import` | exit 0、最終GDScriptコンパイルエラー0。TCP補助サービスの環境エラーあり | godot_import.log |
| Godot `--headless --path game --script res://tests/test_runner.gd` | PASS、10分類、1,884 assertions、失敗0 | m1_tests.log、m1_tests.json |
| Godot `--headless --path game --script res://tests/ui_runner.gd` | PASS、91状態、437 assertions、失敗0 | ui_tests.log、ui_tests.json |
| `python3 tools/export_web.py` | PASS、exit 0、単一スレッドWeb・ZIP生成 | web_export.log、web_export.json |
| フォント・色の検査 | 要求1,161字の欠落0、再生成2回で一致、色8組の比率4.5以上 | font_check.json、font_reproducibility.log、contrast_check.json |
| `node tools/probe_browser.mjs` | BLOCKED、WebGL domain policy不足でブラウザexit 13 | browser_probe.json |
| HTTP/ネイティブ画面 | BLOCKED、loopback bind不可・X11接続不可 | environment.json、native_render_initial.log |
| ローカルコミット | BLOCKED、git add exit 128、.git読み取り専用 | git_commit.log |

自動試験の一括再実行は `python3 tools/run_checks.py`。各実コマンド・開始時刻・終了コード・ソースSHA256は `checks.json` に記録した。初回失敗ログは履歴として残し、最終結果と混同しない。

## ロジック証拠の範囲

独立入力・1日1回適用・再送拒否、成長の小数精度、疲労/休養/個別重点/予約、10対10と2ゲーム対2ゲーム、CP不足/対象/間隔/期限/上限/timeout、完全状態の保存復帰、破損元と前世代の保持、48系統の構造、T/P独立と参加状態、7日合法操作を実行した。

決定性の代表seedは4351。通常相当1件・高速相当4件・一括100件のコマンド処理と17得点後のJSON復帰で、同一の全状態ハッシュ `890fd96092a26bd92b1d899b262fc0fcb53551ba737eb543276e4f4f3618adfb` を得た。ブラウザFPSを変えた実測ではない。追加12seedを検査した。

`m1_tests.json`には日次前後の状態、得点ログと乱数前後、比較ハッシュ、7日分のコマンド経路・最終状態がある。夏のT/P試験は合成した根拠をAPIへ入力した条件検査で、年間行動からの到達ではない。全24目標の判定器は未実装。48系統は参照/連絡経路の検査で、シナリオ完走は0系統。

## UIと環境の限界

UIはSubViewport内のControlを作成し、配置・サイズ・文字寸法・横あふれを測定した。360×800、390×844、430×932、1280×720、844×390、標準/拡大文字に対して主要画面を検査した。`viewport.push_input`への合成ポインターで選択・スクロール・声援を含む7日を進めた。

これは実画面をレンダリングした証拠でも、スマートフォン実機の検証でもない。スクリーンショットは0枚。UIスキルの汎用スキャナーはGDScriptに対応せず0ファイルであり、合格証拠に含めない。

WebのHTTP起動、保存の永続性、実機のセーフエリア/キーボード、通信断、FPS・応答時間、文字・図形の目視、音の試聴は未実施。音源と正式人物素材は未制作。ブラウザポリシーやGit制限は変更・迂回していない。

納品物の版は `web_export.json` と `source_archive.json` に記録する。ソースZIPでは全ゲーム・データ・試験・素材がテスト済みSHA256と一致することとZIP整合性を確認する。ローカルcommitは別の未完作業として残す。
