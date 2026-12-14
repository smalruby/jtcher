---
status: 採用
date: 2026-12-14
---

# 学習の記録は足すだけ、教材は取り込みで上書き

## 決定

* 学習の記録(StudySession・Attempt・CardReview)は足すだけにする。終わり・取り消しも、出来事の記録(StudySession::End・CardReview::Cancellation)を足して表す。
* カードの次の出番・復習の時期・合格率は、記録から計算する。
* 教材(Question・Card・Note・Slot・Chapter)は教材パックを取り込むたびに `key` で上書きする。パックから消えたものは消さずに `active: false` にする(記録がつながっているため)。記録には、そのとき見た教材の版(`content_version`)を残す。
