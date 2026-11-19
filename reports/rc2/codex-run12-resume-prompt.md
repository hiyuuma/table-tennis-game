# Run 12 継続発注書（Codex）: 最終スイート完走と納品報告の確定

## 状況（司令塔チェックバック 2026-11-19 13:37 JST の実測）

- Run 12 の実装は完了しコミット済み（実装ソース `b345c83`、最後のコミット `f149dd1`「Run 12: record all 1,835 M3 assertions passing」13:07 JST）。`reports/rc2/run12_delivery.md` も作成済みだが、その「通し検査」節は執筆時点の途中結果（16 PASS／youth_tests 実行中）であり未確定。
- その後も最終スイート `python3 tools/run_checks.py` は継続し、`reports/checks_in_progress.json`（timestamp 2026-11-19T04:24:35Z）時点で **20/29段階 PASS・0 FAIL**、`current_stage` は `m4_tests` だった。
- 2026-11-19 13:24 JST に VM ランタイムが再起動し、Codex セッションとスイートは `m4_tests` 開始直後に終了した（システムブート 04:24 UTC とチェックポイント最終更新が一致。以後プロセスなし）。
- ソース（game／data／tools／docs）はチェックポイント以降クリーン（git status で変更なし）。作業ツリーの変更はすべて reports/ 配下のスイート出力のみ（99件）。チェックポイントの source_files と現行ソースは一致するはずであり、`--resume` で完走済み20段階を再実行せず引き継げる前提。

## 作業指示

1. 最初に `reports/checks_in_progress.json` を読み、完走済み20段階と `current_stage: m4_tests` を確認すること。残り9段階は `m4_tests`、`m4_evidence`、`m4_capture_preparation`、`m4_2_capture_preparation`、`m4_3_capture_preparation`、`m4_4_capture_preparation`、`m3_capture_preparation`、`art_capture_preparation`、`rc_capture_preparation`。
2. `python3 tools/run_checks.py --resume` を実行し、完走済み20段階は再実行せず（preserved completed evidence として引き継ぎ）、残り9段階のみを実行して全29段階を完走させること。完了済み段階を最初からやり直さないこと。
   - `--resume` がソース不一致で SystemExit した場合は、チェックポイントの source_files と現行ソースの差分を特定し、その内容と判断を納品報告の追記に記録すること。差分がスイート証拠に影響しない範囲（reports 配下やチェック用ヘルパーのみ等）と根拠をもって判断できる場合に限り先へ進め、判断できない場合は無理に全量再実行へ切り替えず、状況を報告して止まること。
   - `m4_tests` は長時間段階（run_checks 側タイムアウト 10800 秒、内部 `--resume` 引き継ぎあり）。節目ごとに状況を確認できるよう、実行ログを残すこと。
3. スイート完走後、`reports/checks.json` の最終結果（29段階の PASS／FAIL 内訳）を確認し、`reports/rc2/run12_delivery.md` の「通し検査」節を途中結果から最終結果へ書き換えること（FAIL が残る場合は理由と切り分けを正直に書く。実行していない検証を PASS と書かない）。
4. 作業の節目ごとに git commit すること（最低限: スイート完走時点、納品報告確定時点）。スイート出力である reports/ 配下の変更は証拠としてコミットに含めてよい。`reports/rc2/run12_codex*.log` はコミットしなくてよい。
5. プロジェクト AGENTS.md の規則どおり、セッション終了時に STATE.md、TASKS.md、TRACEABILITY.md、DECISIONS.md を必要に応じて更新すること。
6. 新規支出・契約・公開・素材の新規生成は行わない。実装ソースの変更は原則不要（スイートが新たな実装欠陥を示した場合のみ、切り分け記録つきで最小修正可。その場合はソース変更によりチェックポイント引き継ぎが崩れる点に注意し、影響段階のみ再実行すること）。

## 追記（2回目の中断・2026-11-19 15:23 JST 司令塔確認）

- 1回目の再開セッション（13:41 JST開始）は `--resume` が正常に機能し、完走済み20段階は「preserved completed evidence」として再実行されなかった。その後 `m4_tests` を約1時間35分実行し、`reports/m4_resume/` に route 証跡（RT18_R まで、15:15 JST生成）を作ったが、15:22 JST のVMランタイム再起動（ブート06:22 UTC）で再び終了した。新たなコミットはまだない。
- 本セッションは2回目の継続である。引き続き `python3 tools/run_checks.py --resume` を使い、20段階を引き継ぎ、`m4_tests` は内部の route 証跡（m4_resume）を活かして再開すること。完了済み段階・完了済み route を最初からやり直さないこと。
- m4_tests は長時間段階である。再起動で再び切れる前提で、m4_tests の完走が見えた時点でまず1コミットし、その後残りの capture_preparation 系を実行し、最後に納品報告を確定してコミットすること（節目コミットを前回より細かく）。
