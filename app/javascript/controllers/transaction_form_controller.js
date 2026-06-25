import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  close(event) {
    if (event.detail.success) {
      this.element.reset()
    }
  }
}
