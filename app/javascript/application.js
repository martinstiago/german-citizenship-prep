// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Progressive enhancement: offline support and installability. Only available on HTTPS or localhost.
// Not inside the Hotwire Native apps: they have their own navigation and caching.
if ("serviceWorker" in navigator && !/Hotwire Native/.test(navigator.userAgent)) {
  window.addEventListener("load", () => navigator.serviceWorker.register("/service-worker").catch(() => {}))
}
