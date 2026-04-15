import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab"]
  static classes = ["active", "inactive"]

  select(event) {
    this.tabTargets.forEach(tab => {
      if (tab === event.currentTarget) {
        tab.classList.remove(...this.inactiveClasses)
        tab.classList.add(...this.activeClasses)
        tab.setAttribute("aria-current", "page")
      } else {
        tab.classList.remove(...this.activeClasses)
        tab.classList.add(...this.inactiveClasses)
        tab.removeAttribute("aria-current")
      }
    })
  }
}
