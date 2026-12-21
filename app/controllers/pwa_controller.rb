# The web app manifest and service worker (app/views/pwa). Our own controller instead of Rails::PwaController, so
# both come in the visitor's language.
class PwaController < ApplicationController
  # Browsers load the service worker as a plain script request, which Rails refuses for JavaScript responses.
  # It holds nothing secret; CSRF protection stays on.
  skip_after_action :verify_same_origin_request, only: :service_worker

  def manifest
    render "pwa/manifest", layout: false
  end

  def service_worker
    render "pwa/service-worker", layout: false
  end
end
