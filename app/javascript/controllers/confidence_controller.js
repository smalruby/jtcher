import { Controller } from "@hotwired/stimulus"

// 自信(ある / ない / わからない)を選ぶまで、選択肢を押せなくする。ヤマカンで選ばないため(docs/adr/0014)
export default class extends Controller {
  static targets = ["choice", "hint"]

  pick() {
    this.choiceTargets.forEach((b) => { b.disabled = false })
    if (this.hasHintTarget) this.hintTarget.hidden = true
  }
}
