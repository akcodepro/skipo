import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["time"]

  connect() {
    this.updateTime()
    this.interval = setInterval(() => this.updateTime(), 60000)
  }

  disconnect() {
    clearInterval(this.interval)
  }

  updateTime() {
    this.timeTarget.textContent = new Intl.DateTimeFormat("en-GB", {
      hour: "numeric",
      minute: "2-digit",
      hour12: false
    }).format(new Date())
  }
}
