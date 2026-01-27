import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["button", "buttonLabel", "spinner"]
    static values = { skeletonHtml: String }

    connect() {
        this.onSubmitEnd = this.onSubmitEnd.bind(this)
        document.addEventListener("turbo:submit-end", this.onSubmitEnd)
    }

    disconnect() {
        document.removeEventListener("turbo:submit-end", this.onSubmitEnd)
    }

    submitStart() {
        this.buttonTarget.disabled = true
        this.buttonTarget.classList.add("opacity-90", "cursor-not-allowed")
        this.spinnerTarget.classList.remove("hidden")
        this.buttonLabelTarget.textContent = "Searching…"

        const frame = document.getElementById("results")
        if (frame && this.hasSkeletonHtmlValue) {
            // Replace frame contents immediately for visual feedback
            frame.innerHTML = this.skeletonHtmlValue
        }
    }

    onSubmitEnd(event) {
        if (event.target !== this.element) return

        this.buttonTarget.disabled = false
        this.buttonTarget.classList.remove("opacity-90", "cursor-not-allowed")
        this.spinnerTarget.classList.add("hidden")
        this.buttonLabelTarget.textContent = "Search"
    }
}
