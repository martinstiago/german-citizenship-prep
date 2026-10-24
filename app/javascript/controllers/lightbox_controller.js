import { Controller } from "@hotwired/stimulus"

// Opens an image in a native <dialog>. The link still points at the full image, so without JS it just opens the picture.
export default class extends Controller {
  static targets = ["dialog"]

  open(event) {
    event.preventDefault()
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  // A click on the dialog itself (outside the picture) closes it.
  backdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
