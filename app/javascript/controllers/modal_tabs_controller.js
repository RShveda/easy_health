import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "panel"]

  connect() {
    this.panelTargets.forEach(panel => {
      if (panel.dataset.defaultHidden === "true") {
        panel.hidden = true
      }
    })
  }

  select(event) {
    const selectedTab = event.currentTarget
    const selectedPanel = selectedTab.dataset.panel

    this.tabTargets.forEach(tab => {
      if (tab === selectedTab) {
        tab.classList.add("border-blue-500", "text-blue-600")
        tab.classList.remove("border-transparent", "text-gray-500")
        tab.setAttribute("aria-selected", "true")
      } else {
        tab.classList.remove("border-blue-500", "text-blue-600")
        tab.classList.add("border-transparent", "text-gray-500")
        tab.setAttribute("aria-selected", "false")
      }
    })

    this.panelTargets.forEach(panel => {
      panel.hidden = panel.id !== selectedPanel
    })
  }
}
