# Codex Run 11 再開プロンプト（中断からの復旧・1回限り）

あなたは卓球部育成ADV「RC2化」Run 11（縦切り試作）の主実装担当です。前回の Codex セッションはランタイム側の SIGTERM で中断されました。作業ツリーには前回の未コミット作業が残っています。**最初から作り直さず**、残作業だけを完了させてください。コミット・push・公開は禁止。

## 前回セッションの到達点（司令塔が実地確認済み）

- 実装の大部分は完了し、作業ツリーに残っている（新規 data 4ファイル、youth_service、outing_sheet、save_migration、season.json、C05 の新イベント、検証器・テスト群、UI改修）。
- Web／Linux の書出しまで到達した記録がある（`reports/rc2/run11_builds.json`、`run11_web_export.log`、`run11_linux_boot.log`、`run11_web_pck_boot.log`）。ただし**その後のソース変更があれば書出しは古い**ので、最終ソースで必要なら再書出しし、古いままなら「最終ソースと不一致」と納品報告に明記する。
- yomiyasu 推敲は実行済み（`reports/rc2/story_review/C05_rc2/`、verify 記録あり）。
- 未完・未確認として残っているもの：
  1. `reports/rc2/run11_checks.log` の最終記録で `youth_tests` が **FAIL exit=124（タイムアウト）**。前回は m3_text_binding の FAIL 修正（daily_resolver の上限参照の修正と extract_m3_text の再実行）も途中だった。**最終ソースで `python3 tools/run_checks.py` を継承なしで再実行**し、全段階の結果を確定させる。タイムアウトが再現する場合は原因（テスト側の無限ループ／待機／上限時間）を特定してテスト側を直し、ゲーム本体の仕様は変えない。直せなければ FAIL のまま理由を報告する（PASS と偽らない）。
  2. 実描画キャプチャが未取得（`reports/rc2/captures/` には preparation と xvfb ログのみで PNG が0枚）。`reports/rc2/run11_xvfb.log` を確認し、`tools/capture_rc2_proto.py` と RC1 の capture 方式（Xvfb）で再試行する。対象状態は元プロンプト（`reports/rc2/codex-run11-prompt.md`）の表の通り（390×844：ADV 6表情・ホーム・計画おでかけシート・おでかけ結果・LOVER_02・セーブ画面、1280×720：ADV SHY・ホーム・計画・LOVER_02・おでかけシート）。環境的に撮影できない場合は、無理に PASS とせず、手順と状態一覧を `reports/rc2/run11_visual_handoff.md`（既存があれば更新）に残し、納品報告で「実描画は司令塔へ引き継ぎ」と明記する。
  3. 納品報告 `reports/rc2/run11_delivery.md` が未作成。元プロンプトの「納品時に必ず残すもの」の全項目（変更ファイル一覧、run_checks 全段階結果、新規イベント一覧と content_status、youth_bot 到達結果の要約、移行検証の結果、実セーブの特定結果、キャプチャのパスと枚数または引き継ぎ、未完・未検証・未制作の一覧、(h) との食い違い）を書く。
  4. `docs/RC2_LEDGER.md` の Run 11 行が未更新（「完了（検収待ち）」へ。ただし run_checks に FAIL が残る場合はその旨を状態に併記する）。`docs/STATE.md` への Run 11 節目の追記も確認し、不足していれば追記する。`reports/rc2/run11_progress.md` に再開と完了の記録を残す。

## 進め方

- まず `git status` と前回ログ（`reports/rc2/codex-run11.log` の末尾、`run11_checks.log`）で現状を把握してから手を動かす。前回完了した実装・素材・推敲をやり直さない。
- 仕様の正本は `docs/DESIGN_V2.md` (h)、元プロンプトは `reports/rc2/codex-run11-prompt.md`。迷ったらそちらを参照。
- 確定数（人物30・対象24・48系統・53関係・奥義24）と既存513イベントの本文・到達可能性を壊さない。
- 終了時は、実装済み／試作稿／未検証／未制作を分けて報告する。試作の本文を完成と数えない。
