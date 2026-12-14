import { Controller } from "@hotwired/stimulus"

// 選んだらすぐ送る(設定のラジオボタンなど)。送った結果は Turbo Frame が受け取る
export default class extends Controller {
  submit() { this.element.requestSubmit() }
}
