# M3の画面文言レビュー

対象はM3で追加・変更した日本語の文字列202件。`ui_text.json` にソースのパス・行番号・本文を抜き出し、`source_binding.json` で元ファイルのSHA256を結び付けた。`python3 tools/extract_m3_text.py --check` は抜き出した本文と元ファイルの両方を照合する。M2のシナリオ本文と `reports/story_review/` は変更していない。

[yomiyasu SKILL.md](/home/hatch/.agents/skills/yomiyasu/SKILL.md) のmanual、formal、技術分野、事実回復の規則を参照した。原稿を上から読み、実装と原要件の操作条件を確認してから個別に修正した。機械の候補件数は文章品質の点数ではない。

### 書き直した本文

提出稿は `ui_text.json` と、その抜き出し元の `game/src/`・`data/runtime_rules.json`。元の198件は `original/ui_text.json` に保持した。CLIのlint・全文差分・資料照合・実行記録・最終ハッシュ照合は `ui/` にある。

### 変えたところ

- 交流試合の「空欄を含むペアはシングルスになります」を「双方1名ならシングルス、双方2名ならダブルスです」へ修正。コマンドが双方同人数を要求することを明記した。
- C25の未準備エラーに「事前の準備・分担・引継ぎが必要です」を追加。C24の分析・検証と職務を分けて示した。
- 個別本文のない人物に「この人物の個別本文は未制作です」と表示。システムの利用可否と本文の制作状況を分けて伝える。
- 団体画面に「確定済みの手動オーダーを使います」「未確定の場合は、活動できる選手から自動で起用します」を追加。確定前の選択表示と、実際に使うオーダーの違いを説明した。

### 事実の確かめ

交流試合は `game_session.gd` のpractice_lineupで、両側の人数が等しい1名または2名を受け付ける。C25は `progression_service.gd` のoperations_preparedでequipment・schedule・contacts・delegated・handoverを要求する。団体の自動編成は `tournament_service.gd` のschool_orderがmanualフラグで切り替える。本文未制作の21名を主要ルートとして解禁しないことはstory_resolverと原稿台帳で確認した。これらのコードは `source_binding.json` の照合対象。

差分の意味変化候補51件は、抽出元の行番号移動とJSON内の行の対応付けに伴う候補で、ゲームの条件数値を変更したものではない。全文差分を読み、交流の人数条件を含む上記4点を実装に照合して採用した。資料照合の残り1件は `game/src/domain/story_resolver.gd` という実在パスの追加で、人物名の変更ではない。資料にない15個の数値・パス、確度語の減少候補も、原要件と抜き出しJSONの形式差として確認した。

「〜してください」は不正操作時に次の操作を示す文なので保持した。回想本文の検証や参加者の重複を伝える短いエラー文は、操作結果の説明として保持した。未読スキップの禁止、未制作・未検証の区別を弱める変更は採用していない。

### 確認の記録

- 書き手: 実装担当（指定）／読み手: ゲーム利用者（推定）／場面: 操作説明とエラー表示（推定）
- 実行した検査: lint、diff、資料との照合、最終稿の照合。
- 実行しなかった検査: なし。
- 硬化の検査: 候補なし。
- 勢いの検査: 候補なし。
- 見直し候補: 原文0件 → 最終稿0件（件数は点数ではない。増減は読みやすさの良し悪しを示さない）。

```text
yomiyasu-check: executed via=verify run=20261112T002250Z-fec481e1 attempt=1 final=sha256:0c453c274f13 mode=rewrite doc_type=manual checks=lint,diff,materials meaning_risk=52 replay=skipped
```

提出稿SHA256: `0c453c274f13a24e1b699e17aea1bf25b268d9b05755819a0867c5fc0b224306`。CLIの実行とハッシュ一致は、文章品質の自動合格を意味しない。

操作・API文書の採否と照合は [manuals/review.md](manuals/review.md)、最終STATEなどの引き継ぎ文書は [handoff/review.md](handoff/review.md) に記録した。対象ファイルの一覧は `index.json`。
