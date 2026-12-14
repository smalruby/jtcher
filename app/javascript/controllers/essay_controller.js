import { Controller } from "@hotwired/stimulus"

// 論述: 字数を数える(空白と改行は数えない)。300〜400 字の外は赤。変わっていたら 30 秒ごとに残す(フォームを送る)
export default class extends Controller {
  static targets = ["body", "count"]
  static values = { min: Number, max: Number }

  connect() {
    this.dirty = false
    this.update()
    this.timer = setInterval(() => this.autosave(), 30000)
  }

  disconnect() { clearInterval(this.timer) }

  changed() {
    this.dirty = true
    this.update()
  }

  update() {
    this.bodyTargets.forEach((body, i) => {
      const n = body.value.replace(/\s/g, "").length
      const el = this.countTargets[i]
      el.textContent = `${n} 字`
      el.classList.toggle("text-ng", n > 0 && (n < this.minValue || n > this.maxValue))
      el.classList.toggle("text-ok", n >= this.minValue && n <= this.maxValue)
    })
  }

  autosave() {
    if (!this.dirty) return
    this.dirty = false
    this.element.requestSubmit()
  }
}
