---
status: 採用
date: 2026-12-14
---

# 画面は Turbo で部分書き換えする(Turbo の見本にする)

## 決定

* 画面は Turbo Drive・Turbo Frames・Turbo Streams で作り、小さな画面でもできるだけ使う。どこで何を使ったかは README の表とコメントに書く。
* 新しい操作は、まず Frame(枠の中の移動・遅れて読み込む)か Stream(応答で複数か所を書き換える、broadcast)で書けないか考える。
* JavaScript(Stimulus)は Turbo で済まないところ(キーボード操作、パスキー、画面を消さない Wake Lock など)だけにする。
