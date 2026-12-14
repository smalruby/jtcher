import { Controller } from "@hotwired/stimulus"

// 暗記カードの答えを出す時間。
// はじめの 5 秒は叩けない(表をきちんと読む)。そのあと 10 秒数えて、叩かなくても答えを出す。叩けばすぐ出す。
// 答えを出すのはチェックボックス(peer)なので、JavaScript が動かないときは、いつでも叩いて出せる。
export default class extends Controller {
  static targets = ["toggle", "hint"]
  static values = { lock: { type: Number, default: 5 }, auto: { type: Number, default: 10 } }

  connect() {
    this.left = this.lockValue
    this.phase = "lock"
    this.toggleTarget.disabled = true
    this.render()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  disconnect() { clearInterval(this.timer) }

  tick() {
    if (this.toggleTarget.checked) return this.stop()
    this.left -= 1
    if (this.left > 0) return this.render()
    if (this.phase === "lock") {
      this.phase = "auto"
      this.left = this.autoValue
      this.toggleTarget.disabled = false
      this.render()
    } else {
      this.toggleTarget.checked = true
      this.stop()
    }
  }

  stop() {
    clearInterval(this.timer)
    this.toggleTarget.disabled = false
  }

  render() {
    this.hintTarget.textContent = this.phase === "lock"
      ? `よく読んで… あと ${this.left} 秒で叩けます`
      : `叩くと答え(${this.left} 秒で自動で出ます)`
  }
}
