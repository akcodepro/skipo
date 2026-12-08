import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "iphone", "android" ]

  connect() {
    if (this.installed) this.element.hidden = true

    this.handleAppInstalled = () => {
      this.element.hidden = true
    }

    window.addEventListener("appinstalled", this.handleAppInstalled)
  }

  disconnect() {
    window.removeEventListener("appinstalled", this.handleAppInstalled)
  }

  get installed() {
    return window.matchMedia("(display-mode: standalone)").matches ||
      window.navigator.standalone === true
  }

  async install() {
    if (window.skipoInstallPrompt) {
      const promptEvent = window.skipoInstallPrompt

      await promptEvent.prompt()
      await promptEvent.userChoice

      window.skipoInstallPrompt = null
      this.element.hidden = true
    } else {
      const android = /android/i.test(navigator.userAgent)
      this.iphoneTarget.hidden = android
      this.androidTarget.hidden = !android

      this.dispatch("guide")
    }
  }
}
