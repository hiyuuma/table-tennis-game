# 管理ラベルの確認

対象はC05のDATE_R/F_01・02、LOVER_01〜03、BUDDY_01〜03と、共有のEV_SEASON_08・09・11の計13件。

MasterData.load_all は原稿ハッシュとID重複を確認し、全レコードをイベント索引に収録する。StoryResolver.eligible は日付、前提条件、相手、相対日等で判定する。ゲーム実装に content_status の参照はなく、収録・発動とも draft で変わらない。validate_story と validate_youth の旧検査だけがこの13件の draft を明示的に求めていた。13件を integrated に揃え、検査も同じ条件に変更した。C05の通年2経路で個別10本と共有3本を回帰確認する。
