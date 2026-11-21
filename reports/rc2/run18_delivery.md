# 卓球部育成ADV RC2 Run 18 納品報告

本編のソース版は `2335b06`（CG01・CG05の差し替えを含む）、コンテンツ版は `f216edf53b795a00533cb0b63e456712752d8e54bf9650627f54ea8e1f9bc654`。Run 18 のゲーム変更は共通CGの表示と回想への接続。原稿と進行マスターの差分はなく、773イベントを維持した。 [静的検査の証跡](run18_verification/)

## 共通CG

| CG | 接続先 | 選定理由 |
|---|---|---|
| `CG_COMMON_02` 合宿の夕食 | `EV_SEASON_05` 冒頭 | 夏休み前に部員が集まり、飲み物を囲んで休養を話す打ち上げが、現行本文で最も近い場面。絵は合宿の食事風景で、本文の会場は体育館入口。 |
| `CG_COMMON_05` 全国での集合写真 | `EV_SEASON_06` 2行目、T2／T3の周回 | 全国大会の直後に部員が再集合し、試合の振り返りに触れる場面。大会の写真を回顧として挿入し、全国出場時に限って表示する。 |

場面の閲覧履歴でCGが解放される。全国の集合写真は回想に保存されたTを使う。全国出場を示す記録がない周回では、夏祭りのCGだけを表示する。イベント未読と既読、T未判定・T0〜T3、現在のTと回想のTが異なる場合を素材ランナーで検査した。1,741項目 PASS。 [素材・回想ログ](run18_verification/art_runner_replay.log)

## CG01／CG05 候補

- CG01は体育館での就任挨拶を維持。候補は人物と背景の輪郭が明瞭で、制服の影がフラットになった。左が既存版、右が候補。 [実画面比較](run18_verification/CG01_comparison.png)
- CG05は新体制で書類を渡す構図を維持。候補は腕と書類の境界が読みやすく、色と影の処理が立ち絵に近い。左が既存版、右が候補。 [実画面比較](run18_verification/CG05_comparison.png)

組み込み画像生成で制作した候補2点は検収フォルダーへ格納した。司令塔検収（2026-11-22）で候補2点を採用し、CG01・CG05を新テイスト版へ差し替えた。構図は同一で、輪郭と影の処理が新テイストの立ち絵にそろった。差し替え後に素材ランナー1,741項目を再実行しPASS、Windows版も再梱包した。旧版はGit履歴に保持する。 [CG01候補](run18_verification/CG01_anime_candidate.png)・[CG05候補](run18_verification/CG05_anime_candidate.png)・[差し替え後の素材検査](run18_verification/art_runner_final.log)

## 到達と保存

固定シード20261111で、C02〜C25の各恋愛・友情を通常コマンドで通年実行した。全48系統で期間イベントの到達、成功終章の読了と年度完了、終端状態の保存形式への変換と読み戻しを確認。各系統のコマンド数は1,852〜2,022。中断前の6ログは開始行のみで、新規実行の集計には入れていない。 [48系統の一覧と個別ログ名](run18_verification/annual_routes.json)

追加の通常操作ポリシーでは、汐風・夕凪がともに全国大会へ進めず、C14も県個人戦で2–3で敗退した。T0／P0から友情の成功終章 `EN_C14_F_SUCCESS_T0_P0` に到達し、実ファイルの保存・復元を含む31項目がPASS。 [全国不出場ログ](run18_verification/results_both_absent.log) C06の恋愛はT2／P2で成功終章へ到達。汐風の全国団体出場と、C06の県個人戦1勝以上かつベスト16以上の分岐を確認した。 [全国出場・個人目標達成ログ](run18_verification/annual_C06.log)

Web書き出しは完了。ローカルHTTP上で Chromium 158 がWASM・PCKを取得してWebGL 2.0の初期化まで進んだ。最終ビルドは180秒待っても画面が空白で、操作可能なホームに到達しなかった。描画はこの環境でFAIL、保存の永続性はBLOCKED。 [Web書き出し](run18_verification/web_export_final.log)・[HTTP](run18_verification/browser_http_final.log)・[Chromium](run18_verification/browser_save_final.log)・[停止画面](run18_verification/web_startup_timeout.png)

## 文章推敲

設計書を抽出し、yomiyasu の小説モード `--doc-type essay` で lint、指摘ごとの採否、最終稿の再 lint と verify を記録した。最終稿は error 0、warn 20、info 7。「版」は結末の最後に使う終止版の指定を示すため残した。Run 15 のC15の「ます」連続は結衣の話し方として維持した。 [採否と理由](run18_verification/yomiyasu_decisions.md)・[再lint](run18_verification/design.final.log)・[C15再確認](run18_verification/run15_c15_recheck.log)

```text
yomiyasu-check: executed via=verify run=20261121T163736Z-b96f8198 attempt=1 final=sha256:75e48789d337 mode=rewrite doc_type=essay checks=lint,diff meaning_risk=0 replay=skipped
```

## 実描画と静的検査

- Linux／Xvfb／llvmpipe で1920×1080・1280×720・390×844を確認。指定11画面、大会と練習、共通CGと比較候補を含む59枚。1920×1080の12枚は中断前のPASS記録と画像を引き継いだ。11画面を3サイズで目視し、ADV の1人／3人表示と3人の演出簡略時に、立ち絵の矩形が画面内に収まった。 [中断前ログ](run18_verification/capture.log)・[再開ログ](run18_verification/capture_resume.log)・[矩形とSHA](run18_verification/rendering.json)・[ルート・保存画面](run18_verification/design_screens.json)
- Dummy 音声ドライバーで起動し、音源ストリームがなくても各画面を描画できた。BGM・SEは後回しで未収録。聴取、ループ、音量、実機の音声挙動は未検証。
- `validate_story` は773件・エラー0。 `validate_youth` と `sync_data --check`（21ファイル）もPASS。完了済み証跡を使用し、`reports/checks.json` は据え置いた。 [story](run18_verification/validate_story.log)・[youth](run18_verification/validate_youth.log)・[sync](run18_verification/sync_data.log)

## Windows x86_64

- 成果物は `release/table-tennis-rc2-windows.zip`（1,233,784,006 bytes）。`unzip -t` は全6ファイルPASS。
- SHA-256 `2ab0f8ee2f7a1a34937974e0fcbd6e1683a049115bd16c3d8e459526a08f440c`。ZIP本体は作業ツリーの `release/` に配置し、ハッシュをGitで管理する。 [チェックサム](../../release/SHA256SUMS-rc2-windows.txt)・[梱包ログ](run18_verification/windows_package.log)・[配置後のSHA再照合](run18_verification/windows_sha256_check.log)

Godot 4.7.2 stable と同版の Windows x86_64 release テンプレートで書き出した。ZIPには実行ファイル、PCK、起動と操作・保存の説明、フォントライセンス、既存・v2素材台帳を収録。Windows実機での起動は未検証。 [環境](../../docs/ENVIRONMENT.md)・[書き出し](run18_verification/windows_export_final.log)

## FR／AC v2 と残件

| 項目 | RC2の対応と検収範囲 |
|---|---|
| FR36〜38／AC40〜42 | カレンダー、休日のおでかけ、関係の成立窓を実装。青春マスターの検査と通年ランナーの窓・遠方のおでかけを確認。 [Run 16.5](run16_5_delivery.md) |
| FR39／AC43、FR18〜20／AC18〜20 | 恋愛・友情の期間イベントと成功終章の通常経路を検収。期間イベントを読まない全経路と全選択肢の組み合わせは未検証。 |
| FR40／AC44 | 制服表情の解決と切り抜きはRun 17で確認済み。全衣装での表情差分制作と、全表情の390×844での個別目視は未完。 [Run 17](run17_delivery.md) |
| FR41／AC45 | 既存背景と共通CGを統合し、今回の2点を表示・解放した。追加サンプルの夕方ラリーと澪の全国決勝の2点は対応場面・条件が揃わず割り当て保留。 |
| FR42／AC46、FR35／AC35 | 音の設定・場面指定を実装済み。BGM・SEの収録と実音検収は後工程。 |
| FR43／AC47、FR31／AC31／AC36 | 11画面を3サイズで実描画。実機タッチ、全操作領域の44相当、本文16相当、コントラストの全件測定、および今回の司令塔目視は未検証。 |
| FR44／AC48、FR28〜29／AC28〜29 | schema 4の本編保存とRC1からの移行を実装。移行はRun 11で実セーブ42件・合成6件を検査し、Run 18では通常経路の保存検証を実行。 [Run 11](run11_delivery.md) |
| FR45／AC49、FR30／AC30 | 回想、CG、人物、音楽タブを実装し、CGの未読ロックを検査。現行プロフィール形式はschema 1で、設計草案のschema 2移行は未実装。音楽タブの実音は未収録。 |
| FR46／AC50 | 恋愛・友情と競技処理の分離は従来の個別検証を引き継ぐ。今回の経路実行で全状態の差し替え同一性を再検証する工程は未実施。 |
| FR47／AC51、FR34／AC34 | 素材台帳を同梱。旧台帳に権利確認保留があり、v2全点の `rights_status` 完備およびSuno利用条件の確認は未完。 |
| AC52 | Windows ZIPを用意しSHA-256を記録。等身原画と透過版・表情差分を保持したため、設計時の容量目標を超過した。 |
| FR25／AC25、AC37〜39 | 全T/P枠の実到達・不可分類、基準機での性能測定、通信断・永続オフラインは未検証。Webパック単体で約1.2 GBあり、初期取得50 MBの目標を超過した。 |

実機タッチは利用者側の確認範囲。公衆公開は行っていない。

## 再現

```sh
godot --headless --path game --script res://tests/run16_5_runner.gd -- C02
godot --headless --path game --script res://tests/run18_results.gd -- --pattern=both_absent
godot --headless --path game --script res://tests/run17_art_runner.gd
xvfb-run -a godot --path game --audio-driver Dummy --script res://tests/capture_run18.gd -- --resume
xvfb-run -a godot --path game --audio-driver Dummy --script res://tests/capture_run18.gd -- --design-screens
godot --headless --path game --export-release 'Windows Desktop' "$PWD/build/rc2/run18/final/windows/table-tennis.exe"
godot --headless --path game --export-release Web "$PWD/build/rc2/run18/final/web/index.html"
(cd release && sha256sum -c SHA256SUMS-rc2-windows.txt)
```

## 実施経緯

初回セッションはVMのランタイム入れ替わりで終了し、自動復旧の番人（muse-watchdog）が継続セッションを再投入した。再投入後のセッションは到達検証40系統まで進んだ後、ネットワーク再接続ループに入り実作業が止まったため、司令塔がセッションを停止し、残り8系統（C22〜C25の恋愛・友情）の検証、CG01・CG05の採用判断と差し替え、Windows版の再梱包を直接実施して完走させた。検証方法と合格形式は他の系統と同一。
