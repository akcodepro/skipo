import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    if (this.installed) this.element.hidden = true

    if (!sessionStorage.getItem("installPulsed")) {
      this.element.classList.add("app-header__install--pulse")
      sessionStorage.setItem("installPulsed", "true")
    }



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
      console.log("show the iPhone guide")
    }
  }
}
