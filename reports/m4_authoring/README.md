# 第4ランの初稿作成記録

builder.pyは既存M2のイベント構造を再利用する執筆補助。各人物のスクリプトは初稿を保存したもので、推敲後の再生成用ではない。再実行すると最終稿を上書きするため実行しない。

提出する原稿の正本は `game/content/story/Cxx.json`。推敲前原文・CLI差分・採否・最終稿ハッシュは `reports/story_review/`。ゲーム実行と通常のビルドはこのフォルダーを参照しない。

`finalize_reports.py` は検査15段階とWeb出力の成功を読み、最終STATE・作業台帳・要件対応・検証要約を更新する補助。本文は生成しない。検査・Web出力の後、ソースZIPの梱包前に実行する。再開用の実ログとソース確認は `reports/m4_resume/`、段階のチェックポイントは `reports/checks_in_progress.json` に保存する。
