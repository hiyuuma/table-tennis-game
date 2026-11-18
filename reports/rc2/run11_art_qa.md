# Run 11 フェーズA 素材QA記録（2026-11-18、Muse サブエージェント実施）

生成手段：Muse の画像パイプライン（media.generate_image）。基準画像 `game/assets/portraits/C05.png`（1120×2240、RGB、水彩紙地）を参照に表情編集、背景は docs/04 §5.4 の様式で新規生成。生成サービス／モデルの証跡は提供されなかったため、全素材 `rights_status: pending`（RC1素材と同じ扱い）。

## 表情（C05、5状態×2方式）

| 状態 | 全身編集（expr_full） | 顔パッチ（expr） | 目視QA |
|---|---|---|---|
| JOY | C05_JOY.png（1,755,954 B） | C05_JOY.png（105,738 B） | 閉眼の笑顔。髪・桜ピン・衣装は基準と一致。合格 |
| FRUSTRATED | C05_FRUSTRATED.png（1,782,432 B） | 同（112,384 B） | 眉を寄せ口を結ぶ。涙なし。合格 |
| UNCERTAIN | C05_UNCERTAIN.png（1,781,176 B） | 同（106,894 B） | 眉を上げ口を半開き。ただし**頭の傾き・顔位置が基準とわずかにずれる**。全身版は表情変化として自然だが、パッチ合成では二重の目・眉のゴーストが出た（下記） |
| SHY | C05_SHY.png（1,721,981 B） | 同（116,961 B） | 強い頬の赤み、視線をそらす。合格 |
| FOCUSED | C05_FOCUSED.png（1,752,476 B） | 同（107,914 B） | 眉を下げ口を真一文字。合格 |

- 全身編集版は全て 1120×2240 で基準と同一キャンバス。桜ピンはピンクの桜（RC1実素材の確定形）で全状態に保持。ラケットは左手（利き手一致）、左右反転なし。別人化・小物消失なし。
- パッチ矩形：(355, 210, 640, 465)、285×255、縁24pxぼかし。台帳の `patch_rect` に記録。

## 方式比較（ゲート判断材料）

比較シート：`reports/rc2/expr_method_comparison.png`（左＝中立、中央＝パッチ合成、右＝全身編集）。

- **容量**：全身編集 5点で 8.79MB（PNG）。WebP q88 換算で約175KB／点 → 120状態で約21MB（(f) の目標12MBは超過）。パッチ 5点で 0.55MB（PNG）、WebP換算 約15〜18KB／点 → 120状態で約2MB（目標内）。
- **継ぎ目・位置合わせ**：パッチ合成は、生成側の顔位置が基準と一致した SHY では継ぎ目が目立たなかった。一方 JOY では目の位置差で眉付近ににじみ、UNCERTAIN では顔位置のずれで目・眉が二重になった。AI編集は顔位置を画素単位で保存しないため、パッチ方式は状態ごとに位置合わせの追加工程（手動オフセット調整）が要る。
- **全身編集方式**：切替時に髪・衣装の描画がわずかに変わるが、顔の破綻はない。試作のゲーム実装では全身編集を既定、パッチを台帳フラグで切替可能にする（最終判断はユーザーの見た目承認ゲート）。

## 背景（5場面、全て1920×1280）

| ID | パス | QA |
|---|---|---|
| BG_SHIOKAZE_GYM_EVENING | game/assets/backgrounds/BG_SHIOKAZE_GYM_EVENING.png（3,901,861 B） | 夕日の体育館、窓越しに海。人物・文字なし。合格 |
| BG_SCHOOLROAD | game/assets/backgrounds/BG_SCHOOLROAD.png（3,457,846 B） | 海沿いの道と電柱。合格 |
| BG_COMMUNITY_HALL | game/assets/backgrounds/BG_COMMUNITY_HALL.png（3,234,627 B） | ラウンジ＋自販機＋奥に卓球室。自販機の商品絵は判読可能な文字なし。合格 |
| BG_HOME_LIVING | game/assets/backgrounds/BG_HOME_LIVING.png（3,173,442 B） | 居間・台所、夕方。合格 |
| BG_CLASSROOM | game/assets/backgrounds/BG_CLASSROOM.png（3,577,845 B） | 放課後の教室、黒板は無地。合格 |

画風は水彩で統一。RC1の体育館よりやや描き込みが濃い点はゲートで判断してもらう。

## 台帳

`game/assets/ASSET_MANIFEST.json` に15件を追加（表情10件＝5状態×2方式、背景5件）。(f) §f.9 の追加項目（kind／logical_id／base_asset／method_detail／generator／rights_status／review）つき。合計54件。

## 作れなかったもの

- なし（表情5状態・背景5場面とも生成できた）。CG `CG_C05_LOVER_02` は (h) で任意のため本フェーズでは未制作（ゲート判断材料としては表情比較シートと実描画キャプチャで代替）。
- アイコン4種（旗・ピ
...[truncated 458 chars]