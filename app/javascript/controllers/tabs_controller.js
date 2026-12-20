import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "panel"]

  select(event) {
    const selectedTab = event.currentTarget

    const panelId = selectedTab.getAttribute("aria-controls")

    this.tabTargets.forEach((tab) => {
      const isSelected = tab === selectedTab

      tab.setAttribute("aria-selected", String(isSelected))
    })

    this.panelTargets.forEach((panel) => {
      panel.hidden = panel.id !== panelId
    })
  }
}
