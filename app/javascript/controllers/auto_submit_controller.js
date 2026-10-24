import { Controller } from "@hotwired/stimulus"

// Submits the form after the user stops typing or changes a select. Progressive enhancement only:
// without JS the form still submits via its button.
export default class extends Controller {
  static values = { delay: { type: Number, default: 250 } }

  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.element.requestSubmit(), this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
