# RC3 実装発注書（Codex 向け）

あなたは Godot 4.7.2 製の高校女子卓球部育成 ADV（`~/workspace/table-tennis-game/`、ゲーム本体は `game/`）の実装担当です。RC3 として、素材とシナリオを変えずに、ADV 画面と共通 UI の演出とプレイフィールをギャルゲー水準へ引き上げてください。

## 必読

- `reports/rc3/DESIGN_RC3.md`（設計＋末尾の「レビュー反映」拘束条件が正本）
- `AGENTS.md`（プロジェクトの house rules）
- 対象コード：`game/src/ui/main.gd`、`game/src/ui/story_screen.gd`、`game/src/ui/ui_theme.gd`、`game/src/ui/front_screen.gd`、`game/src/ui/audio_director.gd`（参照のみ）

## 実装内容（設計の項番号に対応）

1. クリック送り拡張：`StoryReading` の `mouse_filter` を PASS にし、メッセージウィンドウ上のクリックが stage の既存 `gui_input` へ届くようにする。`StoryTools` は変更しない。`advance_story` に 150ms の入力ガードを追加。
2. ▼プロンプト：まず `grep` で QA・テストが `controls[].text` や「次へ ▼」の文言を参照していないか確認する。参照が無ければボタンの文言を「次へ」にし、本文末尾付近（AdvanceEvent ボタンと重ならない位置）に点滅 ▼ ラベル（`mouse_filter=IGNORE`、tween はノード自身に束縛し `set_loops()`、文字送り中は非表示、reduced_motion では静止）を置く。参照があれば文言は変えず、この項はボタンの ▼ をそのまま使う形（独立 ▼ なし）にして、その旨を最終報告に書く。
3. オート再生：待機時間を一律 1.25 秒から「全文表示完了後 0.9 ＋ 0.045 × `dialogue.text.length()` 秒（下限 1.0・上限 6.0）」へ。スキップ時の 0.08 秒は維持。
4. タイトルカード：イベントの `title` を使う。拘束条件 2 のとおり（app 直下・IGNORE・`title_card_shown` 保持・表示条件・自動破棄）。
5. 場面フェード：拘束条件 1 の片側フェード（app 直下の黒 ColorRect、遷移直後 alpha 1.0 → 0.25 秒で 0、フックは page_changed と story_event_id 変化、tween は変数保持＋kill）。
6. シェイク：拘束条件 3 のとおり。(a) CG 表示時は `story_background` の offset、(b) 試合の奥義カットイン時は `scroll` の offset ±4〜6px。offset の復帰を必ず入れる。
7. 話者強調：拘束条件 6 のとおり（`self_modulate`、起点は story_cast の旧 bright、同値なら tween なし）。明度は非話者 0.78 を目安に既存値と調整してよい。
8. 選択肢の出現：フェード＋スタッガー（0.05 秒間隔）。出現中もクリック可能に保ち、画面ごとに 1 回だけ再生。
9. 質感：拘束条件 9 のとおり（メッセージウィンドウのアルファ 0.93 以上、`UI.box` の既定は不変、ボタン専用バリアントで角丸と hover／pressed の分離、primary にも適用、「浮き」は影と expand で表現）。
10. タイトル画面：パネルにフェード（アンカー配置で可能な場合のみ上昇も）。既存の花びら・背景フェード・ボタンのスタッガーは維持。

## 禁止事項

- シナリオデータ（`game/data/` 配下の JSON）と素材ファイルの変更。
- ゲームバランス・状態機械の意味変更。ボタン名（AdvanceEvent、Choice_*、TitleNew 等）の変更。
- `content` 配下への app 寿命のオーバーレイ配置、コンテナ配下ノードの `position` tween。
- 新規の tween 生成パターン（拘束条件 10 の 2 種以外）。

## 検証（実装後に自分で実行し、結果を報告すること）

- 既存スイートを演出 ON（reduced_motion=false）のまま実行：`~/.local/bin/godot --headless --path game --script res://tests/run_all.gd`（存在しない場合は tests 配下の各ランナーを個別に）。全 PASS を確認。
- 到達検証：`~/.local/bin/godot --headless --path game --script res://tests/run16_5_runner.gd`（48 系統、末尾「RUN16.5 PASS failures=0」）。
- ネイティブ起動でスクリプトエラーが無いこと。
- 実描画キャプチャ：1920×1080 と 390×844 でタイトル／会話（タイトルカード表示直後と終了後）／選択肢／ホームを撮り、`reports/rc3/captures/` へ保存。フェード・カードの終了を待ってから撮ること。

## 進め方

- 項ごとに小さく実装し、**節目ごとに git commit** する（VM が落ちても作業が残るように）。コミットメッセージは日本語で内容が分かるように。
- 判断に迷う仕様は、設計の拘束条件を優先し、それでも決まらなければ実装を止めずに最終報告へ「判断事項」として書く。
- 最終報告（標準出力の最後）：実装した項の一覧、検証結果（PASS/FAIL と件数）、キャプチャのパス、判断事項、未完があればその理由。
- 全ての実装と検証が終わったら、最後に空ファイル `reports/rc3/rc3_done.flag` を作ってから終了する（watchdog への完了合図）。未完のままでは作らない。
