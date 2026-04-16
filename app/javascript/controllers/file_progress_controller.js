import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, terminal: Boolean }
  static targets = ["bar", "text"]

  connect() {
    if (this.terminalValue) return
    this.poll()
  }

  disconnect() {
    this.stopPolling()
  }

  poll() {
    this.timer = setInterval(() => this.fetchProgress(), 2000)
  }

  stopPolling() {
    if (this.timer) {
      clearInterval(this.timer)
      this.timer = null
    }
  }

  async fetchProgress() {
    try {
      const response = await fetch(this.urlValue, {
        headers: { "Accept": "application/json" }
      })
      if (!response.ok) return

      const data = await response.json()
      this.updateProgress(data)

      if (["complete", "partial", "failed"].includes(data.status)) {
        this.stopPolling()
        // Reload the page to show final state
        window.location.reload()
      }
    } catch {
      // Silently ignore fetch errors, will retry on next poll
    }
  }

  updateProgress(data) {
    if (this.hasBarTarget) {
      this.barTarget.style.width = `${data.progress}%`
    }
    if (this.hasTextTarget) {
      this.textTarget.textContent = `${data.progress}%`
    }
  }
}
