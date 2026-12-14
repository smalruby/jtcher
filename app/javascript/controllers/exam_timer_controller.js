import { Controller } from "@hotwired/stimulus"

// 模試・診断の残り時間。0 になったら提出のフォームを送る(確かめのダイアログは出さない)。
// 時間の基準はサーバーの始めた時刻(deadline)なので、読み込み直しても数え直さない。
export default class extends Controller {
  static values = { deadline: String, form: String }

  connect() {
    this.deadline = new Date(this.deadlineValue).getTime()
    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  disconnect() { clearInterval(this.timer) }

  tick() {
    const left = Math.max(0, Math.round((this.deadline - Date.now()) / 1000))
    const h = Math.floor(left / 3600), m = Math.floor(left % 3600 / 60), s = left % 60
    const pad = (n) => String(n).padStart(2, "0")
    this.element.textContent = `残り ${h > 0 ? `${h}:${pad(m)}` : m}:${pad(s)}`
    this.element.classList.toggle("text-ng", left <= 300)
    if (left === 0) {
      clearInterval(this.timer)
      const form = document.getElementById(this.formValue)
      if (form) { delete form.dataset.turboConfirm; form.requestSubmit() }
    }
  }
}
