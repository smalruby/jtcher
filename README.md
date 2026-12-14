# jtcher

高等学校「情報」の教員資格認定試験に向けて、毎日の勉強に使う学習アプリ。名前は「情報Ⅰの先生」= **J**yoho **I** **Teacher** から。

- 朝の問題(PC。キーボードの 1〜4 で答え、Enter で次へ)
- 風呂の暗記カード(スマホ。片手・入力なし・暗い画面)… 作っているところ
- 週テスト・模試・診断、合格率メーター(本番 20 問のうち 12 問以上を取る確率)… 作っているところ

使うのは本人 1 人。記録はサーバーに置き、Mac とスマホのどちらからでも続きができる。

## 問題データについて

**問題集などの教材はこのリポジトリに入れない。** 教材は「教材パック」(問題・暗記カード・ノートの JSON と Markdown)にして非公開の置き場所から取り込む。リポジトリには、仕組みを試すための架空の見本(`db/sample_content/`)だけを置く。コミットの前(pre-commit フック)と CI で `bin/check-private` が鍵や個人情報らしい形を調べ、手元では教材の文の断片(`.private-patterns`、git 管理外)も調べる。教材パックの形は `docs/content-pack.md`。

## Hotwire(Turbo)の見本として

画面の書き換えは Turbo だけで作り、JavaScript(Stimulus)は Turbo では済まないところ(キーボード、パスキー)だけにしている。

| Turbo の機能 | 使っているところ |
|---|---|
| Turbo Drive | 画面の移動とフォーム(始める・終える)。描き直しは morph(`turbo_refreshes_with`) |
| Turbo Frames | 問題の枠 `question`(次へで枠の中だけ入れ替わる)、今日の数字 `today_summary`(`loading: :lazy` で遅れて読み込む) |
| Turbo Streams(応答) | 答えると 3 か所(問題・進み具合・○×の並び)を書き換える。パスキーを消すと行だけ消してお知らせを出す |
| Turbo Streams(broadcast) | スマホで解くと、PC で開いている「今日」の画面が描き直される(`broadcasts_refreshes_to`) |

## 開発

```bash
bin/setup --skip-server
bin/rails db:seed          # 見本の教材と、架空の利用者 ai@example.com(パスワードは tmp/dev_password)
bin/dev                    # http://localhost:3000
bin/rails test
bundle exec standardrb && bin/brakeman --no-pager
bin/check-private --install-hook   # はじめの一度
bin/rails content:import[DIR]   # 教材パックの取り込み(DIR を省くと見本)
EMAIL=... PASSWORD=... NAME=... bin/rails users:create
```

## 毎日使う(手元の Mac で動かす)

試験(2027 年 5 月)までは本番には出さず、手元の Mac で動かす(docs/adr/0005)。

```bash
bin/local import ~/path/to/content   # 教材パックを取り込む(はじめと、教材を直したとき)
bin/local user                       # 使う人を作る(EMAIL / PASSWORD / NAME を環境変数で。はじめの一度)
bin/local                            # 動かす。Mac は http://localhost:3500、スマホは同じ Wi-Fi から http://<Mac の IP>:3500
```

## 見た目

デザインシステム「IT スキルを、教育というフィールドへ」(シアン・ネイビー・ミント、模試と本番だけコーラルオレンジ)。決まりは `docs/design-system.md`、トークンと部品は `app/assets/tailwind/application.css`。

## 技術構成

Rails 8.1 / Ruby 4 / SQLite / Solid Queue・Cache・Cable / Hotwire / Tailwind CSS。いまは手元の Mac で動かす。将来は Kamal で AWS Lightsail(`jtcher.smalruby.app`)に載せる。構成は [n-bato](https://github.com/smalruby/n-bato) にならう。設計の決定は `docs/adr/`。

## ライセンス

MIT
