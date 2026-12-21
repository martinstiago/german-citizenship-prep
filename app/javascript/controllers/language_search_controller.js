import { Controller } from "@hotwired/stimulus"

// Filters the language list while typing; Enter takes the first match. Without JavaScript the whole list is there.
export default class extends Controller {
  static targets = ["input", "item", "group", "empty"]

  connect() {
    this.inputTarget.hidden = false
    // Not on touch screens: the keyboard would cover the suggestions.
    if (matchMedia("(pointer: fine)").matches) this.inputTarget.focus()
  }

  filter() {
    const query = this.normalize(this.inputTarget.value)
    this.itemTargets.forEach((item) => { item.hidden = !item.dataset.search.includes(query) })
    // While searching, only the full list is needed.
    this.groupTargets.forEach((group, index) => {
      group.hidden = (query !== "" && index === 0) || !group.querySelector("li:not([hidden])")
    })
    this.emptyTarget.hidden = this.itemTargets.some((item) => !item.hidden)
  }

  choose(event) {
    event.preventDefault()
    const query = this.normalize(this.inputTarget.value)
    if (query === "") return

    const matches = this.itemTargets.filter((item) => !item.hidden && !item.closest("[hidden]"))
    // A name or code that starts with what was typed beats one that merely contains it.
    const best = matches.find((item) => item.dataset.search.split(" ").some((word) => word.startsWith(query))) || matches[0]
    best?.querySelector("a").click()
  }

  normalize(text) {
    return text.trim().normalize("NFD").replace(/\p{Mn}/gu, "").toLowerCase()
  }
}
