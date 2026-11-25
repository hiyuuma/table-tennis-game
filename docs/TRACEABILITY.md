# 第9ラン RC1：FR35件・AC39件の最終対応表

全74項目を個別対応した。未対応行・対象外扱いは0件。原要件の充足と、対応表の完成を区別する。PASSは表に記した検証範囲の判断、PARTIALは未制作/未証明を含むもの、BLOCKEDは必要環境がないため最終確認できないもの。Windows実起動、ブラウザ、実タッチ、新RCの実描画を自動検査のPASSで代用しない。

今回の入力は `data/feature_traceability.json` のFR35・AC39を改変せず使用した。同ファイルの初期 `verification_status` は定義時の記録で、実行結果ではない。機械可読な対応表は [run9_traceability.json](../reports/run9_traceability.json)。旧表は [第9ラン開始時の保存](../reports/run9_start/docs/TRACEABILITY.md) に保持した。

期限通知は原要件3.5/7.2/9.1、FR07/FR32、AC07/AC32/AC33、QA16に含まれると判断し実装した。ホーム/日次結果の告知から専用画面へ移動し、3日前予告・期限終了・理由・次の操作を表示する。主要ルート9/30、友情見直し12/31、有限期限の保留会話が対象。既存の日付/保留履歴を読み取り、本文・保存キーは変えない。完了済み/等価再配置は除外。最終判断は [DECISIONS](DECISIONS.md) に記録した。

判定内訳: FR {'PASS': 31, 'PARTIAL': 3, 'BLOCKED': 1}、AC {'PASS': 32, 'PARTIAL': 3, 'BLOCKED': 4}。全項目の検証対象ビルドは `run9-rc1`、ソースダイジェスト `cb3952a94c2a15835dadb7878b42511fa01d7f51c5ed28810f21bc0720c6416b`。23段階PASS（再開時に完了14段階を同一ソース・ログSHA照合で保持し、残り9段階を実行）の [checks.json](../reports/checks.json) と [実行記録](../reports/run9_checks_execution.json) に束縛する。成果物別SHAは [release manifest](../reports/run9_release_manifest.json)。

到達証拠は本ラン通算で通常コマンドによる48年度。再起動前のM4完了35系統は実セーブから記録コマンドを再生して照合し、残り7系統を新規年度で実行した。段階ごとの保持理由は [最終報告](../reports/run9_delivery.md) と [中断証拠](../reports/run9_restart_2/restart.json) を参照。T/P・未出場等の条件注入試験は追加の年間到達へ算入しない。第7ランの原稿検収・第8ランの旧32状態目視は歴史的証拠として保持し、新RCの80撮影状態の目視を代替しない。撮影は [引継ぎ](../reports/run9_visual_handoff.md) に残した。

## FR 個別対応

| ID・要件 | 判定 | 実装箇所 | 検証段階・証拠 | 確認した範囲 | 残件・最終判断 |
|---|---|---|---|---|---|
| FR01 30名の人物と24名の対象範囲を保持する | PASS | [data/characters.json](../data/characters.json)<br>[game/src/infrastructure/master_data.gd](../game/src/infrastructure/master_data.gd) | `input_validation_run`, `data_sync_check`, `m3_data_validation`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json) | C01〜C30の30名、C02〜C25の24対象（自校12・他校10・マネ2）。48系統・53関係・24奥義・513イベントを維持。 | 人物・本文・画像とゲーム計算/保存コード167ファイルを開始時SHAと照合。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR02 53関係、指定読み・字形、候補と成立の区別を保持する | PASS | [data/characters.json](../data/characters.json)<br>[data/relationships.json](../data/relationships.json)<br>[game/src/infrastructure/master_data.gd](../game/src/infrastructure/master_data.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `input_validation_run`, `story_validation`, `art_validation`, `m4_evidence`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/story_validation.json](../reports/story_validation.json)<br>[reports/art_validation.json](../reports/art_validation.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json)<br>[docs/STATE.md](../docs/STATE.md) | 指定氏名・読み・字形とr01〜r53の参照を検査。人物IDで結合し、候補関係を初期成立扱いしない。第7ラン原稿検収後の本文SHA不変。 | 新レイアウトの字形目視は撮影引継ぎ。フォント収録とテキスト検査は自動実行。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR03 4月〜翌3月の年度進行と固定日程を管理する | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd)<br>[game/src/domain/game_state.gd](../game/src/domain/game_state.gd) | `m2_tests`, `m3_tests`, `m4_tests`, `m4_evidence`<br>[reports/m2_playthroughs.json](../reports/m2_playthroughs.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json) | 4/1の新規Sessionから365日を通常コマンドで進行。大会・夏固定・引退・卒業・年度末一回の終章を確認。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR04 主人公行動とチーム練習を別に決め、日次を1回だけ確定する | PASS | [game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd)<br>[game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd) | `m1_tests`, `ui_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 行動と練習の別入力、未確定拒否、日次トランザクション重複排除。画面を戻っても未確定入力を保持。 | PC合成入力とGodot headless検査。実タッチはAC31に残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR05 12名の個別重点、負荷、休養、計画再利用を設定できる | PASS | [game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/domain/training_resolver.gd](../game/src/domain/training_resolver.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd) | `m1_tests`, `ui_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json) | 12名の個別重点・負荷・休養・週予約と再利用。対象別の更新と日次編集を確認。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR06 能力・疲労・体調・戦型が練習と実効能力に反映される | PASS | [game/src/domain/training_resolver.gd](../game/src/domain/training_resolver.gd)<br>[game/src/domain/match_simulator.gd](../game/src/domain/match_simulator.gd)<br>[data/balance_defaults.json](../data/balance_defaults.json) | `m1_tests`, `m3_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json) | 能力・疲労・体調・戦型補正、成長上限と負荷、本人練習日数・活動不可者の除外を検査。 | 初期数値バランス。人間の長期プレイによる難易度評価は未実施。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR07 予定衝突・場所・欠員・期限を事前検証し、行動不能で詰まない | PASS | [game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/ui/deadline_screen.gd](../game/src/ui/deadline_screen.gd) | `m1_tests`, `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 場所・予定・欠員・優先処理と拒否理由、保留・再開、3日前予告と期限切れ専用通知。期限終了後も日次/交流へ戻れる。 | 固定イベントの全組合せ総当たりではない。期限画面の実描画は引継ぎ。 従来の期限通知未実装を今回解消。FR07/FR32・AC07/AC32/AC33に含め、対象外にはしない。 |
| FR08 打球操作なしで能力・相性・状態に基づき試合を進める | PASS | [game/src/domain/match_simulator.gd](../game/src/domain/match_simulator.gd)<br>[game/src/domain/match_rules.gd](../game/src/domain/match_rules.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd) | `m1_tests`, `m3_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json) | 打球は能力・状態・相性・保存乱数から自動解決。声援なしでも終局し、得点理由をログ表示。 | 物理的な球のラリー再現は仕様に含めない。ゲームロジックと演出を分離。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR09 得点・ゲーム・団体の決着と未実施対戦を正しく確定する | PASS | [game/src/domain/match_rules.gd](../game/src/domain/match_rules.gd)<br>[game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd) | `m1_tests`, `m3_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json) | 10対10からの2点差、3ゲーム先取、団体3勝打切り、残り対戦の未実施扱いを境界検査。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR10 大会別の登録・重複・ペア・オーダー条件を検証する | PASS | [game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd)<br>[game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/ui/annual_screen.gd](../game/src/ui/annual_screen.gd) | `m1_tests`, `m3_tests`, `ui_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json) | 団体5〜12名登録、重複S拒否、合法なS/D兼任、ペア・欠員・活動不可・交代・棄権、個人登録を検査。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR11 CP、対象、間隔、タイムアウトに従い声援を実行する | PASS | [game/src/domain/cheer_resolver.gd](../game/src/domain/cheer_resolver.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd) | `m1_tests`, `ui_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | CP0〜5、得点間、対象・間隔・タイムアウトと使用回数、拒否時の無消費、重複コマンドを検査。 | 本作はラリー操作入力を持たず、声援の受付は得点間。実機操作はAC31に残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR12 汐風との対戦中に他校へ操作介入せず、他校交流を継続できる | PASS | [game/src/domain/cheer_resolver.gd](../game/src/domain/cheer_resolver.gd)<br>[game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `m1_tests`, `m3_tests`, `m4_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | 声援の操作対象は汐風のみ。他校へ介入を拒否し、他校AI奥義と交流・独立R/F進行を保持。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR13 速度・スキップ・中断後も同じ入力と乱数で結果を再現する | PASS | [game/src/domain/seeded_rng.gd](../game/src/domain/seeded_rng.gd)<br>[game/src/domain/match_simulator.gd](../game/src/domain/match_simulator.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd)<br>[game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd) | `m1_tests`, `m3_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 通常/高速/スキップ・保存復帰で同じ状態/乱数と次の結果。PCのマウス/キーも同じ入力で同一状態。 | ブラウザ実行時の保存復帰はAC38に残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR14 対象24名に本人固有の奥義を実装する | PASS | [data/skills.json](../data/skills.json)<br>[data/skill_runtime.json](../data/skill_runtime.json)<br>[game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd) | `input_validation_run`, `m1_tests`, `m3_tests`, `m4_tests`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | 24名各本人固有1種、効果・発動条件・費用/回数/支援上限。通常年度の習得/発動証拠を照合。 | 専用カットイン等の完成演出素材は未制作。ロジックの判定と分ける。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR15 絆・固有課題による奥義習得を恋愛・友情・共通交流で同等にする | PASS | [game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd)<br>[game/src/domain/progression_service.gd](../game/src/domain/progression_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `m1_tests`, `m3_tests`, `m4_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | 絆・信頼・固有課題から習得。恋愛/友情/未固定を条件比較し同じ性能。G・奥義課題・交際を別保存。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR16 マネージャーの職務成果と支援奥義を競技能力から分離する | PASS | [game/src/domain/objective_service.gd](../game/src/domain/objective_service.gd)<br>[game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd)<br>[game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd) | `m2_tests`, `m3_tests`, `m4_tests`<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m3_annual_manager.json](../reports/m3_annual_manager.json)<br>[reports/playthrough_RT25_R.json](../reports/playthrough_RT25_R.json)<br>[reports/playthrough_RT25_F.json](../reports/playthrough_RT25_F.json) | C24/C25の職務Pを仕事記録から評価し勝利数と分離。支援奥義の上限と非選手の公式不出場を確認。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR17 他校の育成・大会・奥義を自律進行させる | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd)<br>[game/src/ui/annual_screen.gd](../game/src/ui/annual_screen.gd) | `m3_tests`, `m4_tests`<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m3_annual_normal.json](../reports/m3_annual_normal.json)<br>[reports/m4_independent_paths.json](../reports/m4_independent_paths.json) | 全6校の独立日次、他5校の育成・休養・奥義・登録・5地域予選・全国・秋冬。公開情報で確認可能。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR18 24名全員に固有の恋愛・友情の2系統を用意する | PASS | [game/content/story](../game/content/story)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd) | `story_validation`, `m2_tests`, `m4_tests`, `m4_evidence`<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json)<br>[reports/m2_playthroughs.json](../reports/m2_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json)<br>[docs/STATE.md](../docs/STATE.md) | 24名×独立R/Fの48系統、513イベント。固有重要選択・関係変化・成功終章へ通常年度で到達。第7ラン原稿検収済み本文を保持。 | 全T/P枠の到達判定はFR25に残す。48件のoutlineを本文完成の証拠にしない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR19 主対象と系統を明示操作で確定し、交際成立を別に管理する | PASS | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd)<br>[game/src/domain/game_state.gd](../game/src/domain/game_state.gd) | `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 主対象1名・系統を確認して確定し自動変更なし。恋愛選択と交際acceptedは別状態。9/30期限も検査。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR20 告白不成立・友情への見直し・個別未完を明示して進行する | PASS | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd) | `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 告白拒否・本人同意と友情条件・12/31見直し期限・個別未完終章を条件検査。無条件の友情クリアや年途中終了なし。 | 未完・見直しの全入力列を年間完走したわけではない。条件注入試験を通常到達証拠へ算入しない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR21 大会結果に依存しない他校10名の交流・到達経路を用意する | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story) | `m2_tests`, `m3_tests`, `m4_tests`, `m4_evidence`<br>[reports/m4_independent_paths.json](../reports/m4_independent_paths.json)<br>[reports/run9_independent/result.json](../reports/run9_independent/result.json)<br>[reports/run9_independent/m4_independent_paths.json](../reports/run9_independent/m4_independent_paths.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json) | 他校10名C14〜C23のR/F全20例で汐風・対象校とも団体全国不出場の通常年度を完走。C14両系統を本ラン補足実行。 | 通常登録・休養・訪問と初期seedによる到達。全国出場/不出場の全登録/乱数組合せの網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR22 夏のTとPを独立して確定し、途中の物語と結末へ反映する | PASS | [game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story) | `m2_tests`, `m4_tests`<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | T4×P3の夏振り返り・秋・終章を含む7場面差分を条件比較。実年度では夏T/P固定と秋冬別保存。自校T/本人P/所属校を分離。 | 条件の組合せ検査と各T/Pの通常年度到達は別。未到達枠はUNRESOLVEDのまま。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR23 人物別の成績基準を事前表示し、公式結果・活動成果から判定する | PASS | [data/objective_runtime.json](../data/objective_runtime.json)<br>[game/src/domain/objective_service.gd](../game/src/domain/objective_service.gd)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd) | `m3_tests`, `ui_tests`<br>[reports/m3_objective_boundaries.json](../reports/m3_objective_boundaries.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json) | 24名の種目・閾値を事前表示。境界直前/到達/超過、P2優先、公式成績・マネ職務からPを再計算。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR24 未出場・不戦・棄権・通常敗退・役割を区別する | PASS | [game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd)<br>[game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `m2_tests`, `m4_tests`<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json) | 未出場・実戦0勝・不戦勝・棄権・通常敗退等6区分とマネ職務6状態を本文選択へ反映。未実施の勝敗を捏造しない。 | 全区分を通常年度で発生させた証拠ではなく、条件試験を含む。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR25 有効な分岐に結末を1つ選び、不可能な戦績を語らない | PARTIAL | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story)<br>[tools/build_content_ledger.py](../tools/build_content_ledger.py)<br>[tools/validate_m4.py](../tools/validate_m4.py) | `content_ledger`, `story_validation`, `m2_tests`, `m4_tests`, `m4_evidence`<br>[reports/ending_ledger.json](../reports/ending_ledger.json)<br>[reports/run9_ending_reachability.json](../reports/run9_ending_reachability.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json)<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json) | 576名目枠に成功/未完本文を定義。48系統と追加20年度のT/P実到達証拠を別索引で照合。未定義本文0。 | 元台帳の48例に追加年度を結び付け、68名目T/P枠を確認。残る508枠は到達可能/不可能がUNRESOLVED。全有効分岐の証明ではない。 全枠の有効/不可能分類を要件として維持。今回48到達例をもって全分岐検収とはしない。未確定枠の証明が残る。 |
| FR26 予選・全国敗退後も年度末へ進み、秋冬実績を別保存する | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd) | `m2_tests`, `m3_tests`, `m4_tests`<br>[reports/m3_annual_both_absent.json](../reports/m3_annual_both_absent.json)<br>[reports/m3_annual_normal.json](../reports/m3_annual_normal.json)<br>[reports/m4_independent_paths.json](../reports/m4_independent_paths.json) | 夏予選・全国敗退後も年度末まで継続。8月末のT/Pを保持し秋冬・年度最終評価を別保存。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR27 高3引退後も本人の個別ルート・進路・卒業を継続する | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/annual_screen.gd](../game/src/ui/annual_screen.gd) | `m3_tests`, `m4_tests`<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/m3_annual_both_absent.json](../reports/m3_annual_both_absent.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | C02/C03/C04/C16の引退・進路・卒業、公式主力除外と交流/実績/固有ルートの存続。C16現役限定場面の期限も確認。 | 進路希望と全競技成績の全組合せの通常年度網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR28 日次・試合・会話・分岐の保存と復元、外部書出しを行う | PASS | [game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd)<br>[game/src/infrastructure/state_validator.gd](../game/src/infrastructure/state_validator.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd) | `m1_tests`, `m2_tests`, `m3_tests`, `m4_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m2_playthroughs.json](../reports/m2_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json) | 朝・得点間・会話行/選択/応答・ルート/年度末の全状態とRNGを保存復元。20手動/3自動/quick、JSON書出し読込み。開始時実セーブ42件の互換を再検査。 | schema3 / game0.3.0 / profile1 / 本文版/保存先を維持。ブラウザ永続性・容量不足・再起動は未検証（AC38）。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR29 破損・非互換・不正な読込みで既存の正常保存を失わない | PASS | [game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd)<br>[game/src/infrastructure/state_validator.gd](../game/src/infrastructure/state_validator.gd)<br>[game/src/infrastructure/m2_state_validator.gd](../game/src/infrastructure/m2_state_validator.gd)<br>[game/src/infrastructure/m3_state_validator.gd](../game/src/infrastructure/m3_state_validator.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd) | `m1_tests`, `m2_tests`, `m3_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 破損・型不正・不正ID・版不一致を理由付き拒否。元ファイルと正常世代を保持し、JSONをコード実行しない。 | 本ラン前の現行本文版セーブは互換。過去の本文版不一致を自動変換しない既存仕様は保持。ブラウザ障害は未検証。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR30 会話履歴、既読スキップ、回想、周回プロフィールを管理する | PASS | [game/src/domain/profile_service.gd](../game/src/domain/profile_service.gd)<br>[game/src/infrastructure/profile_repository.gd](../game/src/infrastructure/profile_repository.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd) | `m2_tests`, `m3_tests`, `rc_capture_preparation`<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/capture_rc_preparation.json](../reports/capture_rc_preparation.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json) | 履歴・既読のみスキップ（選択で停止）・回想、プロフィール独立保存、新規周回は閲覧情報だけ継承。回想前後の状態/RNG不変。 | 新RCの回想/周回の実描画は未検証。通常年度から撮影状態を準備済み。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR31 スマートフォンで全主要操作をタップのみで完了できる | BLOCKED | [game/src/ui/main.gd](../game/src/ui/main.gd)<br>[game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd) | `ui_tests`, `pc_tests`, `rc_capture_preparation`<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/capture_rc_preparation.json](../reports/capture_rc_preparation.json)<br>[reports/capture_rc_rendering.json](../reports/capture_rc_rendering.json)<br>[reports/run9_visual_handoff.md](../reports/run9_visual_handoff.md) | 幅360〜430とPCのGodot配置・主要44px以上・合成クリック/キーを検査。390/1280/1920の80撮影状態を準備。 | Xvfbの待受ソケット作成不可。新RCの実描画と実機タッチ/OSキーボードは未検証。旧32PNGは新RC検収に流用しない。 対象外にしない。司令塔が80状態の撮影/目視を実施し、実機タッチで全主要操作を確認する。 |
| FR32 同日イベントの優先・保留・繰越・期限を管理する | PASS | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd)<br>[game/src/ui/deadline_screen.gd](../game/src/ui/deadline_screen.gd)<br>[game/src/ui/main.gd](../game/src/ui/main.gd) | `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 大会・奥義・個別会話の優先/保留/繰越、保留操作の自動保存。期限3日前の告知と終了後の専用画面を追加。完了済/等価再配置は除外し通知重複なし。 | 日付・pending_events・story.deferralsの既存保存状態から読み取り専用で生成。通知を閉じても理由は消えない。 AC32「最終期限に黙って消さない」を実装で解決。専用画面通知を未実装のまま先送りしない。 |
| FR33 状況、利用不可理由、目標と次の手掛かりを表示する | PASS | [game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd)<br>[game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/ui/deadline_screen.gd](../game/src/ui/deadline_screen.gd) | `ui_tests`, `pc_tests`, `m1_tests`<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/m1_tests.json](../reports/m1_tests.json) | CP/絆/予定/目標の不足理由と次の操作、期限後の再開不能理由を表示。未読終章本文や未到達の会話題名を通知へ露出しない。 | Godotノードの内容・配置検査。実描画の視認性はAC36へ残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| FR34 人物・イベント・ルート・結末・素材の参照と到達性を検査する | PARTIAL | [tools/validate_inputs.py](../tools/validate_inputs.py)<br>[tools/validate_story.py](../tools/validate_story.py)<br>[tools/validate_art.py](../tools/validate_art.py)<br>[tools/validate_m4.py](../tools/validate_m4.py)<br>[game/assets/ASSET_MANIFEST.json](../game/assets/ASSET_MANIFEST.json) | `input_validation_run`, `story_validation`, `art_validation`, `art_tests`, `m4_evidence`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/story_validation.json](../reports/story_validation.json)<br>[reports/art_validation.json](../reports/art_validation.json)<br>[reports/art_tests.json](../reports/art_tests.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json) | 現統合データのID/参照/循環/53関係・旧名・欠字検査、production31画像とGodot復号ピクセル照合PASS。原稿検収済み本文保持。 | 全素材要件の表情差分・体育館以外の背景・CG・奥義カットイン・BGM/SEは未制作。508分岐の到達分類も未完。提供画像の生成サービス/モデル・別途利用条件の証跡は台帳上未提供。 既存素材の参照欠落0と全素材制作済みを区別。原要件9.3の制作範囲を削除せず、未制作を残課題として記録。 |
| FR35 無音・演出簡略・速度変更でも情報と進行を保持する | PARTIAL | [game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd)<br>[game/src/ui/court_view.gd](../game/src/ui/court_view.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd) | `m1_tests`, `m3_tests`, `pc_tests`, `rc_capture_preparation`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/capture_rc_preparation.json](../reports/capture_rc_preparation.json)<br>[reports/capture_rc_rendering.json](../reports/capture_rc_rendering.json) | 無音でも得点/奥義ログ/会話/選択をテキスト表示。球の動きを止める設定を追加し状態/RNG不変、速度/スキップ同値、文字拡大配置を検査。 | 新設定の実描画と実機での重要情報視認は未検証。完成音源/専用演出素材は未制作。設定は起動中のみ保持。 演出簡略の操作は実装済み。最終視認性を司令塔の撮影で確認する。素材未制作を完成扱いしない。 |

## AC 個別対応

| ID・要件 | 判定 | 実装箇所 | 検証段階・証拠 | 確認した範囲 | 残件・最終判断 |
|---|---|---|---|---|---|
| AC01 C01〜C30が30名、対象はC02〜C25の24名、自校12・他校10・マネ2となる。 | PASS | [data/characters.json](../data/characters.json)<br>[game/src/infrastructure/master_data.gd](../game/src/infrastructure/master_data.gd) | `input_validation_run`, `data_sync_check`, `m3_data_validation`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json) | C01〜C30の30名、C02〜C25の24対象（自校12・他校10・マネ2）。48系統・53関係・24奥義・513イベントを維持。 | 人物・本文・画像とゲーム計算/保存コード167ファイルを開始時SHAと照合。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC02 指定の氏名・読みが一致し、r01〜r53の53件を保持。旧名は移行・履歴以外へ表示されず、候補ペア等を初期の確定事項にしない。 | PASS | [data/characters.json](../data/characters.json)<br>[data/relationships.json](../data/relationships.json)<br>[game/src/infrastructure/master_data.gd](../game/src/infrastructure/master_data.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `input_validation_run`, `story_validation`, `art_validation`, `m4_evidence`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/story_validation.json](../reports/story_validation.json)<br>[reports/art_validation.json](../reports/art_validation.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json)<br>[docs/STATE.md](../docs/STATE.md) | 指定氏名・読み・字形とr01〜r53の参照を検査。人物IDで結合し、候補関係を初期成立扱いしない。第7ラン原稿検収後の本文SHA不変。 | 新レイアウトの字形目視は撮影引継ぎ。フォント収録とテキスト検査は自動実行。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC03 大会・引退・卒業の順が成立し、翌3月末に一度だけ年度の結末が出る。 | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd)<br>[game/src/domain/game_state.gd](../game/src/domain/game_state.gd) | `m2_tests`, `m3_tests`, `m4_tests`, `m4_evidence`<br>[reports/m2_playthroughs.json](../reports/m2_playthroughs.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json) | 4/1の新規Sessionから365日を通常コマンドで進行。大会・夏固定・引退・卒業・年度末一回の終章を確認。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC04 両方が1回実行され、日付は1日だけ進む。 | PASS | [game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd)<br>[game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd) | `m1_tests`, `ui_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 行動と練習の別入力、未確定拒否、日次トランザクション重複排除。画面を戻っても未確定入力を保持。 | PC合成入力とGodot headless検査。実タッチはAC31に残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC05 対象だけ休養し、予約を日次で編集でき、全員へ誤った負荷を一括適用しない。 | PASS | [game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/domain/training_resolver.gd](../game/src/domain/training_resolver.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd) | `m1_tests`, `ui_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json) | 12名の個別重点・負荷・休養・週予約と再利用。対象別の更新と日次編集を確認。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC06 定義された疲労・戦型補正が適用され、負荷増加が常に得になる挙動にしない。 | PASS | [game/src/domain/training_resolver.gd](../game/src/domain/training_resolver.gd)<br>[game/src/domain/match_simulator.gd](../game/src/domain/match_simulator.gd)<br>[data/balance_defaults.json](../data/balance_defaults.json) | `m1_tests`, `m3_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json) | 能力・疲労・体調・戦型補正、成長上限と負荷、本人練習日数・活動不可者の除外を検査。 | 初期数値バランス。人間の長期プレイによる難易度評価は未実施。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC07 空き枠・場所・競合を示し、代替枠や選び直しにより日付を進められる。 | PASS | [game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/ui/deadline_screen.gd](../game/src/ui/deadline_screen.gd) | `m1_tests`, `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 場所・予定・欠員・優先処理と拒否理由、保留・再開、3日前予告と期限切れ専用通知。期限終了後も日次/交流へ戻れる。 | 固定イベントの全組合せ総当たりではない。期限画面の実描画は引継ぎ。 従来の期限通知未実装を今回解消。FR07/FR32・AC07/AC32/AC33に含め、対象外にはしない。 |
| AC08 打球操作なしで試合が終了し、得点理由と能力・相性を参照したログが残る。 | PASS | [game/src/domain/match_simulator.gd](../game/src/domain/match_simulator.gd)<br>[game/src/domain/match_rules.gd](../game/src/domain/match_rules.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd) | `m1_tests`, `m3_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json) | 打球は能力・状態・相性・保存乱数から自動解決。声援なしでも終局し、得点理由をログ表示。 | 物理的な球のラリー再現は仕様に含めない。ゲームロジックと演出を分離。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC09 2点差、3ゲーム先取、団体3勝を正しく判定。3勝後の対戦を未実施とし、全対戦の勝敗を捏造しない。 | PASS | [game/src/domain/match_rules.gd](../game/src/domain/match_rules.gd)<br>[game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd) | `m1_tests`, `m3_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json) | 10対10からの2点差、3ゲーム先取、団体3勝打切り、残り対戦の未実施扱いを境界検査。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC10 違反箇所を示し、代替選手または規定の棄権へ進める。合法なSとDの重複は許可する。 | PASS | [game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd)<br>[game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/ui/annual_screen.gd](../game/src/ui/annual_screen.gd) | `m1_tests`, `m3_tests`, `ui_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json) | 団体5〜12名登録、重複S拒否、合法なS/D兼任、ペア・欠員・活動不可・交代・棄権、個人登録を検査。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC11 無効時はコストを消費せず、有効な次の得点間で1回だけ実行。CPは0〜5、効果時間と使用回数を守る。 | PASS | [game/src/domain/cheer_resolver.gd](../game/src/domain/cheer_resolver.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd) | `m1_tests`, `ui_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | CP0〜5、得点間、対象・間隔・タイムアウトと使用回数、拒否時の無消費、重複コマンドを検査。 | 本作はラリー操作入力を持たず、声援の受付は得点間。実機操作はAC31に残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC12 操作先は汐風のみ。相手のAI奥義と試合後交流は有効で、関係ルートが自動中断しない。 | PASS | [game/src/domain/cheer_resolver.gd](../game/src/domain/cheer_resolver.gd)<br>[game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `m1_tests`, `m3_tests`, `m4_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | 声援の操作対象は汐風のみ。他校へ介入を拒否し、他校AI奥義と交流・独立R/F進行を保持。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC13 得点、勝敗、資源、疲労が一致。重複得点や乱数の引き直しがない。 | PASS | [game/src/domain/seeded_rng.gd](../game/src/domain/seeded_rng.gd)<br>[game/src/domain/match_simulator.gd](../game/src/domain/match_simulator.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd)<br>[game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd) | `m1_tests`, `m3_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 通常/高速/スキップ・保存復帰で同じ状態/乱数と次の結果。PCのマウス/キーも同じ入力で同一状態。 | ブラウザ実行時の保存復帰はAC38に残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC14 本人固有の奥義が各1種以上あり、役割と効果・発動条件が一致する。 | PASS | [data/skills.json](../data/skills.json)<br>[data/skill_runtime.json](../data/skill_runtime.json)<br>[game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd) | `input_validation_run`, `m1_tests`, `m3_tests`, `m4_tests`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | 24名各本人固有1種、効果・発動条件・費用/回数/支援上限。通常年度の習得/発動証拠を照合。 | 専用カットイン等の完成演出素材は未制作。ロジックの判定と分ける。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC15 同じ性能の奥義を習得でき、告白成功や主対象固定を要求しない。 | PASS | [game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd)<br>[game/src/domain/progression_service.gd](../game/src/domain/progression_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `m1_tests`, `m3_tests`, `m4_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | 絆・信頼・固有課題から習得。恋愛/友情/未固定を条件比較し同じ性能。G・奥義課題・交際を別保存。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC16 Pが適切に変化。勝利数を代用せず、支援の人数・回数上限を守り、非選手が打球しない。 | PASS | [game/src/domain/objective_service.gd](../game/src/domain/objective_service.gd)<br>[game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd)<br>[game/src/domain/skill_service.gd](../game/src/domain/skill_service.gd) | `m2_tests`, `m3_tests`, `m4_tests`<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m3_annual_manager.json](../reports/m3_annual_manager.json)<br>[reports/playthrough_RT25_R.json](../reports/playthrough_RT25_R.json)<br>[reports/playthrough_RT25_F.json](../reports/playthrough_RT25_F.json) | C24/C25の職務Pを仕事記録から評価し勝利数と分離。支援奥義の上限と非選手の公式不出場を確認。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC17 各校AIが育成・出場・奥義を進め、データが自校へコピーされず、公開情報で成長を知れる。 | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd)<br>[game/src/ui/annual_screen.gd](../game/src/ui/annual_screen.gd) | `m3_tests`, `m4_tests`<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m3_annual_normal.json](../reports/m3_annual_normal.json)<br>[reports/m4_independent_paths.json](../reports/m4_independent_paths.json) | 全6校の独立日次、他5校の育成・休養・奥義・登録・5地域予選・全国・秋冬。公開情報で確認可能。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC18 48系統に固有の重要選択・関係の変化・最終章があり、名前だけの差し替えにならない。 | PASS | [game/content/story](../game/content/story)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd) | `story_validation`, `m2_tests`, `m4_tests`, `m4_evidence`<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json)<br>[reports/m2_playthroughs.json](../reports/m2_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json)<br>[docs/STATE.md](../docs/STATE.md) | 24名×独立R/Fの48系統、513イベント。固有重要選択・関係変化・成功終章へ通常年度で到達。第7ラン原稿検収済み本文を保持。 | 全T/P枠の到達判定はFR25に残す。48件のoutlineを本文完成の証拠にしない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC19 確認した1名・1系統が保存され、最高値の人物へ自動変更しない。恋愛選択だけで交際済みにしない。 | PASS | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd)<br>[game/src/domain/game_state.gd](../game/src/domain/game_state.gd) | `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 主対象1名・系統を確認して確定し自動変更なし。恋愛選択と交際acceptedは別状態。9/30期限も検査。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC20 自動で友情クリアにしない。本人同意と友情側条件がある場合のみ移行し、未完でも年間進行する。 | PASS | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd) | `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 告白拒否・本人同意と友情条件・12/31見直し期限・個別未完終章を条件検査。無条件の友情クリアや年途中終了なし。 | 未完・見直しの全入力列を年間完走したわけではない。条件注入試験を通常到達証拠へ算入しない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC21 全員に勝敗非依存の連絡・合宿・再会導線があり、選択した1名の両系統を完走できる。 | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story) | `m2_tests`, `m3_tests`, `m4_tests`, `m4_evidence`<br>[reports/m4_independent_paths.json](../reports/m4_independent_paths.json)<br>[reports/run9_independent/result.json](../reports/run9_independent/result.json)<br>[reports/run9_independent/m4_independent_paths.json](../reports/run9_independent/m4_independent_paths.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json) | 他校10名C14〜C23のR/F全20例で汐風・対象校とも団体全国不出場の通常年度を完走。C14両系統を本ラン補足実行。 | 通常登録・休養・訪問と初期seedによる到達。全国出場/不出場の全登録/乱数組合せの網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC22 3箇所すべてに当該成績の意味が反映される。所属校・種目を混同しない。 | PASS | [game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story) | `m2_tests`, `m4_tests`<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | T4×P3の夏振り返り・秋・終章を含む7場面差分を条件比較。実年度では夏T/P固定と秋冬別保存。自校T/本人P/所属校を分離。 | 条件の組合せ検査と各T/Pの通常年度到達は別。未到達枠はUNRESOLVEDのまま。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC23 P2優先でP1/P0が重複せず、目標は事前表示どおり。マネ成果も記録から再計算可能。 | PASS | [data/objective_runtime.json](../data/objective_runtime.json)<br>[game/src/domain/objective_service.gd](../game/src/domain/objective_service.gd)<br>[game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd) | `m3_tests`, `ui_tests`<br>[reports/m3_objective_boundaries.json](../reports/m3_objective_boundaries.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/ui_tests.json](../reports/ui_tests.json) | 24名の種目・閾値を事前表示。境界直前/到達/超過、P2優先、公式成績・マネ職務からPを再計算。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC24 元の状態を区別し、未出場の敗北・実戦0勝の初勝利等を語らない。 | PASS | [game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd)<br>[game/src/domain/tournament_service.gd](../game/src/domain/tournament_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd) | `m2_tests`, `m4_tests`<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json) | 未出場・実戦0勝・不戦勝・棄権・通常敗退等6区分とマネ職務6状態を本文選択へ反映。未実施の勝敗を捏造しない。 | 全区分を通常年度で発生させた証拠ではなく、条件試験を含む。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC25 有効な状態には適切な結末が1つ。未定義0件。同種目の両校優勝、未対戦の敗戦回想が0件。 | PARTIAL | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/content/story](../game/content/story)<br>[tools/build_content_ledger.py](../tools/build_content_ledger.py)<br>[tools/validate_m4.py](../tools/validate_m4.py) | `content_ledger`, `story_validation`, `m2_tests`, `m4_tests`, `m4_evidence`<br>[reports/ending_ledger.json](../reports/ending_ledger.json)<br>[reports/run9_ending_reachability.json](../reports/run9_ending_reachability.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json)<br>[reports/m2_result_variants.json](../reports/m2_result_variants.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json) | 576名目枠に成功/未完本文を定義。48系統と追加20年度のT/P実到達証拠を別索引で照合。未定義本文0。 | 元台帳の48例に追加年度を結び付け、68名目T/P枠を確認。残る508枠は到達可能/不可能がUNRESOLVED。全有効分岐の証明ではない。 全枠の有効/不可能分類を要件として維持。今回48到達例をもって全分岐検収とはしない。未確定枠の証明が残る。 |
| AC26 ゲームを早期終了せず、夏のT/Pを保持して秋冬実績を別保存する。 | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/result_ledger.gd](../game/src/domain/result_ledger.gd) | `m2_tests`, `m3_tests`, `m4_tests`<br>[reports/m3_annual_both_absent.json](../reports/m3_annual_both_absent.json)<br>[reports/m3_annual_normal.json](../reports/m3_annual_normal.json)<br>[reports/m4_independent_paths.json](../reports/m4_independent_paths.json) | 夏予選・全国敗退後も年度末まで継続。8月末のT/Pを保持し秋冬・年度最終評価を別保存。 | 全入力列・全乱数種の直積網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC27 公式主力から退いてもプロフィール・実績・個別ルートが残る。 | PASS | [game/src/domain/annual_service.gd](../game/src/domain/annual_service.gd)<br>[game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/ui/annual_screen.gd](../game/src/ui/annual_screen.gd) | `m3_tests`, `m4_tests`<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/m3_annual_both_absent.json](../reports/m3_annual_both_absent.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | C02/C03/C04/C16の引退・進路・卒業、公式主力除外と交流/実績/固有ルートの存続。C16現役限定場面の期限も確認。 | 進路希望と全競技成績の全組合せの通常年度網羅ではない。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC28 全状態と乱数・保留イベントが一致し、反映済み効果が二重加算されない。 | PASS | [game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd)<br>[game/src/infrastructure/state_validator.gd](../game/src/infrastructure/state_validator.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd) | `m1_tests`, `m2_tests`, `m3_tests`, `m4_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m2_playthroughs.json](../reports/m2_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json) | 朝・得点間・会話行/選択/応答・ルート/年度末の全状態とRNGを保存復元。20手動/3自動/quick、JSON書出し読込み。開始時実セーブ42件の互換を再検査。 | schema3 / game0.3.0 / profile1 / 本文版/保存先を維持。ブラウザ永続性・容量不足・再起動は未検証（AC38）。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC29 理由を表示し、正常世代と元データを保持。不正内容を実行しない。 | PASS | [game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd)<br>[game/src/infrastructure/state_validator.gd](../game/src/infrastructure/state_validator.gd)<br>[game/src/infrastructure/m2_state_validator.gd](../game/src/infrastructure/m2_state_validator.gd)<br>[game/src/infrastructure/m3_state_validator.gd](../game/src/infrastructure/m3_state_validator.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd) | `m1_tests`, `m2_tests`, `m3_tests`, `pc_tests`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 破損・型不正・不正ID・版不一致を理由付き拒否。元ファイルと正常世代を保持し、JSONをコード実行しない。 | 本ラン前の現行本文版セーブは互換。過去の本文版不一致を自動変換しない既存仕様は保持。ブラウザ障害は未検証。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC30 未読を無断で飛ばさず、回想が現行の能力・日付・成績へ影響しない。閲覧履歴だけ引き継ぐ。 | PASS | [game/src/domain/profile_service.gd](../game/src/domain/profile_service.gd)<br>[game/src/infrastructure/profile_repository.gd](../game/src/infrastructure/profile_repository.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd) | `m2_tests`, `m3_tests`, `rc_capture_preparation`<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/capture_rc_preparation.json](../reports/capture_rc_preparation.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json) | 履歴・既読のみスキップ（選択で停止）・回想、プロフィール独立保存、新規周回は閲覧情報だけ継承。回想前後の状態/RNG不変。 | 新RCの回想/周回の実描画は未検証。通常年度から撮影状態を準備済み。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC31 タップ・通常クリックのみで完了でき、主要ボタンが画面外へ欠けず、ホバーが不要。 | BLOCKED | [game/src/ui/main.gd](../game/src/ui/main.gd)<br>[game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd)<br>[game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd) | `ui_tests`, `pc_tests`, `rc_capture_preparation`<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/capture_rc_preparation.json](../reports/capture_rc_preparation.json)<br>[reports/capture_rc_rendering.json](../reports/capture_rc_rendering.json)<br>[reports/run9_visual_handoff.md](../reports/run9_visual_handoff.md) | 幅360〜430とPCのGodot配置・主要44px以上・合成クリック/キーを検査。390/1280/1920の80撮影状態を準備。 | Xvfbの待受ソケット作成不可。新RCの実描画と実機タッチ/OSキーボードは未検証。旧32PNGは新RC検収に流用しない。 対象外にしない。司令塔が80状態の撮影/目視を実施し、実機タッチで全主要操作を確認する。 |
| AC32 優先順に処理。必要な場面は保留され、次の適切な枠で読める。最終期限に黙って消さない。 | PASS | [game/src/domain/story_resolver.gd](../game/src/domain/story_resolver.gd)<br>[game/src/domain/daily_resolver.gd](../game/src/domain/daily_resolver.gd)<br>[game/src/ui/deadline_screen.gd](../game/src/ui/deadline_screen.gd)<br>[game/src/ui/main.gd](../game/src/ui/main.gd) | `m2_tests`, `m4_tests`, `pc_tests`<br>[reports/m2_tests.json](../reports/m2_tests.json)<br>[reports/m4_all_tests.json](../reports/m4_all_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json) | 大会・奥義・個別会話の優先/保留/繰越、保留操作の自動保存。期限3日前の告知と終了後の専用画面を追加。完了済/等価再配置は除外し通知重複なし。 | 日付・pending_events・story.deferralsの既存保存状態から読み取り専用で生成。通知を閉じても理由は消えない。 AC32「最終期限に黙って消さない」を実装で解決。専用画面通知を未実装のまま先送りしない。 |
| AC33 不可理由と次にできる行動・条件が分かり、未来の結末本文は先に表示しない。 | PASS | [game/src/ui/route_screen.gd](../game/src/ui/route_screen.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd)<br>[game/src/ui/planning_screen.gd](../game/src/ui/planning_screen.gd)<br>[game/src/ui/deadline_screen.gd](../game/src/ui/deadline_screen.gd) | `ui_tests`, `pc_tests`, `m1_tests`<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/m1_tests.json](../reports/m1_tests.json) | CP/絆/予定/目標の不足理由と次の操作、期限後の再開不能理由を表示。未読終章本文や未到達の会話題名を通知へ露出しない。 | Godotノードの内容・配置検査。実描画の視認性はAC36へ残す。 実装・記載範囲の検証を完了。要件を維持する。 |
| AC34 ID重複・参照切れ・条件循環・未収録rID・表示旧名・欠字・素材欠落が0件。 | PARTIAL | [tools/validate_inputs.py](../tools/validate_inputs.py)<br>[tools/validate_story.py](../tools/validate_story.py)<br>[tools/validate_art.py](../tools/validate_art.py)<br>[tools/validate_m4.py](../tools/validate_m4.py)<br>[game/assets/ASSET_MANIFEST.json](../game/assets/ASSET_MANIFEST.json) | `input_validation_run`, `story_validation`, `art_validation`, `art_tests`, `m4_evidence`<br>[reports/input_validation.json](../reports/input_validation.json)<br>[reports/story_validation.json](../reports/story_validation.json)<br>[reports/art_validation.json](../reports/art_validation.json)<br>[reports/art_tests.json](../reports/art_tests.json)<br>[reports/m4_4_all_48_routes.json](../reports/m4_4_all_48_routes.json)<br>[reports/run9_preservation.json](../reports/run9_preservation.json) | 現統合データのID/参照/循環/53関係・旧名・欠字検査、production31画像とGodot復号ピクセル照合PASS。原稿検収済み本文保持。 | 全素材要件の表情差分・体育館以外の背景・CG・奥義カットイン・BGM/SEは未制作。508分岐の到達分類も未完。提供画像の生成サービス/モデル・別途利用条件の証跡は台帳上未提供。 既存素材の参照欠落0と全素材制作済みを区別。原要件9.3の制作範囲を削除せず、未制作を残課題として記録。 |
| AC35 重要情報・得点・選択肢が分かり、設定によって勝敗や進行が変わらない。 | PARTIAL | [game/src/ui/records_screen.gd](../game/src/ui/records_screen.gd)<br>[game/src/ui/match_screen.gd](../game/src/ui/match_screen.gd)<br>[game/src/ui/court_view.gd](../game/src/ui/court_view.gd)<br>[game/src/application/game_session.gd](../game/src/application/game_session.gd) | `m1_tests`, `m3_tests`, `pc_tests`, `rc_capture_preparation`<br>[reports/m1_tests.json](../reports/m1_tests.json)<br>[reports/m3_tests.json](../reports/m3_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/capture_rc_preparation.json](../reports/capture_rc_preparation.json)<br>[reports/capture_rc_rendering.json](../reports/capture_rc_rendering.json) | 無音でも得点/奥義ログ/会話/選択をテキスト表示。球の動きを止める設定を追加し状態/RNG不変、速度/スキップ同値、文字拡大配置を検査。 | 新設定の実描画と実機での重要情報視認は未検証。完成音源/専用演出素材は未制作。設定は起動中のみ保持。 演出簡略の操作は実装済み。最終視認性を司令塔の撮影で確認する。素材未制作を完成扱いしない。 |
| AC36 主要領域44相当以上、本文16相当以上を確認し、色以外の状態表現とスクロール導線がある。 | BLOCKED | [game/src/ui/ui_theme.gd](../game/src/ui/ui_theme.gd)<br>[game/src/ui/main.gd](../game/src/ui/main.gd)<br>[game/src/ui/story_screen.gd](../game/src/ui/story_screen.gd) | `ui_tests`, `pc_tests`, `rc_capture_preparation`, `art_validation`<br>[reports/ui_tests.json](../reports/ui_tests.json)<br>[reports/pc_tests.json](../reports/pc_tests.json)<br>[reports/capture_rc_preparation.json](../reports/capture_rc_preparation.json)<br>[reports/run9_contrast.json](../reports/run9_contrast.json)<br>[reports/capture_rc_rendering.json](../reports/capture_rc_rendering.json)<br>[reports/run9_visual_handoff.md](../reports/run9_visual_handoff.md) | 本文16px以上、主要操作44px以上、通常/大文字、スクロール範囲・戻る・色以外のラベルを構造検査。テーマ文字コントラスト最小5.32:1。 | 新RC80状態のピクセル・顔の欠け・画面端・OS拡大率と実機表示は未検証。GDScript非対応のUIスキャナー0ファイルをPASSにはしない。 NFR01を維持し、撮影と目視・実機確認を司令塔へ引き継ぐ。 |
| AC37 95%応答200ms・日次1秒・通常30fps等の目標に対する実測と未達理由を報告する。 | BLOCKED | [game/project.godot](../game/project.godot)<br>[game/src/ui/main.gd](../game/src/ui/main.gd)<br>[tools/export_web.py](../tools/export_web.py) | `art_validation`<br>[reports/environment_run9.json](../reports/environment_run9.json)<br>[reports/web_export.json](../reports/web_export.json)<br>[reports/run9_visual_handoff.md](../reports/run9_visual_handoff.md) | Godot/テンプレート/OS/ブラウザversion-onlyと配布容量を記録。フレーム描画と処理ロジックを分離。 | 基準スマートフォン・ブラウザで100操作/30日/10試合の応答、30fps、初回/キャッシュ取得量は未測定。Web無圧縮生成物は50MB目標超。 NFR02/NFR03の測定を要件として維持。基準端末を決めて実測し、容量圧縮/分割の必要性を判断。数値目標達成とは報告しない。 |
| AC38 進行と保存が継続。未取得素材では再試行または明示した代替を表示する。 | BLOCKED | [game/src/ui/art_resources.gd](../game/src/ui/art_resources.gd)<br>[game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd)<br>[game/export_presets.cfg](../game/export_presets.cfg) | `art_tests`, `m1_tests`<br>[reports/art_tests.json](../reports/art_tests.json)<br>[reports/native_export.json](../reports/native_export.json)<br>[reports/web_export.json](../reports/web_export.json)<br>[reports/environment_run9.json](../reports/environment_run9.json) | ネイティブ版は必要データ/31画像をPCK内に同梱。画像の欠落/不正型/読込不可で代替を選ぶ処理を検査。 | ブラウザの通信切断・未取得素材・IndexedDB永続保存・容量不足/再起動は未検証。 NFR04とWeb保存保証は対象外に変更しない。実ブラウザで通信断と保存復帰を確認する。 |
| AC39 個人情報・外部アカウント・LLM APIが不要で、初期仕様の範囲外の外部送信がない。 | PASS | [game/src/application/game_session.gd](../game/src/application/game_session.gd)<br>[game/src/infrastructure/master_data.gd](../game/src/infrastructure/master_data.gd)<br>[game/src/infrastructure/save_repository.gd](../game/src/infrastructure/save_repository.gd)<br>[game/export_presets.cfg](../game/export_presets.cfg) | `m1_tests`, `m2_tests`, `m3_tests`, `m4_tests`<br>[reports/run9_network_audit.json](../reports/run9_network_audit.json)<br>[reports/m2_playthroughs.json](../reports/m2_playthroughs.json)<br>[reports/m3_playthroughs.json](../reports/m3_playthroughs.json)<br>[reports/m4_all_playthroughs.json](../reports/m4_all_playthroughs.json) | ゲームにアカウント/個人情報登録/LLM API設定なし。外部通信APIのソース監査とローカル年度/保存試験。 | ブラウザの実通信監視は未実施。起動資産の取得以外の通信コードがないことは静的確認。 実装・記載範囲の検証を完了。要件を維持する。 |

## Run 11 RC2 試作の証拠

| 対象 | 証拠 |
|---|---|
| §h.2-1〜2、§i.6 青春・競技境界 | `tools/validate_youth.py`、`game/tests/youth_runner.gd` |
| §h.2-3〜4 表情・背景 | `tools/validate_expressions.py`、`reports/rc2/run11_art_qa.md` |
| §h.2-5〜8 C05・文化祭・UI | `reports/rc2/youth_runner.json`、`reports/rc2/captures/preparation.json` |
| §h.2-9、§d.3 保存 | `game/tests/migration_runner.gd`、`reports/rc2/migration_replay.json` |
| §h.4 利用者の見た目承認 | 実描画と承認の記録待ち |

復旧時の検査表・実セーブ42件の照合・現行ビルドの証拠は [Run 11 納品報告](../reports/rc2/run11_delivery.md)。実描画は撮影フィクスチャ19状態を [司令塔へ引継ぎ](../reports/rc2/run11_visual_handoff.md)。

### Run 12 — 先行検証

Codex担当。PCの肖像幅検査を全画面・背景・下端メッセージ・中央選択肢へ置換。回想検証で本文と成績差分の間に入る原稿定義済みの差し込みを照合する。

### Run 12 — 画面基盤と保存の統合

全画面ADVと回想再生、タイトル、月・週カレンダー、行動と練習の統合画面、試合の得点帯、ギャラリー、設定と音チャンネルを統合。旧保存は変換候補の検証後に退避し、元データと退避のSHA-256を照合する。3解像度撮影と通し検査を継続。

### Run 12 — 検証中

ソース b345c83 で実描画と回帰を実行中。通常年度m3の3件を再現し、修正後21件PASS。PC個別463件PASS。残る通し検査・個別到達・証拠の確定は reports/rc2/run12_delivery.md に集約。

### Run 12の実行証拠

| 対象 | 判定と証拠 |
|---|---|
| FR30 / AC30 | 回想再生前後の状態を照合し、既読限定時の未読スキップ不可を確認。利用者が「全て」を明示設定すると未読も送る。 [操作と設定の検査](../reports/rc2/run12_verification/ui_footer_probe.log) |
| FR35 / AC31・AC35・AC36 | 合成操作と配置検査はUI 1,131件、PC 463件がPASS。3解像度30状態のネイティブ描画を取得。実機のタッチ・DPIと全11画面への検収は残る。 [撮影一覧](../reports/rc2/captures_run12/rendering.json) |
| FR40 / AC44 | 桜の切り抜き6状態を資産台帳に登録し、照れ・喜び・3人配置を実描画。その他の切り抜き・表情素材は後続。 |
| FR42 / AC46 | BGM・SEの分離、設定再読込とミュートは個別検査PASS。完成音源のループ・重複再生・ミュート復帰の聴取はRun 17。 |
| FR44 / AC48 | schema 3→4の移行48ケース、RC1実保存42件の入力SHA-256と退避・復元を照合。 [移行ケース](../reports/rc2/run12_verification/migration.json) |
| FR45 / AC49 | 既読プロフィールから回想とCGを参照し、未見CGは施錠。プロフィールのschemaは既存の1で回想・CGの解放情報を導出する。schema 1→2移行、素材追加後のCG・音楽検収は未実施。 |
| FR38・FR39 / AC42・AC43 | C05の恋愛・友情・未選択が通常コマンドで年度末到達。交際・相棒とおでかけ固有を各ルートで読了。他対象の新規本文は後続。 [youth結果](../reports/rc2/run12_verification/youth.json) |

### Run 12 — M4完走時のチェックポイント

M4年度経路・条件検査はPASS。検査項目40,250件PASS。通常年度42経路のうち30件は保存済みの最終章から再照合し、12件を現行ソースで通年実行。両校全国不出場の18経路も実行した。各ルートと本文の最終照合は次の m4_evidence で行う。 [M4ログ](../reports/m4_tests.log)

### Run 12 — 最終スイートと納品報告の確定

FR18・FR26・FR27・FR34 / AC18・AC26・AC27・AC34の年度経路証跡として、現行本文と48系統の年度末読了を照合した。両校全国不出場のM4内18経路も通過。 [経路と本文の照合](../reports/m4_4_all_48_routes.json)

FR31・FR35 / AC31・AC36に関連するヘッドレス撮影準備では、390×844の立ち絵が範囲外となりM4の4段階がFAIL。座標の診断と実描画・実機の検証範囲は納品報告を参照。 [最終結果](../reports/checks.json)


## RC2 C05 制服立ち絵

C05制服立ち絵1点の制作証跡。画像を目視し、PNG形式と寸法を確認した。ゲームへの登録および表示の受入判定は未実施。 [C05_uniform_codex.png](../reports/rc2/redesign/C05_uniform_codex.png)


## RC2 海沿いの通学路背景

通学路背景1点の制作証跡。画像を目視し、PNG形式と寸法を確認した。ゲームへの登録および表示の受入判定は未実施。 [BG_SCHOOLROAD_codex.png](../reports/rc2/redesign/BG_SCHOOLROAD_codex.png)


## RC2 C05 制服立ち絵候補

C05制服立ち絵候補の画像確認記録。検証範囲は画像の目視とPNGのコピー照合。ゲーム内表示の受入判定は未実施。 [確認用 PNG](../reports/rc2/redesign/C05_uniform_images26.png)

## RC2 C02〜C04 立ち絵更新

`game/assets/v2/portraits/` の `C02_UNIFORM.png`、`C02_SPORT.png`、`C03_UNIFORM.png`、`C04_UNIFORM.png` を目視確認し、生成元とバイト照合した。全点1024×1536のRGB PNG。C03のポニーテールの先端は画面上端に接している。ゲーム内表示は未検証。


## RC2立ち絵4点（2026-11-19）

立ち絵素材の確認範囲はC05_SPORT、C06_UNIFORM、C06_SPORT、C07_UNIFORMのファイル形式、寸法、全身構図、ポーズ。ゲームの受入試験結果は更新していない。

## RC2 C03・C04・C07競技服とC08制服

`game/assets/v2/portraits/` の C03_SPORT.png、C04_SPORT.png、C07_SPORT.png、C08_UNIFORM.png の全身構図と衣装を目視で確認した。


## RC2 立ち絵4点（2026-11-19）

素材制作の証拠として、game/assets/v2/portraits/ の C08_SPORT、C09_UNIFORM、C09_SPORT、C10_UNIFORM を確認した。各画像は1024×1536のPNG。ゲーム内表示に関する判定は据え置く。


## RC2 C10競技服・C11制服と競技服・C12制服（2026-11-19）

指定4点は生成元とバイト一致し、Pillowで1024×1536のRGB PNGとしてデコードした。全身構図とポーズを目視確認した。C10のラケット下端には薄い型押し風の模様が見える。

## RC2 立ち絵追加

原要件の人物素材とFR34・AC34に関する今回の確認は、C12_SPORT、C13_UNIFORM、C13_SPORT、C01_UNIFORM の外観とPNG整合性に限る。RC1の判定表は維持する。


## 2026-11-19 夕凪高校の立ち絵

素材制作ガイドの人物・衣装差分に対応する4点を `game/assets/v2/portraits/` に配置した。各1024×1536。全身構図と競技用ラケットの利き手を目視確認した。

## RC2 素材の確認記録

C16・C17の制服・卓球ウェア各2枚を `game/assets/v2/portraits/` に追加。4枚のPNG形式と寸法を確認した。ゲーム内での表示と受入条件は未検証。

## 2026-11-19 C18・C19 立ち絵

C18・C19 の制服・競技服の立ち絵4点が game/assets/v2/portraits/ に存在し、1024×1536 の PNG と確認。C19 のブレード裏の指は画像から確認できない。


## 2026-11-19 C20・C21 立ち絵

C20は1024×1536、C21は887×1774。制服・競技服の4点をPNGとして読み込み、全身の構図と、C20は右手、C21は左手でラケットを持つことを目視確認した。ゲーム内表示および受入条件は未検証。

## 2026-11-19 C22・C23 立ち絵

4点とも1024×1536のRGB PNGと確認。全身の構図および競技服版の右手のラケットを目視確認した。ゲーム内表示および受入条件は未検証。


### RC2立ち絵4点

立ち絵の配置先は `game/assets/v2/portraits/`。C24_UNIFORM・C25_UNIFORM・C27_UNIFORM・C26_DEFAULTはいずれも1024×1536のPNGとしてデコードを確認した。

### RC2 立ち絵4点（2026-11-19）

C27〜C30の追加素材について、指定ファイルへの配置、PNG形式、寸法、構図を確認した。ゲーム内での表示試験は未実施。

## 2026-11-19 背景の確認範囲

AC34の素材確認として、体育館（昼・夕）、部室、教室の各PNGの存在、1536×1024の寸法、画像内容を確認した。ゲーム内でのパス解決は未検証。

## 2026-11-19 通学路・市民体育館・自宅居間・合宿体育館

AC34の素材確認として、通学路、市民体育館、自宅居間、合宿体育館のPNGの存在、寸法、内容を確認した。ゲーム内での読み込み・表示は未検証。

## 2026-11-19 遠征宿・県大会・全国大会・春の校門

AC34の素材確認として、指定先の4点が生成元とバイト単位で一致すること、PNG形式、1536×1024の寸法、画像内容を確認した。Godotでの読み込み・表示は未検証。

## 2026-11-19 C05・C06の競技立ち絵

AC34の素材確認として、C05・C06の競技立ち絵を全画素デコードし、生成元と配置先のバイト一致、寸法、ロゴ除去を確認した。
## 2026-11-19 C02の制服表情差分

AC34の素材確認として、C02の制服表情差分5点のPNG形式、1024×1536 RGB、生成元と配置先のバイト一致を確認した。目視では全身の構図と衣装が揃い、一部に前髪の軽微な差分が見られた。

## 2026-11-19 C02の制服表情差分5点追加

AC34の素材確認として、追加表情5点の1024×1536 RGB PNGのデコード、生成元と配置先のバイト一致、表情・制服・全身構図を確認した。前髪には生成による軽微な描き直しがある。ゲーム内の表情切り替えは未検証。


## 2026-11-19 C02 の衣装差分

C02 の衣装差分の証拠は `game/assets/v2/portraits/C02_{CASUAL,YUKATA,JERSEY}.png`。3点とも1024×1536のRGB PNGで、目視とデコードを確認済み。ゲーム内表示の検証記録は未取得。


## 2026-11-19 立ち絵のポーズ差分

立ち絵5点は `game/assets/v2/portraits/` に保存。1024×1536のRGB PNGで、画像データの展開と全身構図を確認した。ゲーム内表示の検証結果は含まない。


## 2026-11-19 C02 春・夏の私服差分

素材確認の証拠は `game/assets/v2/portraits/C02_CASUAL_SPR2.png`、`C02_CASUAL_SPR3.png`、`C02_CASUAL_SUM1.png`。3点ともRGB PNG、1024×1536。ゲーム内表示は未検証。

## 2026-11-19 C02 制服の全身表情差分

素材の確認先は `game/assets/v2/portraits/expr_full/C02_{JOY,FRUSTRATED,UNCERTAIN,SHY,FOCUSED}.png`。5点とも1024×1536のRGB PNG。全身構図を目視し、画像データの展開を確認した。ゲーム内表示は未検証。

### C02 制服の全身表情差分（2026-11-19）

立ち絵素材の追加分は `game/assets/v2/portraits/expr_full/C02_{SMILE,SAD,TEARS,ANGRY,SURPRISED}.png` の5点。全身構図と表情を目視し、PNG形式と寸法を確認した。ゲーム内の受入判定を裏付ける証拠は未取得。

### C02 夏・秋の私服差分（2026-11-19）

確認対象は `game/assets/v2/portraits/C02_CASUAL_{SUM2,SUM3,AUT1}.png`。3点とも全身構図と指定衣装を目視し、PNGの寸法とデコードを確認した。ゲーム内の受入確認は未実施。

### C02 秋・冬の私服差分（2026-11-19）

`game/assets/v2/portraits/C02_CASUAL_{AUT2,AUT3,WIN1}.png` の全身構図と指定衣装を目視し、各画像が1024×1536のPNGとして読み込めることを確認した。


### C02 冬私服差分（2026-11-19）

C02冬私服の素材確認先は `game/assets/v2/portraits/C02_CASUAL_WIN2.png` と `game/assets/v2/portraits/C02_CASUAL_WIN3.png`。確認範囲は画像の外観とファイル形式。


### RC2 イベントCG試作（2026-11-19）

試作CGの画像確認先は [CG_SAMPLE_GYM_SUNSET.png](../game/assets/v2/cg/CG_SAMPLE_GYM_SUNSET.png)、[CG_SAMPLE_FESTIVAL.png](../game/assets/v2/cg/CG_SAMPLE_FESTIVAL.png)、[CG_SAMPLE_NATIONAL_FINAL.png](../game/assets/v2/cg/CG_SAMPLE_NATIONAL_FINAL.png)。ゲーム内表示・解放条件は未検証。


### RC2 C03 全身表情差分（2026-11-19）

確認対象は `game/assets/v2/portraits/expr_full/C03_{JOY,FRUSTRATED,UNCERTAIN,SHY,FOCUSED}.png`。全5点の復号と生成元ファイルとのバイト一致を確認した。ゲーム内表示は未検証。

### RC2 C03 制服の全身表情差分追加（2026-11-19）

対象は `game/assets/v2/portraits/expr_full/C03_{SMILE,SAD,TEARS,ANGRY,SURPRISED}.png`。全点でPNGの復号、1024×1536の寸法、生成物とのバイト一致を確認した。元画像との画素比較では表情領域外にも差があった。

### RC2 C03 春私服3点（2026-11-19）

`game/assets/v2/portraits/C03_CASUAL_SPR{1,2,3}.png` の全3点で、全身構図と衣装を目視確認し、1024×1536のPNGの復号と生成元とのバイト一致を確認した。ゲーム内表示は未検証。


## C03 夏私服 SUM2・SUM3（2026-11-19）

`game/assets/v2/portraits/C03_CASUAL_SUM2.png`（1,530,215バイト）と `game/assets/v2/portraits/C03_CASUAL_SUM3.png`（1,575,786バイト）の衣装・全身構図を目視し、PNGのデコードを確認した。ゲーム内の受入確認は未実施。


## C03 秋私服 AUT1〜AUT3（2026-11-19）

`game/assets/v2/portraits/C03_CASUAL_AUT{1,2,3}.png` は各1024×1536のPNG。サイズは順に1,602,929、1,524,880、1,621,946バイト。画像を目視し、デコードを確認した。ゲーム内表示は未検証。


## Run 13 表示修正（検証）

FR34／AC31・AC35の狭幅表示で、4ルートの立ち絵は演出完了後 x=55.6 px。4段階の結果は reports/rc2/run13_verification/m4_retry.json。


## Run 13 C02・C03（検証）

C02・C03を追加した時点で validate_story.py は546件PASS。新規イベントの到達確認は保留。


## Run 13 C04・C06（検証）

C04・C06追加時点で validate_story.py は566件PASS。

## Run 13 シナリオ量産バッチ1

FR37・AC41 の加算・プレビュー・保存と、個別60本・行事5本の到達を `youth_runner.gd --run13` で確認。3ペアとも25/25・終了0。共有行事を一度ずつ数えた到達は65/65本で、12パスすべて終章読了・保存往復に成功。原因と証跡は `reports/rc2/run13_delivery.md`。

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

DESIGN_V2 §b.1／b.4〜b.6／b.8／c.2／c.4。個別の窓・種別・条件・重要選択効果をC05の試作およびRun 13の構造に合わせた。共有5件は青春カレンダーと照合した。効果の競技処理からの分離を `validate_youth.py` で静的に確認し、読了日・効果のプレビューと適用値・結末・保存はGodotの通常コマンドで確認した。 [65件の時期](../reports/rc2/run14_verification/timing.md)・[到達の集計](../reports/rc2/run14_verification/outcome_checks.log)

## Run 15 本文第1組

C15・C16の20本を収録。近隣校の初回外出はD01／D02。通年試験と本文の確定は後続の節目で記録する。

## Run 15 本文第2組

C17・C18の20本を収録。C18は遠方枠のD09を使用する。


## Run 15 本文第3組

C19・C20各10本と初回外出D09を追加した。共有5本を収録し、おでかけ案内の初回週末と年度アルバムを処理する。時期・推敲・到達検証は後続の節目で記録する。


## Run 15 継続発注の完了

DESIGN_V2 §b・§c の Run 15 対象65本と夏祭り12分岐のIDは納品報告、発動窓は検証用の timing_index.md、通常コマンドからの観測日はペア別 JSON に記録した。 [Run 15 納品報告](../reports/rc2/run15_delivery.md)


## RC2 Run 16 の検証証跡

DESIGN_V2 §b・§cおよびFR18／AC18を補足。RC1の513、個別240、共有20を照合し、対象24名の夏祭り挿入が揃った。FR15・FR16の競技条件と支援役について、追加する選択がフラグだけを設定することと競技処理側の依存制約を静的に確認した。通年10経路の条件・選択・保存・回想と、短景の到達証跡は納品報告から参照できる。 [Run 16 納品報告](../reports/rc2/run16_delivery.md)


## Run 16.5 — 成立窓

FR38の適用対象はC02〜C25。時期照合は reports/rc2/run16_5_verification/timing.md。


## Run 16.5 — 遠方枠

遠方の固有おでかけと短景の競合は reports/rc2/run16_5_verification/outing_decision.md。


## Run 16.5 — 管理ラベル

収録・発動の経路と旧検査の参照は reports/rc2/run16_5_verification/draft.md。


## Run 16.5 — 静的検証

reports/rc2/run16_5_verification/static.log と font.log に記録。


## Run 16.5 — 翠嶺の到達検証

変更前のC18二経路と変更後のC18・C19四経路は reports/rc2/run16_5_verification のログに記録。


## Run 16.5 — 到達検証の完走

筑海・星鳳・汐風・C05の証跡は reports/rc2/run16_5_verification/youth_C20_C21.log、youth_C22_C23.log、youth_C02_C03.log、youth_C05.log に記録。全グループで CONTENT ハッシュが一致し、RUN16.5 PASS failures=0。

## Run 17 — 素材統合着手

v2 素材の検証は Run 17 の個別証跡へ記録する。

## Run 17 — 音声

音声設定と再生指定を接続。音源の聴取は素材納入後。

## Run 17 — CG 表示

FR30・AC30に関係する CG と回想の証跡には CG01／CG05の実描画、アスペクト比を保持した表示、回想からの再生を記録する。

## Run 17 — 透過スプライト

マスクの透過率と原寸維持を cutouts.json、描画時の切り抜き利用を rendering.json に記録する。

## Run 17 — 描画証跡

FR31・AC31の画面配置と Run 12 境界回帰は reports/rc2/run17_verification/rendering.json と PNG で確認。

## Run 17 — 表情インポート

表情250点の Godot インポートは reports/rc2/run17_verification/import_expressions.log に記録。

## Run 17 — 最終証跡

FR30・AC30のCG解放とFR31・AC31の指定サイズの画面配置を、素材ランナー・UIランナー・実描画で確認。FR35・AC35に関係する音声設定とファイル未配置時のキュー動作を確認。実音とWeb・スマートフォン実機は未検証。既存の年度進行・到達証跡は維持。

## Run 18 — 中断からの再開

FR30／AC30、FR41／AC45の共通CGを既存場面に割り当てた。新CGの表示と閲覧履歴による解放は個別検査へ追加した。静的検査の残存ログは773イベント、youthマスターと競技参照、同期21ファイルのPASSを記録している。

FR43／AC47に対し、指定11画面を3解像度で実描画。FR41／AC45とFR45／AC49の全国集合写真はT2・T3のみ表示し、回想の成績で解放する。実機タッチ・操作領域の全件測定は引き続き未検証。

FR25／AC25の追加証跡としてT0/P0のC14友情（汐風・夕凪の全国不出場、および県個人戦敗退）を確認。AC52のWindows ZIPはCRCとSHA-256を記録。Webの実行は空白画面でFAIL、保存操作はBLOCKED。ローカルのHTTP取得とWebGL起動はログに保持した。

追加のFR25／AC25証跡はC06恋愛のT2／P2。全国出場と県個人戦の目標達成を通常コマンドで通過した。

Run 18最終証跡：全48系統の一覧は run18_verification/annual_routes.json（verified 48、pending 0）。CG差し替え後の素材検査は art_runner_final.log（1,741項目PASS）。AC52の最終ZIPはSHA-256 `2ab0f8ee2f7a1a34937974e0fcbd6e1683a049115bd16c3d8e459526a08f440c`、配置後の再照合は windows_sha256_check.log でOK。

## RC3 表現層

| 設計項 | 実装・検証 |
|---|---|
| 1〜3 | `main.gd`、`story_screen.gd`。入力ガード、本文の▼、全文表示からのオート待機は `rc3_ui_runner.gd` で検証する。 |
| 4〜7 | `main.gd`、`story_screen.gd`。カードと会話の実描画を3解像度で取得。 |
| 8〜10 | `story_screen.gd`、`ui_theme.gd`、`front_screen.gd`。選択肢、ホーム、タイトルの実描画を3解像度で取得。 |

[実描画画像](../reports/rc3/captures/)・[検証台帳](../reports/rc3/VERIFICATION.md)

RC3の演出ONで既存UI 241配置・1,149項目、会話の回帰25項目がPASS。Linux実描画15枚とChromiumの会話完走を記録した。原要件の年間到達はRC2の同一データ・ドメインコードの48系統記録を照合し、RC3での再試験は検証台帳で別途集計する。

## RC3の検収証跡

会話入力・文字表示・演出設定・画面配置は [RC3検証台帳](../reports/rc3/VERIFICATION.md) と [実描画キャプチャ](../reports/rc3/captures/) に記録した。48系統のRC2到達証跡とRC3再実行は台帳で個別に追跡する。

## RC3 中断後の検収

Youthの通常年度と操作差替え年度を現行版で確認。通常訪問と差替え3ケースで競技記録、能力、乱数等の7項目のハッシュが一致した。 [差替え検証](../reports/rc3/verification/youth-swap.json)

## RC3 年間到達の確定

固定シード20261111で現行版48系統を実行し、年度末の成功終章とセーブ往復を確認した。 [到達台帳](../reports/rc3/verification/route_inventory.json)

## RC3の検収完了

旧M4の通常42系統と両校不出場18年度に合格。旧M2の6系統と合わせて通常48系統の読了を現行原稿に照合した。 [RC3最終報告](../reports/rc3/FINAL.md)
