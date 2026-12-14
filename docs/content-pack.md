# 教材パックの形

ディレクトリ 1 つ(運ぶときは tar.gz)。見本は `db/sample_content/`。

| ファイル | 中身 |
|---|---|
| `manifest.json` | `version`(版。記録に残る)など |
| `slots.json` | 本番の 20 問の枠: `number`、`name`、`chapters`(対応する章)、`prior`(記録がないときの正答の見込み 0〜1) |
| `chapters.json` | 章: `number`、`name`、`slots`、`field`(`teaching` 教職に関する科目 / `info` 教科「情報」に関する科目。出題の順番の設定で使う) |
| `questions.json` | 問題: `key`(変えない。見本は sample-、問題集は book- で始める)、`source`(book・r6 など)、`chapter`、`slots`、`position`、`stem`(``` で囲むとコードとして表示)、`choices`(ア〜エ)、`answer`、`explanation`、`tags` |
| `cards.json` | 暗記カード: `key`、`chapter`、`slot`、`position`、`front`、`back`、`questions`(関係する問題の key) |
| `notes/<key>.md` | ノート。1 行目の `# 見出し` が題。key が `chNN-` で始まると、その章のノート |

取り込み: `bin/rails content:import[DIR]`。何度やっても同じ結果になり、学習の記録は消えない。
