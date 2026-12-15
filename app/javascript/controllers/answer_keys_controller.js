import { Controller } from "@hotwired/stimulus"

// キーボードで答える: Q・W・E で自信、1〜4 で選択肢を押す、Enter で「次へ」。
// 問題は Turbo Frame の中で入れ替わるので、押すたびにいまの画面から探す(ターゲットを持たない)。
export default class extends Controller {
  press(event) {
    if (event.target.closest("input, textarea, select") && !["checkbox", "radio"].includes(event.target.type)) return
    if (event.metaKey || event.ctrlKey || event.altKey) return

    if (/^[qwe]$/i.test(event.key)) {
      this.element.querySelector(`[data-confidence-key="${event.key.toLowerCase()}"]`)?.click()
    } else if (/^[1-4]$/.test(event.key)) {
      this.element.querySelector(`[data-answer-key="${event.key}"]`)?.click()
    } else if (event.key === "Enter") {
      const next = this.element.querySelector("[data-answer-keys-next]")
      if (next) { event.preventDefault(); next.click() }
    }
  }
}
