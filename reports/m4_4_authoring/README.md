# M4-4執筆履歴

Cxx.pyとbuilder.pyは初稿の構造化用。推敲後の完成稿はgame/content/story/Cxx.jsonを正とし、初稿スクリプトを再実行して上書きしない。production.jsonは制作途中版の到達証拠。最終コンテンツ版の全48系統回帰はreports/checks.jsonと各playthroughを参照。

最終検証の初回はrun_final_checks.py。ランタイム再起動後は同一ソースの11段階を保持し、run_resume_checks.pyで既存run_checks.py --resumeを実行した。中断前の証拠はreports/m4_4_checks_restart。progress.pyは読み取り専用の進捗表示であり、最終PASS判定には使わない。実行中の検証を重複起動しない。

全18段階と全48系統の照合がPASSした後の仕上げ手順:

1. `python3 reports/m4_4_authoring/refresh_ledgers.py` で最終版の年度証拠から台帳を再集計する。
2. `python3 reports/m4_4_authoring/check_preservation.py` で原資料・旧本文・runtime・presetsの保持を確認する。
3. `python3 tools/export_web.py` でWeb、実PCKのネイティブ検査、ZIP照合を実行する。
4. `python3 tools/package_source.py` で最初のソース梱包と全エントリー照合を行う。
5. `python3 reports/m4_4_authoring/finalize_docs.py` は完了済み検証と配布物の報告を要求し、STATE/TASKS/TRACEABILITY/DECISIONSを最終化する。
6. `python3 tools/package_source.py` を再実行し、最終台帳を含むZIPを全件照合する。最終のSHAはreports/source_archive.jsonを正とする（同報告自体はZIP外）。

初回実行と再開、保持した段階、実保存から再生したルートは区別して報告する。さらに中断した場合は元証拠を別保存し、実際の再開範囲に合わせてfinalize_docs.pyの記述とガードを更新する。ブラウザと永続保存は未検証、撮影はprepare-only。コミットはMuse担当。

M4全体の検証時間上限の不足を実測で確認し、途中証拠を保全して計画停止した。詳細はreports/m4_4_timeout_change/stop.json。tools/run_checks.pyだけの時間枠・再開口変更をrecord_timeout_compatibility.pyで照合し、run_capacity_resume.pyから--resume-after-timeout-changeを実行。通常42系統は実保存から再生し、完了4件を含む追加不出場年度18件は段階全体で再確認する。重複分を新規到達へ数えない。

二度目のランタイム再起動では11完了段階、42系統の保存再生、不出場5年度の証拠をreports/m4_4_checks_restart_2へ保全した。全ソースSHAの一致を確認し、run_final_resume.pyから--resumeで続行。全年度コマンドの記録は前回保存分とバイト一致し、原稿とゲーム処理の追加変更はない。最終実行記録はreports/m4_4_final_resume_execution.json。途中証拠と再確認を別の到達経路へ重複計上しない。

第7ランの3度目のランタイム再起動: 11完了段階、42系統の保存再生、追加17年度のPASSをreports/m4_4_checks_restart_3へ保存。再起動時の全ソースSHA一致を確認した。完了済みの追加年度を再実行しないため、tools/run_checks.pyに証拠付き再開口を追加し、tools/m4_checkpoint_resume.gdから既存M4検査関数を継承する。game/data/game/testsは全ファイル不変。元18段階の標準コマンド定義と実行・判定関数のAST一致を照合し、--resume-completed-m4でC23友達の残り1年度と全21名の条件検査を実行する。保持した42系統・168保存・17年度の検査を今回の新規assertion数へ加算しない。

最新の起動ラッパーはrun_checkpoint_resume.py、記録はreports/m4_4_checkpoint_resume_execution.json。中断前の17年度と通常42系統は元ファイル・SHAを保持し、年度検査と条件検査の本体は再実装しない。
