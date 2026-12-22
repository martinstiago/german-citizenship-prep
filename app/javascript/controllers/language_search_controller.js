import { Controller } from "@hotwired/stimulus"

// Filters the language list while typing; Enter takes the first match. Without JavaScript the whole list is there.
export default class extends Controller {
  static targets = ["search", "input", "item", "group", "empty"]

  connect() {
    this.searchTarget.hidden = false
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
    // Enter that only confirms text being composed (Chinese, Japanese, Korean input) picks nothing.
    if (event.isComposing || event.keyCode === 229) return
    event.preventDefault()
    const query = this.normalize(this.inputTarget.value)
    if (query === "") return

    const matches = this.itemTargets.filter((item) => !item.hidden && !item.closest("[hidden]"))
    // The language code itself first ("es" is Spanish, not Esperanto), then a name starting with what was typed.
    const best = matches.find((item) => item.dataset.code === query) ||
      matches.find((item) => item.dataset.search.split(" ").some((word) => word.startsWith(query))) || matches[0]
    best?.querySelector("a").click()
  }

  normalize(text) {
    return text.trim().normalize("NFD").replace(/\p{Mn}/gu, "").toLowerCase()
  }
}
