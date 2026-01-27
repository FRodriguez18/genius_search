import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static values = { url: String }

    connect() {
        this.loading = false

        this.observer = new IntersectionObserver(
            (entries) => {
                const entry = entries[0]
                if (!entry?.isIntersecting) return
                this.load()
            },
            { rootMargin: "200px" }
        )

        this.observer.observe(this.element)
    }

    disconnect() {
        this.observer?.disconnect()
    }

    async load() {
        if (this.loading) return
        this.loading = true

        try {
            const response = await fetch(this.urlValue, {
                headers: { "Accept": "text/vnd.turbo-stream.html" }
            })
            const html = await response.text()
            Turbo.renderStreamMessage(html)
        } finally {
            this.loading = false
        }
    }
}
