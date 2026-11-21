# Run 18 継続発注書（VM入れ替わりで中断したセッションの再開）

対象は卓球部育成ADV「RC2」の Run 18（最終検収・梱包）。作業ディレクトリは `~/workspace/table-tennis-game`。元の発注書 `reports/rc2/codex-run18-prompt.md` の範囲・前提はそのまま有効。

## 状況

- 初回セッションは 2026-11-22 01:37 JST の VM ランタイム入れ替わりで終了した。git コミットは発注書の作成までで、以降の進捗は作業ツリーと `reports/rc2/run18_verification/` に未コミットのまま残っている。
- 残存物の例：`docs/DESIGN_V2.md` の推敲反映、`game/assets/ASSET_MANIFEST_V2.json` の変更、`game/tests/capture_run18.gd`、run18_verification 内の 1920×1080 キャプチャ群、CG候補2点（`CG01_anime_candidate.png`／`CG05_anime_candidate.png`）、`routes_C02.log`／`routes_C14.log`／`routes_C16.log`／`routes_C18.log`／`routes_C20.log`／`routes_C22.log`、`run15_c15_recheck.log`、validate_story／validate_youth／sync_data の各ログ、web_export.log、windows_export.log、yomiyasu_decisions.md、design.final.md 等。

## 再開の手順

1. まず `git status` と run18_verification の中身、`reports/rc2/run18_codex.log` の末尾を確認し、作業1〜5のどこまでが実際に終わっているかを証跡から判定する。終わっている段階はやり直さない。
2. 作業ツリーに残っている Run 18 の進捗を、論理的なまとまりごとにコミットして保全する（再デザイン側の無関係な差分 — `reports/rc2/redesign/` 配下のログ等 — は混ぜない）。
3. 残っている作業だけを元の発注書どおりに実施する。特に確認すること：到達検収が全48系統ぶん揃っているか（routes ログの本数と中身で判定し、不足分だけ追加実行する）、Windows zip が `release/` に作成されハッシュが取れているか、納品報告 `reports/rc2/run18_delivery.md` が未作成なら作成する。
4. 納品報告をコミットした後、最後に空ファイル `reports/rc2/run18_done.flag` を作成してコミットする（自動復旧の番人がこのファイルをもって完了と判定する。それ以前は作らない）。

## 共通（元発注書から再掲）

- 節目ごとの git commit。完了済み段階はやり直さない。
- BGM・SE は後回しで範囲外。`reports/checks.json` 本体は据え置き。
- プロジェクト台帳類（STATE.md／TASKS.md／TRACEABILITY.md／DECISIONS.md）は節目で更新する。
