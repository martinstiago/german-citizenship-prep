import { Controller } from "@hotwired/stimulus"

// Keyboard shortcuts for the question card: 1–4 pick an answer, Enter checks it, ←/→ navigate.
// Purely additive: every action is also reachable with the mouse, touch or Tab.
export default class extends Controller {
  static targets = ["previous", "next"]
  static values = { answered: Boolean }

  handle(event) {
    if (event.metaKey || event.ctrlKey || event.altKey || this.typing(event.target)) return
    if (document.querySelector("dialog[open]")) return

    const rtl = document.documentElement.dir === "rtl"
    if (event.key === (rtl ? "ArrowRight" : "ArrowLeft") && this.hasPreviousTarget) return this.visit(this.previousTarget)
    if (event.key === (rtl ? "ArrowLeft" : "ArrowRight") && this.hasNextTarget) return this.visit(this.nextTarget)

    if (this.answeredValue) return

    if (/^[1-4]$/.test(event.key)) {
      const radio = this.element.querySelector(`input[name="answer"][value="${event.key}"]`)
      if (radio) radio.checked = true
    }

    if (event.key === "Enter" && !event.target.closest("a, button")) {
      const checked = this.element.querySelector('input[name="answer"]:checked')
      if (checked) this.element.querySelector("#answer_form").requestSubmit()
    }
  }

  typing(target) {
    return target.closest("input:not([type=radio]):not([type=checkbox]), textarea, select, [contenteditable]")
  }

  visit(link) {
    link.click()
  }
}
