# M1実装とAPI

Godot 4.7.2 / GDScript / Compatibility。起動・操作は `../release/README.md`。

| 境界 | ファイル | 責任 |
|---|---|---|
| 入力 | `../data/`、`../tools/sync_data.py` | 正本からJSONとハッシュを決定的に生成 |
| マスター | `src/infrastructure/master_data.gd` | 生成物のハッシュ確認とID結合。氏名で結合しない |
| 状態 | `src/domain/game_state.gd` | 全22選手、24対象の関係・奥義課題・G・交際・T/Pを分離 |
| 日次 | `src/domain/daily_resolver.gd` | 行動と練習、主要/夜枠、適用済み日次・効果ID |
| 成長 | `src/domain/training_resolver.gd` | balance_defaultsの小数成長、疲労、休養、派生安定性 |
| 試合 | `src/domain/match_simulator.gd`、`match_rules.gd` | 得点1回につき乱数1回。デュース、サーブ、3ゲーム先取 |
| 声援 | `src/domain/cheer_resolver.gd` | 得点間、対象、CP、2得点間隔、効果期限 |
| 記録 | `src/domain/result_ledger.gd` | 実戦/不戦/控え/欠場/未出場/棄権を保持。マネ競技記録を拒否 |
| コマンド | `src/application/game_session.gd` | 日付・revision・コマンドID確認、複製状態への適用、失敗時の原状維持 |
| 保存 | `src/infrastructure/save_repository.gd`、`state_validator.gd` | JSON検証、2MB上限、原子的置換、前世代、破損元の保持 |
| 表示 | `src/ui/` | 画面別モジュールと図形描画。コアへコマンドを送る |

## コマンドの呼び方

`Session.new(master, seed)` で作成し、`session.command(kind, payload)` が返すコマンドを `session.dispatch(command)` へ渡します。戻り値は `{ok, error? , duplicate?}`。同じIDは再実行しません。古い日付・revisionや不正入力は状態・ログ・乱数を変更しません。UIのボタンは描画時のコマンドを保持します。

通常の順序:

```text
plan_actions({actions:["analyze"], night:"journal"})
plan_training({primary:"TR_BASIC", secondary:"TR_REVIEW", intensity:"normal", rest_ids:[], focus:{}})
resolve_day → daily_result → next_day
4/7のみ: resolve_day → match_ready → start_match → point / cheer → match_result → next_day
```

休日は主要行動が2件です。`reserve_week`は練習を7日分予約し、`copy_plan`は前日の練習のみを複製します。画面を離れても編集中の選択はメモリーに保持します。保存に入るのは確定済み計画です。

試合は得点単位で原子的に計算します。ラリーは最後の確定ログの図形演出であり、打球ごとの計算段階はありません。声援選択では自動進行タイマーを止めます。速度変更は次のコマンドを送る間隔だけを変えます。`_process`は図形の位置だけを更新します。自動保存は確定した得点間で行い、復元直後は停止状態から再開できます。

## 記録の実装範囲

練習試合は `practice_records` のみに追加します。T/PはM1の通常プレイでは `null`（未判定）です。

`record_team_summary`は汐風団体の確定根拠を受けてTを保存し、`record_personal_evaluation`は将来の人物別判定器からP1/P2達成状態と根拠を受け取る**記録API**です。全24名の目標を自動評価する判定器ではありません。`freeze_summer`は8/31に全24名とTが判定済みであることを検証し、以降の変更を拒否します。テスト内の夏の成績は合成入力であり、年間の操作による到達証拠に数えません。

`route_foundations.json`は48系統の所有者・技能・成果目標・連絡経路の設計上の接続です。本文・イベント実行・告白・友情成立・奥義習得・結末の完成や到達を意味しません。

## 保存と後続実装

JSONは整数と浮動小数を区別せず読むため、比較テストは数値を正規化して全状態を照合します。小数の桁落ちを避けるため `JSON.stringify(..., full_precision=true)` を使用します。乱数は31bit Park-Millerで、初期seed・現在state・positionと方式名を保存します。

保存スキーマ1、ゲーム版0.1.0、変換マスター全体のハッシュが一致する保存だけを読めます。M2で状態を増やすときは `game_state.gd`、`state_validator.gd`、移行方針、往復試験を統合責任者が一緒に更新してください。台詞や保存文字列をコードとして評価しません。

手動20枠・オート3枠・quick枠を保存APIが扱います。quickの画面操作、イベント途中の会話保存、周回プロフィールは後続です。ブラウザ上のIndexedDB同期と容量不足時の挙動は未検証です。

## 検証

`tests/test_runner.gd`はロジック・保存・記録と7日の合法コマンド経路、`tests/ui_runner.gd`はSubViewport内のControl配置と合成ポインター入力を検査します。UIテストは画面の実描画・実タッチの証拠にはしません。`?qa`（Web）または `--ui-test` のときだけ、UI操作点の診断情報を出せます。通常起動には診断表示を出しません。
