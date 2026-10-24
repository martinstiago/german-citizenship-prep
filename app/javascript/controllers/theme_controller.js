import { Controller } from "@hotwired/stimulus"

// Switches between light and dark by toggling .dark on <html>, and remembers the choice.
export default class extends Controller {
  toggle() {
    const dark = document.documentElement.classList.toggle("dark")
    localStorage.setItem("theme", dark ? "dark" : "light")
  }
}
