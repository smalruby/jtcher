import { Controller } from "@hotwired/stimulus"

// 文をクリップボードに写す(結果をコピー)。http の IP アドレスなど、使えないときは文を選べる形で出す
export default class extends Controller {
  static values = { text: String }
  static targets = ["button"]

  async copy() {
    try {
      await navigator.clipboard.writeText(this.textValue)
      this.buttonTarget.textContent = "コピーしました"
    } catch {
      const area = document.createElement("textarea")
      area.value = this.textValue
      area.rows = 8
      area.className = "jt-input mt-2 text-small"
      area.readOnly = true
      this.element.append(area)
      area.select()
      this.buttonTarget.textContent = "下の文を選んでコピーしてください"
    }
  }
}
