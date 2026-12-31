import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    if (navigator.standalone === true) {
      this.element.removeAttribute("hidden")
    }
  }
}
