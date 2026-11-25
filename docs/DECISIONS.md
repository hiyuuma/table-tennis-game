# 第1ランの実装判断

統合責任者: Codex。通常の可逆な判断は利用者の第1ラン指示に従って実行する。

| ID | 採用する判断 | 根拠・範囲 |
|---|---|---|
| RUN1-01 | docs/05のM0・M1を今回のゲート名にする | 原要件第14章の番号と異なる。利用者がdocs/05を指定したため。完成要件は削らない |
| RUN1-02 | Godot 4.7.2、GDScript、Compatibility、単一スレッド | EX技術案と実体の版確認。テンプレートが未完でも本体作業を継続 |
| RUN1-03 | EX01〜12を初期採用。M1で遊べるのは4/1〜4/7 | 年間カレンダー365日と全員の状態を保持するが、年間物語は未制作。翌日4/8を完成年次進行と称さない |
| RUN1-04 | 4/7にC05対C14の練習試合1対戦 | 11点2点差・5ゲーム3先取。公式大会・団体戦・ダブルスは後段。T/Pに練習試合を混入させない |
| RUN1-05 | 主人公行動・夜・練習を独立計画。休日主要2枠 | 土日はデータの曜日で判定。技術指導の効率は恋愛・ルートを参照しない |
| RUN1-06 | 数値は既存balance_defaults、補完値はdata/runtime_rules | 主/補助100%/40%、小数保持、個別重点は重みを再配分。休養の回復量へ強負荷係数を掛けない |
| RUN1-07 | Park-Miller 48271乱数、seed/state/positionを保存 | 31bitでJSON・Webの数値表現に収まる。得点1回に乱数1個。演出は勝敗列を消費しない |
| RUN1-08 | 全更新をID・日付・revisionつきコマンドにする | 再送・連打・復帰時の二重反映を防ぐ。画面からドメインを直接書き換えない |
| RUN1-09 | 絵はGodot図形の体育館・卓球台・選手仮図 | 仮素材を画面・台帳で明示。最終人物絵・音源は未制作。30名の正式絵の代わりに数えない |
| RUN1-10 | 48系統の検査は参照・連絡経路の構造検査 | 本文・年度到達ボットが未実装なので実到達PASSとはしない |
| RUN1-11 | T/P APIは判定済みの根拠を受け取る記録境界とする | M1の対戦は練習のみ。全24目標の判定器はM2以降。合成根拠の試験を実到達とはしない |
| RUN1-12 | 保存は全精度JSON、スキーマ1・ゲーム0.1.0・マスターハッシュ一致を要求 | 型・範囲・参照・2MB上限を検証し、失敗時に正常世代・破損元を残す。現時点で旧版移行は行わない |
| RUN1-13 | 試合の最小トランザクションは1得点、声援選択中は進行を停止する | docs/02の初期得点算式を使用。ラリー図形は確定ログの演出であり、描画時間に勝敗を依存させない |
| RUN1-14 | Noto Sans CJK JPを日本語文言でsubsetし、ClubSansへ改名してOFL同梱 | 外部フォント取得や有料素材は不要。字形包含・再生成一致を確認し、実表示検査とは分ける |
| RUN1-15 | M1総合ゲートは実描画証拠が揃うまで保留する | docs/05の証拠欄は動作画面の目視を要求。headlessのControl矩形検査やWeb出力成功で代替しない |
| RUN1-16 | Webテンプレート導入完了を再確認して実際にexportする | 初回未存在という記録を保存した上で、最終的な4.7.2.stable ZIP実在・整合と書出しexit 0を記録 |
| RUN1-17 | Gitの読み取り専用制約を迂回せず、ソースZIP・ハッシュと再開コマンドを残す | ローカルcommitは依頼済みだがgit addがindex.lock作成でexit 128。権限制約の解除や別Git領域への逃避はしない |
| RUN1-18 | 実描画・ブラウザ保存・実機はBLOCKED/NOT_RUN、完成素材・物語は未制作と明記 | Muse BrowserのWebGLポリシー、loopback bind、X11に実測制限。未実行を成功として報告しない |
| RUN1-19 | 変更していない原要件のverification_statusは資料として保持する | data/feature_traceability.jsonは要件定義。実施結果はdocs/TRACEABILITY.mdとreports/acceptance_results.jsonへ別記する |

今回の補完値は `data/runtime_rules.json` に集約した。元要件・人物・48outline・53関係・24技能・24成果基準・balance_defaultsを削減していない。M1で未実装の要件は対応表へ残し、M2へ先行していない。


## 第2ラン M2の追加判断

全変更の責任者はCodex。既存サービスを継続し、作り直しは行わない。

| ID | 判断 | 根拠・範囲 |
|---|---|---|
| RUN2-01 | C05・C14・C24の3名6系統を通読可能にする | docs/05のM2と今回指示。残り21名42系統は未制作 |
| RUN2-02 | 365日進行、固定大会の自動解決、独立した夕凪育成 | 条件注入を到達証拠にせず、毎日の操作で年度末へ進める最小実装 |
| RUN2-03 | 原稿はgame/content/storyの人物別JSON、台帳はreports/content_ledger | data/routesの入力outlineを改ざんせず、実原稿のreviewed/integratedを別に記録 |
| RUN2-04 | 共通4・絆50・信頼40、5/1〜9/30に1人1系統を選択 | EX03。恋愛への関心、告白、友情約束は独立。EX04の見直し同意は12/31まで |
| RUN2-05 | 32枠の自動トーナメント用にSUP/NPCSCHを追加 | 30名の登場人物と6学校の正本は維持。匿名対戦相手の名前空間を分離。手動オーダー等はM3 |
| RUN2-06 | PはRP05/14の個人順位、RP24の検証・説明から計算 | 汐風団体Tとの代用なし。夏固定の通常評価対象は3名。残り21Pは未判定と表示 |
| RUN2-07 | 所有者・条件・効果をskill_runtimeへ置く | 友情/恋愛/主対象未固定で同性能。C14は学校内日数120の独立習得経路も保持 |
| RUN2-08 | 7/15交流を追加して習得後の桜・楓子の発動機会を確保 | 4/7は習得前、11/15はダブルスで桜のシングルス奥義を使えないため |
| RUN2-09 | schema 2、0.2.0、8 MiB、M1とは別保存先 | 会話・年間状態を追加。旧版を推測移行せず拒否し元を保持 |
| RUN2-10 | 小数だけJSONの$f64タグへIEEE-754の8バイトを保存 | 年度末の成長ログで十進JSON再読込みの1 ULP差を実測。通常数値へ戻して状態検証し、完全一致を保つ。任意Variant復号は禁止 |
| RUN2-11 | 到達ボットとT/P条件比較を別レポートにする | 実プレイは新規Session→通常コマンドと保存復帰のみ。合成順位・職務成果はCONDITION_TEST_ONLY |
| RUN2-12 | 撮影はXvfb/X11の実Viewport、状態準備は同じボット | 描画専用モックなし。サンドボックスのX11接続失敗を迂回せず記録。M1ホーム画像は司令塔の証拠 |
| RUN2-13 | yomiyasuのlint/check/verifyを原稿4ファイルへ実行 | 数字・条件・口調の意味を守って個別に推敲。候補の保持理由と最終ハッシュをreportsへ記録 |
| RUN2-14 | コミット待ちとして納品 | ユーザーが.git読取り専用と確認済み。再試行・権限迂回なし。CODEX_RUN2_PROMPT.mdとrun2.logを保持、push・公開なし |

RUN2-15: Webのinclude_filterにcontent/story/*.jsonを明示。書出したPCKをネイティブで実際に読み、64原稿・通常日次から会話・保存形式を検査する。7段階の本体検証後の変更はexport設定と梱包補助だけであり、ソース梱包でexport_inputsのハッシュとPCK検査を追加照合する。ブラウザ検証とは呼ばない。

## 第3ランの実装判断

- RUN3-01: 今回はシステムを完成させる。M2の64イベント・6系統を維持し、21名42系統の本文はM4へ送る。奥義の通常操作と本文の制作状態は別に記録する。
- RUN3-02: 保存はschema 3 / 0.3.0。旧schema 1・2と異なるコンテンツ版は推測移行せず、元ファイルを保持して拒否する。M3専用の保存先を使う。周回プロフィールは別ファイル・別schemaで保存し、既読本文のハッシュを照合する。
- RUN3-03: 全6校の日次状態と5地域の予選を保持する。汐風と夕凪は兵庫の代表1枠。個人は地域予選上位4枠から全国へ進み、団体の結果と分ける。補助校も地域別のIDを使う。
- RUN3-04: 団体は各回戦前に登録・オーダー・交代を受け付ける。各対戦の打球は既存シミュレーターで自動計算し、3勝後は打ち切る。欠員・活動不能は不戦と記録する。支援奥義は団体1対戦につき合計1回。
- RUN3-05: 3年生は9月1日引退、10月から進路相談、2月から希望の確認、3月1日卒業。進路未定でも年度は完了する。引退後は相談、卒業後は連絡で交流を続ける。進学の合否・医学的な復帰は扱わない。
- RUN3-06: 画面の主な操作は、大会画面の登録と回戦進行、学校画面の進路記録、回想画面の読了本文の閲覧。700px以上では2列に分ける。構造検査と実撮影を分け、撮影は準備まで行う。
- RUN3-07: 得点ログのハッシュにも保存と同じ数値の正規化を使う。保存復帰後のint/float表現差によって、同じ得点列のハッシュが変わる問題を修正した。小数を丸めず、IEEE-754の完全往復を維持する。
- RUN3-08: 奥義の通常操作用の課題と物語のGを分ける。annual_rules.ownersは本文のある3名、evaluation_ownersは全24名。M4で本文を統合してから主要ルートの対象を広げる。
- RUN3-09: 周回プロフィールは読了本文・返答・T/Pを本文ハッシュ別に保持する。既読スキップは同じ本文に限り、選択肢と未読差分で止まる。原稿外の本文・版不一致は拒否する。
- RUN3-10: 文言レビューは元ソースと抽出稿をSHA256で結び付け、M2の文字列一覧を保持する。コミット後やGitを含まないソースZIPでも同じ照合を行えるようにする。
- RUN3-11: 今回のM3自動ゲートと、原計画の全本文・完成素材・実機を含む完成判定を分ける。M3実描画はMuse、21名42系統の本文はM4、素材方向はART_DIRECTIONを引き継ぐ。Webとソースはローカルで梱包し、ZIP内ハッシュも照合する。

## 第4ラン M4-1の実装判断

- RUN4-01: 指定6名をID順に1名ずつ完成。初稿・推敲・統合・通常R/F年度を終えて次へ進む。途中記録はproduction_milestonesへ保持。
- RUN4-02: 人物別JSONを既存契約へ追加し、原プロフィール・outline・relationship_idsを正とする。M2原稿と技能/成果runtimeを変更しない。初稿作成補助は再生成用ではない。
- RUN4-03: student条件で既存year.studentsを読む。状態更新やschemaを増やさず進路・卒業へ接続。高3の成功終章は卒業章読了も必要。
- RUN4-04: 高3の現役共通01〜04・奥義01〜02は8/31まで。以後は相談・進路・卒業・連絡。希望4差分は合否や実現を断言しない。
- RUN4-05: 本文統合順にownersを増やし最終9名、評価は24名。48系統・576名目枠を減らさない。
- RUN4-06: 通常コマンド実到達とCONDITION_TEST_ONLYを分ける。新6名をM3の奥義回帰対象から除外しない。
- RUN4-07: schema 3/0.3.0、プロフィールschema 1と保存先を維持。本文版が違う第3ラン保存は元を保持して拒否。推測移行なし。
- RUN4-08: yomiyasuの原文/最終稿/CLI/採否/verifyをSHAで結ぶ。C06の休日断定を除去して再推敲・R/F再検証。画面202文字列は本文不変、ソース行移動だけ再照合。
- RUN4-09: 利用者指定に従い実描画・ブラウザ・永続保存は実行しない。実到達保存から24状態を準備しMuseへ。M3実描画検収は保持。
- RUN4-10: 再中断後は実ログとユーザー確認済みの11段階を再利用。再開時SHAを過去の実行時ハッシュと称さず出所を記録。テストハーネス変更後のimportを再検査。本体・data・本文は不変。
- RUN4-11: 現版の完走済み経路は実保存から記録コマンドを年度末へ再生して照合。会話保存の既存証拠は元のcontent_versionを保持。報告JSONの小数完全一致とネイティブ保存の完全一致を混同しない。段階/経路のチェックポイントを永続ファイルへ置く。
- RUN4-12: Web/ソースをM4-1名で旧版を残して梱包しハッシュ照合。コミット待ち。公開・push・課金・外部送信・Git書込みなし。


## 第5ラン M4-2 着手

2026-11-12。CodexがC09・C10・C11・C12・C13・C15をID順に1名ずつ本文・統合・通常コマンド到達・推敲まで担当。現時点で新規の完了は0名。旧検収状態はreports/m4_2_start/docs/STATE.mdへ保持。ホーム文言・検査・配布物も担当し、共有APIと統合の責任者はCodex1名。保存schemaと奥義/成果runtimeを維持。撮影は準備のみ、コミット待ち。

第5ラン節目: C09: 21イベント、R/F通常コマンドでday365・成功終章読了、条件検査PASS、yomiyasu採否とSHA照合完了。制作途中版 22f635f5ee31、最終版の全体回帰は別途実施。 完了 1/6名。次はC10。

第5ラン節目: C10: 21イベント、R/F通常コマンドでday365・成功終章読了、条件検査PASS、yomiyasu採否とSHA照合完了。制作途中版 64971c2c6cb5、最終版の全体回帰は別途実施。 完了 2/6名。次はC11。

第5ラン節目: C11: 21イベント、R/F通常コマンドでday365・成功終章読了、条件検査PASS、yomiyasu採否とSHA照合完了。制作途中版 bec763fc2127、最終版の全体回帰は別途実施。 完了 3/6名。次はC12。

第5ラン節目: C12: 21イベント、R/F通常コマンドでday365・成功終章読了、条件検査PASS、yomiyasu採否とSHA照合完了。制作途中版 622ff3616234、最終版の全体回帰は別途実施。 完了 4/6名。次はC13。

第5ラン節目: C13: 21イベント、R/F通常コマンドでday365・成功終章読了、条件検査PASS、yomiyasu採否とSHA照合完了。制作途中版 61c3f4c0c1d5、最終版の全体回帰は別途実施。 完了 5/6名。次はC15。

第5ラン節目: C15: 21イベント、R/F通常コマンドでday365・成功終章読了、条件検査PASS、yomiyasu採否とSHA照合完了。最終版 1e06806f0059 の全体回帰もPASS。両校全国不出場R/Fの追加2年度も成功。 完了 6/6名。次は台帳最終化・Web/ソース梱包。


## 第5ラン M4-2の最終判断

- RUN5-01: C09→C10→C11→C12→C13→C15の順で各人の本文・R/F年度・条件・推敲を完了。途中記録と原稿SHAを保持し、再起動後も完成稿は作り直さない。
- RUN5-02: 原プロフィール・outline・全関係IDを正とする。G・奥義課題・交際・夏T/P・他校所属を既存状態で分離。新保存領域や技能/成果の再実装なし。
- RUN5-03: 統合済みownersを15名へ。検査とPCK期待値は制作数に追従し、48系統・576名目枠を減らさない。
- RUN5-04: ホームの固定人数を中立な文言へ変更。UI存在/旧文言不在を検査し、2サイズで準備。描画・ブラウザは利用者指定どおり実行しない。
- RUN5-05: 通常コマンドの年度と注入条件を別証拠にする。未知/未統合の明示対象は検査開始時に拒否し、空対象の成功を防ぐ。
- RUN5-06: 各稿の初稿・最終稿・採否・CLI・verifyをSHAで結ぶ。制作スクリプトは履歴で、推敲後の原稿へ再実行しない。
- RUN5-07: 最終検査は現版で開始し、撮影準備中の再起動後は同一ソースの14段階を保持して再開。C15の保存読込不一致を検出し、数値比較1行を修正。24終章保存の101項目検査と変更範囲のSHA照合を根拠に、影響しない11段階を保持して残る5段階を再検証し全16段階PASS。C15の4年度は再実行、他22系統は記録済み終章から再生。元の全年度・保存・実行時SHAは修正前証拠として保持する。
- RUN5-08: 旧版を保持してM4-2のWeb/ソースZIPを作成。Windows/Linuxプリセット保持、正式native梱包は最終ラン。全配布ファイルのSHAを照合、コミット待ち。
- RUN5-09: C15の莉緒との実対戦差分に必要なencounter読取条件だけを追加。既存の個別対戦記録を集計し、保存領域や技能・成果評価を作り直さない。両校全国不出場の追加R/Fも通常コマンドで検証する。
- RUN5-10: 勝者の比較は数値型に限定してから0/1と等値比較する。JSON由来のfloatを認め、非数値は例外なく除外。101項目の読込互換と、129項目の型ガード・24終章保存で確認。正常状態の既存年度証拠を保持し、変更と互換性を別のSHA付き報告へ残す。


## 第6ラン M4-3 着手

CodexがC16→C17→C18→C19→C20を1名ずつ本文・統合・R/F年度到達・条件検査・yomiyasu推敲まで担当。新規完了0/5名。共有設定と最終統合もCodex1名、委任なし。旧最終状態とMuse検収はreports/m4_3_start/docs/STATE.mdに保持。保存schema・runtime維持。撮影は準備のみ。コミット待ち。

第6ラン節目: C16: 23イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 25c8423efef1。最終版の全体回帰は別途実施。 完了 1/5名。次はC17。

第6ラン節目: C17: 21イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 c1a4e4a14bfd。最終版の全体回帰は別途実施。 完了 2/5名。次はC18。

第6ラン節目: C18: 21イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 097eb9c2db46。最終版の全体回帰は別途実施。 完了 3/5名。次はC19。

第6ラン節目: C19: 21イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 93cfea5d7543。最終版の全体回帰は別途実施。 完了 4/5名。次はC20。

## 第6ラン M4-3の統合判断

- RUN6-01: C16→C17→C18→C19→C20の順で、各人の本文・統合・R/F通常年度と追加年度・条件・推敲を完了してから次へ進む。制作途中版の実行記録を最終版の検査結果と区別する。
- RUN6-02: C16の現役共通01〜04・奥義01〜02を8月31日までとし、M3の9月1日引退、進路4希望、3月1日卒業へ個別本文を接続する。新しい保存領域を作らない。C17で九葉が登場する前半は共有済み映像についての対話にする。
- RUN6-03: ownersを本文のある20名へ追加。検査とPCK期待値は429イベント、原要件48系統・576名目枠の分母は維持する。残りC21・C22・C23・C25の8系統は未制作。
- RUN6-04: G・奥義課題・交際・T/P・学校を既存状態で分離。skill_runtime/objective_runtimeとゲーム処理を変更しない。story_resolverの数値等値比較・型ガードも保持する。
- RUN6-05: 他校C15の両校団体全国不出場ボットを新5名にも適用。C16の引退後はaway側からも通常のpractice_lineupコマンドで交代する。P2がnational_entryのC18/C20に対応する条件用記録を検査fixtureへ追加し、実到達とは別に扱う。
- RUN6-06: 5稿の初稿と最終稿、yomiyasuの採否・誤字確認・CLI・verifyを保存する。Cxx.pyは初稿の制作履歴で、推敲済み正本へ再実行しない。
- RUN6-07: C17途中の再起動では、中断時のsource_filesと現ツリーの一致を確認し、途中証拠を保存してC17を再実行した。完了済みC16の制作記録は保持。最終回帰には過去コンテンツ版のPASSを代入しない。
- RUN6-08: 撮影は--prepare-onlyに限定し、新10終章×2サイズをMuseへ引き継ぐ。Web/ソースZIPはM4-3の名前で更新し、旧ZIPと実描画証拠を保持。Windows/Linuxの正式梱包、ブラウザ・永続保存の実行は本ランで行わない。

第6ラン節目: C20: 21イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 fb6b1b728ef8。最終版の全体回帰は別途実施。 完了 5/5名。次は全体回帰・撮影準備・配布更新。

- RUN6-09（最終回帰の中断再開）: 中断時ソースと全ファイル一致を確認し、既存の `run_checks.py --resume` を使用する。11段階PASSと同版の23ルート記録を保持。保存からの記録コマンド再生と未完年度を区別し、全年度を再実行したとは報告しない。中断ログ・元チェックポイント・実行時SHAはreports/m4_3_checks_restartへ保存。

- RUN6-10（最終検証）: 17段階PASS。完了済み11段階を保持し、M4の23系統を実保存から記録コマンドで再開、未完11系統を新規年度で実行。34系統・136保存、追加12年度と条件検査を含むM4計32,369項目を確認。M2の6系統と合わせて40系統。新20撮影状態は準備のみ。Webは実PCK検査とZIP内SHA照合PASS、ブラウザと永続保存は未検証。

- RUN6-11（配布確定）: Webとソースの書出し・ZIP内容照合がPASS。ソースは検査時game/data/toolsのSHAに一致し、全1,510エントリーを原本と照合。最終台帳を含めて再梱包し、配布物の最終SHAはweb_export.jsonとsource_archive.jsonを正とする。source_archive.json自体は自己参照を避けてZIP外。.gitは変更せずコミット待ち。

## 第7ラン M4-4 着手

CodexがC21→C22→C23→C25の本文、統合、検証、yomiyasu、reports、台帳、配布更新を担当。共有APIと最終統合もCodex1名。Museが検収・コミット。開始時正本はreports/m4_4_start/docs/STATE.md。現時点はC21制作中、残る3名は未着手。ブラウザ実行・保存永続性は検査せず、撮影はprepare-onlyまで。コミット待ち。

第7ラン節目: C21: 21イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 7e0c13451c30。最終版の全体回帰は別途実施。 完了 1/4名。次はC22。

第7ラン節目: C22: 21イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 476d1121db36。最終版の全体回帰は別途実施。 完了 2/4名。次はC23。

第7ラン節目: C23: 21イベント。R/F通常年度と両校全国不出場R/Fの計4年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 181d23947260。最終版の全体回帰は別途実施。 完了 3/4名。次はC25。

第7ラン節目: C25: 21イベント。R/F通常年度でday365・成功終章読了。条件検査PASS、yomiyasu採否・誤字確認・SHA照合完了。制作途中版 9e74526013d0。最終版の全体回帰は別途実施。 完了 4/4名。次は全体回帰・撮影準備・配布更新。

## 第7ラン M4-4 全体回帰開始

4名の本文・統合・人物別到達検証・推敲を順次完了し、全24名48系統・513イベントを統合した。最終回帰は過去のPASSを再利用せず、python3 tools/run_checks.pyの18段階を新規実行。実行記録はreports/m4_4_checks_execution.json。game/data/toolsをここで固定し、引継ぎ文書は検査後の結果に従って最終化する。

第7ラン最終回帰の再開: 利用者確認済みのランタイム再起動によりM4段階で中断。完了済み11段階（M2の6年度、M3年間3パターン・24奥義を含む）と現ツリーのgame/data/toolsが全ファイルSHA一致した。reports/m4_4_checks_restartへ元記録を保持し、run_checks.py --resumeで続行する。C25の同版2年度は実保存からの記録コマンド再生で照合し、残る40系統を新規年度で実行する。制作・推敲の完了済み4名を作り直さない。

第7ランの検証時間枠調整: 全48系統の通常年度記録が揃った後、不出場年度4件まで完了した時点で、残りの所要時間がM4段階の旧2時間上限を超える見込みとなった。Ctrl-C（実行セッションexit 130）で計画停止し、42系統のルートチェックポイント・4件の不出場証拠・11完了段階をreports/m4_4_timeout_changeへ保全した。変更はtools/run_checks.pyだけで、M4上限を3時間へ拡張し、ソースとログを照合する専用再開口を追加。18段階のコマンド定義と実行・判定関数のAST一致、その他全ソースのSHA一致を確認した。run_checks.py --resume-after-timeout-changeで再開中。通常42系統は実保存から再照合し、不出場年度は既存検証器の段階単位で18件を実行する。4件の再確認を別の到達経路へ加算しない。

第7ランの2度目のランタイム再起動: 時間枠変更後の42系統の保存再生と不出場5年度が完了した時点で中断。完了済み11段階と現ツリーの全SHA一致を確認し、reports/m4_4_checks_restart_2へ元記録を保全した。本文・ゲーム処理・テスト・ドライバーに追加変更をせず、run_checks.py --resumeで未完段階を継続する。通常年度の全コマンド記録は前回保存分とバイト一致。不出場年度の途中証拠も保持し、段階内の再確認を新規到達数へ加算しない。

第7ランの3度目のランタイム再起動: 11完了段階、42系統の保存再生、追加17年度のPASSをreports/m4_4_checks_restart_3へ保存。再起動時の全ソースSHA一致を確認した。完了済みの追加年度を再実行しないため、tools/run_checks.pyに証拠付き再開口を追加し、tools/m4_checkpoint_resume.gdから既存M4検査関数を継承する。game/data/game/testsは全ファイル不変。元18段階の標準コマンド定義と実行・判定関数のAST一致を照合し、--resume-completed-m4でC23友達の残り1年度と全21名の条件検査を実行する。保持した42系統・168保存・17年度の検査を今回の新規assertion数へ加算しない。

## 第7ラン M4-4の最終判断

- RUN7-01: C21→C22→C23→C25を1名ずつ、本文・統合・R/F年度・条件・yomiyasuまで完了した。制作途中版の証拠と原稿SHAはproduction.jsonと各人の固定保存へ残す。
- RUN7-02: ownersをC02〜C25の全24名へ統合。新84イベントで総数513、本文48/48、名目枠576/576。検査の分母を削減せず、未到達T/PはUNRESOLVEDとする。
- RUN7-03: game/src・skill_runtime/objective_runtime・第5ランの数値比較と型ガードを変更しない。G・奥義課題・交際・夏T/P・他校所属は既存状態で分離。保存0.3.0/schema 3・profile 1・保存先を維持し旧本文版は元を保持して拒否。
- RUN7-04: C22/C23では学校の団体出場と本人の個人P、特定相手との実対戦を別に読む。C22のP1全国8強の条件用大会段階も検査用fixtureへ反映。実年度到達と条件注入を混同しない。
- RUN7-05: C25は通常のorganization_work/analysis_workとsupport_ownerを使用し、本人を選手にしない。競技出場区分の代わりに職務6状態を検査。取消・部分実施・振返り前を完成仕事へ数えない。年度後半の物語Gで夏Pを書き換えない。
- RUN7-06: 4稿とも原文、全候補の採否、誤字確認、CLI、verify、最終SHAを保存。初稿スクリプトは完成稿へ再実行しない。yomiyasuの候補件数を品質点数としない。
- RUN7-07: 全18段階PASS。初回中断後の11完了段階と全48系統の年度記録を保持。M4の時間枠をtools/run_checks.pyだけで3時間へ調整し、ソース・標準18コマンド・判定関数ASTを照合した。二度目の再起動後は同一ソースで続行。三度目は42系統の実保存再生・168保存・追加17年度まで完了していたため、元証拠をm4_4_checks_restart_3へ保存した。ドライバーの専用再開口とtools/m4_checkpoint_resume.gdで完成済み記録をハッシュ照合して引き継ぎ、既存検査関数により残りC23友達の1年度と全21名の条件検査を実行。ゲーム・data・既存テストのソースは不変。保持した検査を新規assertion数へ加算しない。全48系統の成功終章本文、年間3パターン・24奥義を結合し、m4_4_all_48_routes.jsonを索引とする。完了実行はm4_4_checkpoint_resume_execution.json。
- RUN7-08: 新8終章×2サイズの16状態はprepare-only。実描画はMuseへ。ブラウザ・永続保存は利用者指定で実行しない。過去の実描画検収は新原稿の証拠へ転用しない。
- RUN7-09: Webの実PCKをネイティブで検査し、ZIP内SHAを生成物と照合。ソースZIPも検査時game/data/toolsと一致し全エントリーを原本照合。最終台帳を含め再梱包する。最終ハッシュはweb_export.json/source_archive.jsonを正とし、後者は自己参照を避けZIP外。コミット待ち。
- RUN7-10: 本文48系統の完成と、素材フェーズ、最終ランのPC最適化・FR/AC全件対応・Windows主成果物のリリース候補梱包を切り分ける。完成素材の制作、正式native梱包は今回行わない。

最終コンテンツ版 `9e74526013d080230ec523673fe95e8c8c2f9e572052bcc27886f67d688ab8d5`、検査ソース `a50304c78316e4b906c50e0dcdabc6de92532b9eb2d4e37d1dd852cd3aaf655e`。詳細な実行件数と制限はSTATEを正とする。

## 第8ランの素材統合判断

- RUN8-01: 提供PNGを原本のままGodot Texture2Dへlosslessでimportし、mipmapと線形補間で縮小する。コンテンツ版と保存schemaは変更しない。
- RUN8-02: 肖像は原画の上端から高さ45%（1120×1008）を取り、縦横比を保つcontainで中央配置。顔を守るため横長領域全幅へのcover拡大をしない。ホームは現行のC05固定を踏襲し、体育館をcover、右前面へ同じ原画の上半身を配置する。RGB紙地を残し透過素材とは称さない。
- RUN8-03: 発話行はspeaker_id、地の文と選択肢は従来のevent.owner_idを使う。描画だけの変更で状態と乱数へ触れない。素材欠落・読込不可は手続き描画を残す。試合描画も維持する。
- RUN8-04: M2/M3/M4は第7ランの完了結果を、ゲーム/本文/テスト不変と保存証拠ハッシュの照合付きで保持する専用口を追加。UI・素材・importを再実行し、年間の再実行とは報告しない。
- RUN8-05: 実描画はX11/Waylandに接続できないため未検証として残し、構造/画像読込みのPASSへ混同しない。
- RUN8-06: 新規3段階（台帳・画像原本検査、Godotテクスチャ検査、撮影準備）を既存checksへ組み込む。年度3段階の保持は開始時の証拠246ファイルとゲーム依存29ファイルの照合付き。実行前後のソースSHAも別報告へ保存する。既存の同一ソース限定 `--resume` は維持する。
- RUN8-07: Web/Windows/Linuxの実PCKをGodot本体で開き、31画像の寸法・復号ピクセルSHA・台帳SHAを照合する。Linuxの出力exeは別に3フレームのheadless起動を確認する。PCK検査をWindows exeの起動確認とは呼ばない。供給PNGと本文を維持し、素材追加だけでコンテンツ版を上げない。
- RUN8-08: ホームの指定高さを尊重する一方、共用courtの試合モードは従来の最小高さ220pxを維持する。修正前21段階PASSの証拠は `reports/run8_layout_revision/` に保全し、修正後のUI・素材・既存撮影準備を再実行する。
- RUN8-09: 初回native検査はrelease exeへ `--script` を渡したため、Linuxの検査が120秒でタイムアウトした。releaseの `--help` と制限付き起動で当該スクリプトが実行されないことを確認し、PCK検査とexe起動検査を分離。失敗ログと修正直前21段階PASSを `reports/run8_native_revision/` に保持する。export toolもタイムアウトをログとFAILへ記録するようにした。

- RUN8-10: 自動21段階PASSと実描画BLOCKED_ENVIRONMENTを別状態として記録する。checkpointに撮影未完と再開コマンドを残す。ソースZIPのサイズ/SHA報告は自己参照を避けZIP外のsource_archive.jsonを正とする。既存の年度末「残り21人」説明は今回指定外のため最終ランへ引き継ぎ、素材実装のついでに本文/UIの範囲を広げない。


## 第9ランの実装節目

CodexがUI・PC入力・期限通知・検証ツール・梱包と記録を単独で担当。本文・data・保存形式・ゲーム計算は変更しない。ワイドは肖像320px＋本文の2列、ホームは3列の画面リンク、本文領域は最大1232px。Enter/Space・Tab/矢印・Escを既存ポインター操作へ接続し、キー長押しと再描画によるフォーカス喪失を対策。quick保存を画面へ追加、保留操作もオート保存する。期限通知はFR07/FR32・AC07/AC32/AC33に対応するため実装し、対象外扱いにはしない。既存の日付・保留履歴から読取専用で生成し、開催期限・再開不能理由・続けられる操作を表示する。詳細と最終判断は本ラン終了記録で確定する。

事前のPC入力394項目とRC80撮影状態の構造準備はPASS（実装途中版の結果）。Xvfbは待受ソケット作成不可のため実描画未検証。今回の最終検査はフル実行を予定し、継承は現時点で使用しない。コミットはMuse。公衆公開・push・課金なし。

## 第9ラン RC1の確定判断

- RUN9-01（担当と範囲）: CodexがUIの `main/home/story/match/records/deadline`、project表示設定、UI/PC/撮影検査、export/梱包/内容照合ツールと4台帳を担当。共有API/最終統合もCodex1名。委任なし。本文、data、画像、domain/application/infrastructureを変更しない。コミットはMuse。公衆公開・push・課金はしない。
- RUN9-02（ワイド）: 第8ランの1280×720イベントPNGで肖像の余白を確認したため、幅700以上では左320px肖像と右本文の2列にする。原画の上端45%・縦横比を維持したcontainは変えない。主領域は最大1232pxとし、ホームの副画面リンクは3列、狭幅は縦1列。1920×1080でも再配置する。Godot stretch disabledでウィンドウ実寸に応じたレイアウトを用い、初期1280×720とする。新配置の実ピクセル検収は撮影引継ぎで確定する。
- RUN9-03（操作）: Enter/Space/テンキーEnterを既存ボタンへ接続し、本文の次へ・選択・設定・保存を同じ処理で実行する。長押し反復、二重送り、テキスト貼付欄への誤介入を避け、選択メニューはGodotの標準入力に任せる。Tab/矢印で移動し、再描画後のフォーカスとスクロールを保持。Esc/「戻る」は履歴またはモーダル取消。マウス/タッチの既存入力を保持する。合成入力試験とOS上の実操作を区別する。
- RUN9-04（期限通知の決着）: 原要件3.5の3日前予告、7.2の9/30確定前告知、日次ホームの期限表示、FR07/FR32、AC07/AC32/AC33、QA16を根拠に、専用画面通知は要件に含まれると判断する。対象外とはせず最小実装を行った。ホーム/日次結果に常設の告知を出し、専用画面に期限、終了理由、次に続けられる操作を表示する。主要ルート9/30、友情見直し12/31、有限期限の保留会話を対象とし、3日前から告知する。完了済みと等価再配置可能な場面を除外し、同じevent IDは1回表示。未読タイトルや終章本文を露出しない。
- RUN9-05（通知と互換）: `day`、`pending_events`、`story.deferrals`と既存マスターから読み取り専用で通知を導出する。通知確認済みフラグや新しい保存キーを追加しない。保留操作の既存オート保存呼出しを補い、quick枠を既存保存画面へ接続する。ゲーム0.3.0/schema3・profile1・本文版・保存先を維持し、開始時実セーブ42件を読み戻して互換確認する。古い本文版不一致を拒否して原本保持する既存仕様は変更しない。
- RUN9-06（表示設定）: 試合の「球の動きを止める」を追加。描画のmovingのみ変更し、得点更新・乱数・速度へ影響させない。文字拡大と同じく起動中の表示設定で、保存schemaへ加えない。完成BGM/SEや奥義カットイン未制作をこの設定で解消したとはしない。
- RUN9-07（検証）: 既存21段階を維持し `pc_tests` と `rc_capture_preparation` を加えた23段階をフル実行する。最初の11PASS後にユーザー申告のランタイム再起動でpc_tests中断。ソース完全一致を確認して `reports/run9_restart_1/` に途中記録を保存し、継承なしで全23段階を最初から再実行した。終了結果はSTATEと `run9_checks_execution.json` を正とする。AC21に不足していたC14の両校全国不出場R/Fも、同じ既存テスト関数と通常コマンドで別途実行し、C15〜C23の18例と合わせる。条件注入と年度到達を混同しない。
- RUN9-08（撮影環境）: Xvfb待受ソケット作成不可・X11なし。RC撮影0枚。再起動後はImageMagick importも見つからずLinux撮影の前提が不足した。権限変更や制約回避は行わず、ユーザーが認めた司令塔への撮影引継ぎを採る。80状態の構造準備と実撮影/目視を別判定にし、LinuxはZIPから展開したexe＋PCKのheadless起動まで確認する。第8ランの32PNGを新レイアウトの実描画証拠へ転用しない。
- RUN9-09（梱包）: ローカルRC名を `table-tennis-run9-rc1-{windows,linux,web,source}.zip` とし、全てrelease配下に置く。Windows exe＋PCKを主成果物にし、OS別README・共通操作説明・素材台帳・フォントライセンスを同梱。各PCKの31画像寸法/復号ピクセルSHAと30/24/48/53/24/513件、日次/会話/schema3保存を検査する。Linux exe起動とWindows PCKのネイティブ読込みは別検査。Windows実機起動とブラウザ実行は未検証と明記する。
- RUN9-10（全件対応の判定）: FR35/AC39を1件ずつ実装・段階・証拠・理由・最終判断へ結ぶ。対象外への変更は0件。未制作素材、残る名目T/P枠の到達分類、実描画/実機・ブラウザ・性能は原要件から削らず、PARTIAL/BLOCKEDとして残す。対応表完成を全要件PASSや製品完成と呼ばない。原定義JSONの初期verification_statusは入力データとして保持し、結果はTRACEABILITYとrun9_traceability.jsonへ記録する。
- RUN9-11（配布ハッシュ）: ソースZIPの中に自身の最終サイズ/SHAを書き込む循環を避け、`source_archive.json` と `run9_release_manifest.json` はZIP外に置く。文書はその正本を参照し、梱包後に全エントリーSHA、検査ソース一致、4成果物のサイズ/SHAを独立照合する。既存の過去配布物/証拠とユーザー提供CODEX_RUN9_PROMPT.mdを保持する。

- RUN9-12（分岐証拠の整理）: 既存 `ending_ledger.json` は各ルートの通常年度48例のみを対応付ける設計で、追加不出場年度は別記録になっている。原台帳を手で書き換えず、`reports/run9_ending_reachability.json` に48例＋追加20年度の本文読了・SHA・結末IDを結合する。条件fixtureは算入しない。残りを不可能と推定せずUNRESOLVEDとする。

- RUN9-13（素材条件）: production31点は司令塔の目視検収済み原本として保持する。一方、ASSET_MANIFESTにある生成サービス/モデル・別途利用条件証跡の未提供を消さず、配布条件の最終確認は未了と記録する。新たな法律判断や利用条件を推定しない。フォントの既存ライセンスは同梱する。

- RUN9-14（2度目の再起動）: フル再実行が14段階PASS・M4完了35系統でランタイム再起動により中断した。全ソースSHAと完了ログが一致するため、再実行済みの14段階を `run9_restart_2` に保全して既存 `--resume` で保持し、残り9段階を実行する。M4は35実セーブから元のコマンドを再生照合し、早期保存105件を保持、残り7年度と不出場18年度・条件検査を実行する。第8ラン証拠の継承ではない。各保持段階の理由を最終報告へ列挙し、今回の実行数と保持数を分ける。ゲーム・data・toolsは固定し、集計補助と記録・梱包だけを更新する。

## 第9ラン 最終ゲートの判定

23段階を完了し、全段階PASS。2度目の再起動後は完了14段階を元ログSHA・全ソース一致で保持し、残り9段階を実行した。M4の35実保存再生・7新規年度・18不出場年度の結果を確認した。段階別の保持理由は `reports/run9_delivery.md`、実行記録は `reports/run9_checks_execution.json`。固定ソース `cb3952a94c2a15835dadb7878b42511fa01d7f51c5ed28810f21bc0720c6416b` を変更していない。

全74項目の最終対応表を確定。FR31 PASS/3 PARTIAL/1 BLOCKED、AC32 PASS/3 PARTIAL/4 BLOCKED、対象外扱い0。期限切れ専用通知は実装・論理検査済みとして残件を解消。80状態の構造準備と実描画0枚を分け、撮影はユーザー了承に従い司令塔へ引き継ぐ。ローカル4成果物の内容・SHA照合を完了した時点の `run9_release_manifest.json` を配布物の正本とし、全環境検収済みの完成版とは判断しない。未制作・未検証・未証明の全リストはSTATE/TRACEABILITY。コミット・push・公開・課金は実施していない。

## Run 11 RC2試作の実装判断

- §(h)の範囲を採用。セーブ画面は旧形式と読込結果の表示だけを加え、プロフィールはschema 1を使用する。
- 表情の既定はマニフェストの `head_full_replacement`。同じ `logical_id` の `face_patch` を指定すると、台帳の矩形とフェザー値で合成する。
- C05の好みは `active`・`sea` の暫定値。初回の固有外出は遊歩道。固有外出の加算は終日相当で、枠と疲労は実際の行き先の値を使う。通常交流の同日加算は、本文がない場合の加算を一日一回にするRC1の仕組みを共用し、外出した日はその加算を省く。
- §b.2／i.4には通常交流の疲労が＋2とある。RC1の `visit_C05` は `runtime_rules.json` で＋1。RC1の交流設定を保持し、RC2外出には§b.2の＋2／＋4を採用した。任意の行動列で主人公疲労まで常に同値にはならないため、スワップは同じ計画で比較する。
- schema 3のRC1本文版は読込時に枠単位で変換する。バックアップの読込では現在枠を置き換えず、旧コピーを別名で退避してメモリ上で変換する。
- 復旧時に文言抽出293件と既存原稿513件の保持を照合した。前回ビルド後に日次の上限参照が変更されていたため、Web／Linuxを現行ソースで再書き出しした。撮影はRC1と同じXvfb方式で再試行し、表示ソケット制限を引継ぎ記録に残した。

### Run 12 — 先行検証

Codex担当。PCの肖像幅検査を全画面・背景・下端メッセージ・中央選択肢へ置換。回想検証で本文と成績差分の間に入る原稿定義済みの差し込みを照合する。

### Run 12 — 画面基盤と保存の統合

全画面ADVと回想再生、タイトル、月・週カレンダー、行動と練習の統合画面、試合の得点帯、ギャラリー、設定と音チャンネルを統合。旧保存は変換候補の検証後に退避し、元データと退避のSHA-256を照合する。3解像度撮影と通し検査を継続。

### Run 12 — 検証中

ソース b345c83 で実描画と回帰を実行中。通常年度m3の3件を再現し、修正後21件PASS。PC個別463件PASS。残る通し検査・個別到達・証拠の確定は reports/rc2/run12_delivery.md に集約。

### Run 12 — 個別検証確定

最新実装は7a5b3f5。3解像度30枚、移行48件、youth年度、PC 463件・UI 1,131件、追加操作19件がPASS。通し検査は開始時ソースe25e9f2からM3実行中に固定実行ボタンの参照解放を1行修正し、影響するUIとPCを最終版で再検証。段階の出所と次の検証は reports/rc2/run12_delivery.md を参照。

### Run 12 — M4完走時のチェックポイント

再開時にチェックポイントと現行ソースのハッシュが一致したため、20段階の既存結果を引き継いだ。ランナーのソースを編集せずデバッガーで段階間に停止点を置き、M4の結果を保存してから次段階の開始前にコミットする。 [M4ログ](../reports/m4_tests.log)

### Run 12 — 最終スイートと納品報告の確定

現行のソース証跡と一致した30経路は最終章から再照合し、旧ソースの証跡だった12経路は現行ソースで年度を通した。既存のM4ランナーの照合条件を使用した。M4撮影準備4段階のFAILは座標診断を追加し、元の検査結果を保存した。M4完走の証跡は afb61a5、最終スイート出力は d572a70。 [再開ログ](../reports/rc2/run12_checks_resume2.log)


## RC2 C05 制服立ち絵

添付画像を画風と制服の参照に使い、組み込みimagegenでC05の制服全身立ち絵を1点生成した。成果物はRC2再デザインのレポート領域に配置した。 [C05_uniform_codex.png](../reports/rc2/redesign/C05_uniform_codex.png)


## RC2 海沿いの通学路背景

組み込みimagegenで夕方の海沿いの通学路背景を1点生成し、RC2再デザインのレポート領域へ原寸でコピーした。 [BG_SCHOOLROAD_codex.png](../reports/rc2/redesign/BG_SCHOOLROAD_codex.png)


## RC2 C05 制服立ち絵候補

利用者指定のプロンプトをもとに組み込み画像生成機能で1点作成し、RC2再設計のレビュー用候補として指定先にコピーした。 [確認用 PNG](../reports/rc2/redesign/C05_uniform_images26.png)

## RC2 C02〜C04 立ち絵更新

今回の指定に従って淡い青灰色の背景と新しい髪型を採用した。C02の競技服版は今回制作した制服版を本人の顔と髪の参照に使用した。


## RC2立ち絵4点（2026-11-19）

組み込み画像生成を使用し、指定のC05制服画像を画風の基準とした。C06競技服は新規C06制服を人物参照、C05競技服をウェア参照に使用した。指定先の既存C05_SPORTを差し替えた。

## RC2 C03・C04・C07競技服とC08制服

組み込み画像生成でC05制服画像を画風参照に使用した。C08は参照元の三つ編みが初稿に残ったため、再生成では画風を文章で指定した。


## RC2 立ち絵4点（2026-11-19）

指定の文章をもとに組み込み画像生成を使用し、各画像を生成順に指定パスへコピーした。C09の競技着では同じ人物の顔と髪型を保つため、今回生成したC09の制服画像を参照した。


## RC2 C10競技服・C11制服と競技服・C12制服（2026-11-19）

組み込み画像生成で文章の指定から順に制作し、各生成後に指定先へコピーした。C11競技服では今回生成したC11制服を顔・髪型・花の髪留めの参照にした。C12の生成結果にはミント色の髪留めが2本ある。

## RC2 立ち絵追加

依頼指定に従い、組み込みimagegenで1枚ずつ生成し、淡い青灰色の背景付きPNGを指定先へコピーした。C13のスポーツ差分には同じセッションで生成した制服絵を人物の参照に使用した。


## 2026-11-19 夕凪高校の立ち絵

利用者の文章から2名の制服姿を内蔵imagegenで作成し、各制服画像を同一人物の顔と髪の参照にして卓球ウェア版を生成した。

## RC2 花篝の立ち絵 C16・C17

明示された外見・衣装・ポーズの文章指定から組み込みimagegenで制服版を制作し、各人物の制服版を同一人物の卓球ウェア版の参照画像に使った。4枚とも指定の淡い青灰色の背景で保存した。

## 2026-11-19 C18・C19 立ち絵

各キャラクターは指定された文章から制作し、競技服版の顔と髪型は同キャラクターの生成済み制服版を参照した。C19 の卓球台は画面外に想定した。


## 2026-11-19 C20・C21 立ち絵

内蔵imagegenで文章指定から各人物の制服版を作成し、生成済みの制服版を同一人物の競技服版の顔と髪型の参照にした。出力時の寸法を保持して指定先にコピーした。

## 2026-11-19 C22・C23 立ち絵

制服版は指定された文章をもとに制作した。競技服版では同じ人物の制服版を顔と髪型の参照に使い、生成時の寸法で指定パスへコピーした。


### RC2立ち絵4点

立ち絵4点は依頼文の外見・衣装・姿勢のみを人物デザインの指示に用い、組み込み画像生成で1点ずつ制作した。

### RC2 立ち絵4点（2026-11-19）

利用者の文章指定から組み込みの画像生成機能で4点を個別に生成し、各生成後に指定先へコピーした。背景は淡い青灰色の不透明背景。

## 2026-11-19 背景の生成履歴

組み込みImageGenで新規生成。夕方の体育館は昼の体育館を参照して照明を変更し、部室は初回画像から展開状態の卓球台を除去した。教室と夕方の体育館は指定パスの既存PNGを差し替えた。配布条件は未確認。

- Use case: illustration-story. Original Japanese high school visual novel background, landscape 3:2, premium commercial galgame environment art, clean modern 2D anime rendering, detailed architecture and props, soft natural lighting, gentle depth. Empty Shiokaze high school gym interior during a bright fresh day. Several blue table tennis tables with nets, polished wooden floor with court lines and clear foreground, high windows with bright daylight streaming in, basketball hoops folded up, green curtains and a stage at the far end. Keep major features visible in a center crop. No people, characters, text, readable signs or posters, logos or watermark.
- Use case: lighting-weather. Edit the supplied daytime Shiokaze gym into the exact same Japanese high school gym after club practice at sunset. Preserve camera, framing, architecture, high windows, green curtains, stage, hoops, floor markings and all blue table tennis tables and nets in the same positions. Change time and lighting to natural warm orange sunset pouring through high windows, long directional shadows and amber reflections on the polished wooden floor, muted soft cool ambient shadows, quiet nostalgic after-school mood. Every ceiling lamp switched off. Landscape 3:2, premium commercial Japanese visual novel background, clean modern anime rendering with architectural detail and gentle depth. Empty, no people, characters, text, readable signs or posters, logos or watermark.
- Use case: illustration-story. Empty cozy Japanese high school table tennis clubroom, landscape 3:2 background for a premium commercial Japanese visual novel, clean modern 2D anime rendering, detailed architecture and props, natural soft lighting, gentle depth. One blue table tennis table folded upright against the wall, shelves of trophies and racket cases, lockers, whiteboard with a practice schedule represented only by sparse abstract straight grid lines and colored blocks, no glyphs. Afternoon light from a window, slightly lived-in warmth, natural perspective. No people, characters, text, readable signs or posters, logos or watermarks.
- Use case: precise-object-edit. Remove the entire unfolded blue table tennis table from the foreground of the supplied clubroom image, including its net, legs and shadows. Reconstruct the sunlit parquet floor behind it and any occluded lower shelving or lockers. There must be exactly one table tennis table in the scene, the existing upright folded blue table at the right wall. Preserve the viewpoint, composition, trophies, racket cases, lockers, window, sunlight and abstract no-letter schedule on the whiteboard. Landscape 3:2 premium commercial Japanese visual novel anime background. No people, text, logos or watermarks.
- Use case: illustration-story. Landscape 3:2 premium commercial Japanese visual novel background. Empty Japanese high school classroom in late afternoon, clean modern 2D anime rendering with detailed architecture and props, soft natural lighting and gentle depth. Rows of wooden desks and chairs lead toward a blank dark green chalkboard with chalk and eraser in the tray. Tall windows admit warm sunlight across the floor. Light fabric curtains billow slightly in a breeze. Quiet after-school stillness. No people, characters, text, numerals, readable signs or posters, logos or watermarks.

## 2026-11-19 通学路・市民体育館・自宅居間・合宿体育館

組み込みImageGenで通学路、市民体育館、自宅居間、合宿体育館を指定順に1点ずつ生成し、各生成後に指定パスにコピーした。通学路は既存のPNGを差し替えた。横長3:2の商用ノベルゲーム向けアニメ背景として、人物・文字・ロゴのない情景を指定した。配布条件は未確認。

## 2026-11-19 遠征宿・県大会・全国大会・春の校門

組み込みImageGenで指定順に生成し、各採用画像を次の場面の生成前に指定先へコピーした。全点を横長3:2の商用ノベルゲーム向けアニメ背景とし、人物・文字・ロゴを入れないよう指定した。県大会会場は、手前の卓球台のネット留め具に生じた文字状の印をImageGenの編集で除去した。

## 2026-11-19 C05・C06の競技立ち絵

参照PNGを組み込みImageGenでC05、C06の順に個別編集し、既存パスに上書きした。C06では画面右側の短パン裾の白い縁取りにも差分が生じた。
## 2026-11-19 C02の制服表情差分

利用者指定の `C02_UNIFORM.png` を毎回参照し、組み込みImageGenで JOY、FRUSTRATED、UNCERTAIN、SHY、FOCUSED の順に1点ずつ編集した。全身の構図・制服・淡い青灰色の背景を維持し、顔の表情だけを変えるよう指定した。生成PNGを指定先にそのままコピーした。

## 2026-11-19 C02の制服表情差分5点追加

組み込みImageGenで毎回 `C02_UNIFORM.png` を参照し、SMILE、SAD、TEARS、ANGRY、SURPRISED をこの順番で1点ずつ生成した。全身構図、制服、淡い青灰色の背景を固定して顔の表情だけを変更するよう指定し、生成PNGを指定先にコピーした。


## 2026-11-19 C02 の衣装差分

C02 の衣装差分は `C02_UNIFORM.png` を3点共通の参照に使用し、私服・浴衣・練習ジャージを個別に生成した。練習ジャージでは指定に従い髪を低い位置で結んだ。


## 2026-11-19 立ち絵のポーズ差分

指定された正面立ち絵をそれぞれ参照し、組み込み画像生成でポーズ差分を個別に制作した。追加1点と差し替え4点を指定ファイル名で保存した。


## 2026-11-19 C02 春・夏の私服差分

3点とも `C02_UNIFORM.png` を人物・画風の参照に使用し、依頼どおり淡いブルーグレーの背景で出力した。春私服3は肩掛けバッグから卓球用具を取り除く調整を行った。

生成プロンプト（春2、春3、夏1、春3の調整の順）

> Create one full-body portrait for a premium commercial Japanese visual novel. Use the attached C02 uniform portrait as the identity and art reference. Keep the same face, eye shape and color, very long straight dark hair and bangs, and body proportions of C02, a third-year high school student and table tennis club captain. Plain solid pale blue-gray background. Show her entire figure from the top of her hair to her shoes with a little margin. Use a natural relaxed standing pose with a slight turn and subtle weight shift. Single character, no text, logos, brand marks, or watermarks. Spring pattern 2. A soft floral-print one-piece dress in pale colors, a light cream cardigan over it, ballet flats, and a small tote bag. Fresh and feminine.

> Create one full-body portrait for a premium commercial Japanese visual novel. Use the attached C02 uniform portrait as the identity and art reference. Keep the same face, eye shape and color, very long straight dark hair and bangs, and body proportions of C02, a third-year high school student and table tennis club captain. Plain solid pale blue-gray background. Show her entire figure from the top of her hair to her shoes with a little margin. Use a natural relaxed standing pose with a slight turn and subtle weight shift. Single character, no text, logos, brand marks, or watermarks. Spring pattern 3. A light-wash denim jacket over a white-and-navy striped T-shirt, a white knee-length skirt, white sneakers, and a canvas shoulder bag. Casual and active.

> Create one full-body portrait for a premium commercial Japanese visual novel. Use the attached C02 uniform portrait as the identity and art reference. Keep the same face, eye shape and color, very long straight dark hair and bangs, and body proportions of C02, a third-year high school student and table tennis club captain. Plain solid pale blue-gray background. Show her entire figure from the top of her hair to her shoes with a little margin. Use a natural relaxed standing pose with a slight turn and subtle weight shift. Single character, no text, logos, brand marks, or watermarks. Summer pattern 1. A pale sky-blue sleeveless summer dress with a white short-sleeved bolero cardigan, strappy sandals, and a straw hat held in one hand. Cool and elegant.

> Edit the attached spring pattern 3 C02 portrait. Remove the visible red table tennis paddle and both white balls from the canvas shoulder bag. Show only the natural opening of the plain canvas bag with no visible contents. Keep the same face, hair, body proportions, pose, clothing, shoes, full-body framing, and plain pale blue-gray background. No text, logos or brand marks.

## 2026-11-19 C02 制服の全身表情差分

指定の `C02_UNIFORM.png` を各回の編集元とし、制服、ポーズ、全身構図、淡い青灰色の背景を維持するよう組み込み画像生成に指示した。表情指示は順に明るい笑顔、敗戦の悔しさ、迷い、照れ、試合への集中。生成PNGを直接配置したため、元画像と表情以外の画素にも小さな差がある。

### C02 制服の全身表情差分（2026-11-19）

各表情は組み込みの画像生成で `C02_UNIFORM.png` から直接作成した。納品先は指定どおり `expr_full/` とし、各出力を生成時のPNGのままコピーした。

### C02 夏・秋の私服差分（2026-11-19）

3点とも `C02_UNIFORM.png` を人物の参照画像として組み込み画像生成に個別に渡し、出力PNGを指定先へ直接コピーした。SUM3のみ指定どおり横三つ編みにした。

### C02 秋・冬の私服差分（2026-11-19）

3点とも `C02_UNIFORM.png` を人物の参照画像として組み込み画像生成に個別に渡し、出力PNGを指定先へ直接コピーした。


### C02 冬私服差分（2026-11-19）

C02冬私服2・3はどちらも `C02_UNIFORM.png` を直接参照して個別に生成し、依頼どおり淡い青灰色の背景で保存した。


### RC2 イベントCG試作（2026-11-19）

組み込みの画像生成機能で3点を個別に生成した。夕暮れの体育館はC02・C05の競技服、夏祭りはC02の浴衣、全国大会決勝はC02の競技服の立ち絵を参照した。


### RC2 C03 全身表情差分（2026-11-19）

組み込み画像生成で各表情を個別に編集した。毎回 `C03_UNIFORM.png` を参照し、生成結果を指定先にそのままコピーした。

### RC2 C03 制服の全身表情差分追加（2026-11-19）

各回で `C03_UNIFORM.png` を参照し、組み込み画像生成で5点を個別に編集した。目視確認した生成PNGを指定先にそのままコピーした。

### RC2 C03 春私服3点（2026-11-19）

毎回 `C03_UNIFORM.png` を参照し、組み込み画像生成で春私服3点を個別に制作した。生成PNGを指定先へそのままコピーした。


## C03 夏私服 SUM2・SUM3（2026-11-19）

C03の夏私服2点は `C03_UNIFORM.png` を人物と画風の参照に用い、組み込みの画像生成で衣装ごとに1点ずつ制作した。


## C03 秋私服 AUT1〜AUT3（2026-11-19）

秋私服3点は毎回 `C03_UNIFORM.png` を人物と画風の参照とし、組み込み画像生成で衣装ごとに制作した。生成PNGを指定先へ直接コピーした。


## Run 13 表示修正（判断）

横移動をレイアウト後のアンカー相対オフセットで実行。失敗段階だけを再実行する明示オプションを --resume に追加し、Run 12のチェックポイントを保存。


## Run 13 C02・C03（判断）

C02はD01、C03はD02を初回の固定先に採用。C05の発動条件とタグ形式を使用し、効果は既存の青春イベント処理を使用。


## Run 13 C04・C06（判断）

C04はD01で画帳を開き、C06はD02で盤を囲む。重要選択は終章で対応する台詞を表示する。

## Run 13 シナリオ量産バッチ1

固有デート加算は数値型を区別せず、適用前の関係値・年間累計から求めた上限込み期待値と比較する。通常のおでかけ短編は所有者が一致する場合に紐づけ、C05 専用短編の誤登録による保存拒否を防ぐ。

## Run 14 — C09・C10 本文20本

個別20本と終章への選択差分を収録。到達、発動窓、推敲の確認は後続の節目で記録する。

## Run 14 — C11・C12 本文20本

個別40本と共有5本の本文を執筆。C11・C12の個別20本をこの節目で収録し、共有分は到達検証の節目で記録する。

## Run 14 — C13・C14 本文20本

個別イベント60本を収録。夕凪の桐谷茜は所属と主将の責任を自校の一毅の立場と分けて描いた。到達・推敲は検証中。

## Run 14 — C09・C10 到達検証 PASS

C09・C10は通常コマンドで25/25本読了、4パスとも成功結末と保存復号を確認。共有5本、CG01・CG05、および最終稿と推敲証跡を登録。最初のペアは文面推敲・CG組み込み前のスナップショットで実行した。

## Run 14 — C11・C12 到達検証 PASS

C11・C12は4パスすべて成功結末・保存復号、共有を含め25/25本読了。C09・C10・C14の曜日と猶予期間の表現を調整し、全65本を照合してから同期と静的検査を通した。

## Run 14 — C13・C14 到達検証 PASS

C13・C14は最終コンテンツ版で共有を含め25/25本到達、4パスとも成功結末と保存復号。3ペアの和集合は65/65本で、12パスの読了日を最終稿の発動窓に再照合した。

## Run 14 — 最終記録

新体制のIDは発注書と§c.4の `NEWTEAM_START` を採用（§b.8の `EV_YOUTH_NEWTEAM_START` に対応）。4月1日の導入は行動枠を消費しない。11月5日の修学旅行は全周回で一毅が参加し、登場人物は汐風の二年生。夕凪の桐谷 茜には近隣校の行き先を使い、練習・起用はそれぞれの学校の管轄として描いた。恋愛・友情の終章差分に使う追加フラグは台詞の選択だけを記録する。

## Run 15 本文第1組

C15・C16の20本を収録。近隣校の初回外出はD01／D02。通年試験と本文の確定は後続の節目で記録する。

## Run 15 本文第2組

C17・C18の20本を収録。C18は遠方枠のD09を使用する。


## Run 15 本文第3組

C19・C20各10本と初回外出D09を追加した。共有5本を収録し、おでかけ案内の初回週末と年度アルバムを処理する。時期・推敲・到達検証は後続の節目で記録する。


## Run 15 継続発注の完了

遠方の初回外出はD09。おでかけ案内は初回選択の週末だけ提示する。3月30日の年度アルバムを結末の前に置くため、結末の提示は3月30日以降。回想プロフィールはアルバムの動的な題名一覧を検証できる。 [Run 15 納品報告](../reports/rc2/run15_delivery.md)


## RC2 Run 16 の実装判断

- 成立通知は主対象・モード・成立相対日で発動し、部への共有についてフラグだけを記録する。顧問を話者にすることで全対象の選択に対応する。
- OUTの54 IDは定型短景。固有おでかけに続く反復や固有条件外で使う。初回は好みタグなどで選び、同じ場所では順送りする。既存10 IDのC05の台詞は差分として保持した。
- 10月17日への前倒しは既存成立10本の文面を照合した。Run 16の到達試験には現行の11月1日の窓を使った。 [Run 16 納品報告](../reports/rc2/run16_delivery.md)


## Run 16.5 — 成立窓

設計§b.3とC05の実装に合わせ、10月中の告白だけに準備条件を付ける。対象別の例外は設けない。


## Run 16.5 — 遠方枠

遠方の固有2本と短景6本を同じ通年経路に収めるため、D09の上限のみ5回とする。


## Run 16.5 — 管理ラベル

実行時に参照されない管理ラベルを、収録状態に合わせて統一する。


## Run 16.5 — 静的検証

会話フォントは既存の字形で網羅できるため、再生成を省いた。


## Run 16.5 — 翠嶺の到達検証

D09を5回とする調整を実経路で確認。D08の再会3日もすべて利用できた。


## Run 16.5 — 検証完走の実施方法（判断）

Codex の継続セッションが起動直後に繰り返し終了したため、残りの到達検証は司令塔が検証ランナーを直接実行した。検証条件（固定シード・同一ランナー・同一判定）は Codex 実施分と同一。

## Run 17 — 素材統合着手

旧素材への復帰は presentation/use_v2_art で制御する。全身表情は対応する制服原画に限って表示する。

## Run 17 — 音声の場面指定

キューを表示層の JSON で管理し、セーブや進行条件から独立させる。

## Run 17 — 場面に対応する CG

人物や試合出場が本文と矛盾する CG は割り当てを保留し、v2 マニフェストに理由を記録する。

## Run 17 — 派生画像

原画は保存し、ADV 用 RGBA を別ディレクトリへ出力する。モデルやキャッシュはリポジトリ外で維持する。

## Run 17 — CG の表示比率

両端の人物や書類が欠けないよう、CG はアスペクト比を保って画面内へ収める。

## Run 17 — 表情データの保存単位

表情の原画、透過PNG、Godotインポート設定を対応するIDで保持し、切り抜きをまとめて再生成できるようにした。

## Run 17 — 納品時の数え方と保留

台帳はPNG原画のみを数える。対応場面が確定したCG8点を解放対象にし、4点の保留理由をマニフェストへ記録した。衣装が異なる場合は対応するニュートラルを使う。

## Run 18 — 中断からの再開

仕上がっていた記録は引き継ぐ。中断ログは保存し、年度到達の新規結果は人物単位の `annual_Cxx.log` に保存する。CG01・CG05の比較候補は検収用フォルダーに置き、配布パックは既存版を使う。

全国大会の集合写真は夏祭りの試合回顧に挿入し、全国出場を示すT2・T3を条件とする。保存形式を変えず、進行中の表示はその年のT、ギャラリーと回想は閲覧記録のTを使う。成績記録のない旧履歴では非表示。

配布ZIPは `release/` に置き、約1.23GBの本体は作業ツリーの成果物として保持する。SHA-256、同梱物の検査、起動説明をコミット対象とする。

年間検収を再開するときは成功終章と保存検証が記録された同一コンテンツ版の経路を保持し、残りだけを実行する。

2026-11-22 司令塔決定：CG01・CG05は新テイスト作り直し候補を採用し、既存の水彩寄り版から差し替える。実画面比較で構図が同一のまま輪郭・影の処理が新テイストの立ち絵にそろったため。旧版はGit履歴に保持し、差し替えは素材検査の再実行とWindows版の再梱包を伴う。

## RC3

- 既存QAが `controls[].text` の「次へ ▼」を照合する箇所は見つからなかったため、「次へ」ボタンと独立した▼プロンプトを採用。
- タイトルパネルと選択肢はコンテナのレイアウトに従い、透明度のみをアニメーションする。
- 保存からの復元時は、既に進行中のイベントのタイトルカードを抑制。イベント一覧などを経由した再入でも表示済みIDを保持する。
- イベント内の操作テストでは、実際の入力ガード解除まで待機する。旧日次テストは現行版が挿入するイベントを通常コマンドで消化してから翌日へ進む。

- 旧ランナーの回想・保留・PC操作は現行データで同じ挙動を試すよう、対象イベントとCGを閉じる手順を明示した。旧レビュー結合と素材ハッシュの失敗は再検収事項として記録する。

## RC3の検収再開時の判断

- 入力ガードと演出の回帰は現行UIの検証結果で判定する。採用済みCGのPNGと出荷済みフォントはそのまま使い、素材台帳の指紋と検査対象を更新した。
- RC2とRC3のシナリオ・ゲーム進行コードの一致は回帰の参考証拠に使う。今回の年間再実行件数は現行版プロセスの結果から集計する。
- ソースとレビューの結合は、UI文言と個別ルート本文の各証拠に基づく。旧版本文のレビュー指紋を現行本文の指紋で置換するには、現行本文に対応した確認記録を要する。

## RC3 中断後の検収

年度到達の残りは所有者単位で3並列とし、旧M4は別の検証用コピーで再開した。各ランナーのセーブ領域とログを分離し、年度到達は所有者別のPASSと内容版を照合して集計する。

## RC3 年間到達の確定

年度到達48系統は、中断前に記録済みのC02・C03の4系統と、C04〜C25の所有者別完走ログを統合した。ログごとに内容版、成功終章ID、シード、セーブ往復を照合した。

## RC3の旧M4検証再開

旧M4ランナーは既存の `--resume` と対象者の指定を使い、4組を別の保存領域で実行する。現行版の年度記録を使う場合は、ランナーが終章のセーブを再生して照合する。各組の終了コード・結果と旧M4の証跡結合で完了を判定する。

## RC3の検収完了

旧M4を4組で実行し、30件は保存済みの現行版年度と終章再生を照合した。残り12件と両校不出場18年度は新規開始から実行した。 [RC3最終報告](../reports/rc3/FINAL.md)
