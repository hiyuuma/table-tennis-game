"""Update the established repository handbooks after the six-owner gate."""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
assert len(json.loads((ROOT/'reports/m4_2_authoring/production.json').read_text()))==6
p=ROOT/'README.md';s=p.read_text();start=s.index('## 第4ラン M4-1の実装');end=s.index('以下は元の入力パックの説明を保持したものです。',start)
s=s[:start]+'''## 第5ラン M4-2の実装（2026-11-12）

`game/` はGodot 4.7.2製です。既存の本文とM3の24奥義・成果評価・6校の年間進行・大会・回想を使い、C09・C10・C11・C12・C13・C15の恋愛と友達、12系統を追加しました。合計15名30/48系統・322イベント。残り9名18系統、完成絵・音は未制作です。起動・操作は [release/README.md](release/README.md)、検証と引き継ぎは [docs/STATE.md](docs/STATE.md) を参照してください。

今回のローカル成果物は `release/table-tennis-m4-2-web.zip` と `release/table-tennis-m4-2-source.zip`。ハッシュは `reports/web_export.json`・`reports/source_archive.json`、検査対象ソースは `reports/checks.json` で特定します。旧ZIPとMuseのM3/M4-1実描画証拠は保持しています。`PACKAGE_MANIFEST.json` は元の入力パックの記録です。新規本文と修正したホームの撮影は準備まで。実描画はMuseへ引き継ぎ、ブラウザ実行・保存永続性・実機は未検証です。コミット待ち、公開・pushなし。

'''+s[end:];p.write_text(s)
p=ROOT/'game/README.md';s=p.read_text();end=s.index('| 境界 |')
s='''# M4-2の本文統合と既存API

Godot 4.7.2 / GDScript / Compatibility、ゲーム0.3.0。起動と画面操作は `../release/README.md`。既存9名にC09・C10・C11・C12・C13・C15を追加し、本文は15名30/48系統・322イベント。残るC16〜C23・C25の9名18系統は未制作。技能・成果・保存の既存APIを維持する。

'''+s[end:]
s=s.replace('196イベントの正本','322イベントの正本').replace('M2の64イベントは保持','M4-1までの196イベントは保持').replace('本文のある9名','本文のある15名').replace('通常コマンドで12年度','通常コマンドで24年度')
s=s.replace('## 回想と保存','''`encounter.Cxx.Cxx` は既存の実対戦記録だけを読む本文条件。本人と相手が別サイドで実際に出場した試合から、勝利・敗戦・両方・未対戦を判別する。公式戦の集計勝数、不戦、ダブルスの同じペアは特定相手との勝敗へ変換しない。状態・乱数・保存領域を変更せず、C15と莉緒の対戦差分に使う。

## 回想と保存''')
start=s.index('`python3 tools/capture_m4.py --prepare-only` は12系統')
s=s[:start]+'''`python3 tools/capture_m4.py --prepare-only` はM4-1の12終章、`python3 tools/capture_m4.py --prepare-only --batch m4-2` はM4-2の新12終章と初期ホームを、それぞれ390×844と1280×720で準備する。終章の入力は実年度中の保存 `reports/m4_capture_RTxx_R/F.json`。ホームは新規Sessionの初期状態で、年度到達とは分けて記録する。

実描画はMuseが `python3 tools/capture_m4.py --batch m4-2` を実行し、`reports/screenshots_m4_2/` へ保存する。省略時は既存M4-1の撮影。今回のCodex作業ではPNGを取得しない。M4-1までの実描画検収を、新本文の実描画検証へ代用しない。

`m4_runner.gd` はC15の追加R/Fも、両校が夏の団体全国へ出場しない方針で365日進める。通常の登録・練習・交流コマンドと初期seedだけを使い、結果や能力を注入しない。記録は `reports/m4_independent_paths.json`。通常24年度と96保存の集計とは別に記録する。

`annual_rules.owners` は本文のある15名、`evaluation_owners` は全24名。各人物の本文・推敲・R/F到達まで1名ずつ完成させて台帳を進める。48系統・53関係は維持する。`reports/m4_authoring/` と `reports/m4_2_authoring/` のCxx.pyは初稿の履歴であり、推敲後の正本へ再実行しない。最終全検査は `python3 tools/run_checks.py`、同じソースで検査が中断した場合の段階再開は `--resume`。最新の結果と制限は `../docs/STATE.md`。
''';p.write_text(s)
p=ROOT/'release/README.md';s=p.read_text();end=s.index('## 起動')
s='''# 卓球部育成ゲーム・第5ラン M4-2

Godot 4.7.2製の育成ADVです。C02〜C15とC24の15名に恋愛と友達、計30系統の本文があります。今回、今津千歌音・久寿川すず・深江こはる・桜川ひなた・武庫川なぎさ・雨宮結衣の12系統を追加しました。澪・めぐみ・琴子には個別の進路と卒業場面があります。24名の奥義と成果評価、6校の年間進行、大会、回想は既存の仕組みを継続しています。残り9名18系統、完成絵・音は未制作です。

'''+s[end:]
s=s.replace('上記9名','上記15名').replace('9名の個別本文','15名の個別本文').replace('他の15名の概要','他の9名の概要').replace('M3を含む別コンテンツ版','M4-1を含む別コンテンツ版')
start=s.index('今回の12系統は `reports/m4_all_playthroughs.json`')
s=s[:start]+'''新12系統とM4-1の12系統は `reports/m4_all_playthroughs.json`、原稿と推敲・到達の照合は `reports/m4_evidence.json`。M2既存6系統は `reports/m2_playthroughs.json`、年間3パターンと奥義到達は `reports/m3_playthroughs.json` を参照してください。新12終章とホームの撮影準備は `reports/capture_m4_2_preparation.json`、推敲は `reports/story_review/Cxx/`。実描画はMuseへ引き継ぎます。現在の制限と次ランへの引き継ぎは `docs/STATE.md`、APIと撮影手順は `game/README.md` に記録しています。

Windows Desktop／Linuxのプリセットは保持しています。既存の試作バイナリと本ランのWeb/ソースZIPは版が異なります。ネイティブ版の正式梱包は最終ランです。
''';p.write_text(s)
print('README, game/README and release/README updated')
