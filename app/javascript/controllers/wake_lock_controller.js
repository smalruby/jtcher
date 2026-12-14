import { Controller } from "@hotwired/stimulus"

// 暗記カードの間、画面を消さない(Screen Wake Lock API)。
// 使えるのは安全な接続(https か localhost)だけ。スマホから IP アドレスの http で開くと使えないので、そのことを出す(docs/adr/0005)。
export default class extends Controller {
  static targets = ["note"]

  connect() {
    if (!("wakeLock" in navigator)) {
      this.showNote("画面を消さない機能はこの接続では使えません。スマホの自動ロックを長めにしてください")
      return
    }
    this.onVisible = () => { if (document.visibilityState === "visible") this.request() }
    document.addEventListener("visibilitychange", this.onVisible)
    this.request()
  }

  disconnect() {
    document.removeEventListener("visibilitychange", this.onVisible)
    this.lock?.release()
    this.lock = null
  }

  async request() {
    try {
      this.lock = await navigator.wakeLock.request("screen")
    } catch {
      this.showNote("画面を消さない機能を使えませんでした。スマホの自動ロックを長めにしてください")
    }
  }

  showNote(text) {
    if (!this.hasNoteTarget) return
    this.noteTarget.textContent = text
    this.noteTarget.hidden = false
  }
}
