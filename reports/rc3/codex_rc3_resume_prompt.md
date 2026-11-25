# RC3 実装・継続発注書（Codex 向け、watchdog 再投入用）

あなたは Godot 4.7.2 製 ADV（`~/workspace/table-tennis-game/`）の RC3 実装の継続担当です。前のセッションが VM 再起動などで中断されました。

1. まず `git log --oneline -15` と `git status` で、どこまで実装・コミット済みかを確認する。
2. 発注書 `reports/rc3/codex_rc3_prompt.md` と設計 `reports/rc3/DESIGN_RC3.md`（末尾のレビュー反映が拘束条件）を読み直し、未完の項から再開する。済んだ項はやり直さない。
3. 未コミットの変更があれば、内容を確認してから項ごとにコミットする。
4. 全ての項の実装と検証（既存スイート全 PASS、到達検証、実描画キャプチャ）が終わっていたら、最終報告を出して空ファイル `reports/rc3/rc3_done.flag` を作り、すぐ終了する。
5. 終わっていなければ残りを実装し、節目ごとに git commit し、完了時に最終報告＋ `reports/rc3/rc3_done.flag` を作って終了する。
