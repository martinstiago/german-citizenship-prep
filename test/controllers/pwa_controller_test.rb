require "test_helper"

class PwaControllerTest < ActionDispatch::IntegrationTest
  test "manifest describes an installable app" do
    get pwa_manifest_url(format: :json)
    assert_response :success

    manifest = response.parsed_body
    assert_equal "Einbürgerungstest Trainer", manifest["name"]
    assert_equal "/", manifest["start_url"]
    assert_equal "standalone", manifest["display"]
    sizes = manifest["icons"].pluck("sizes")
    assert_includes sizes, "192x192"
    assert_includes sizes, "512x512"
    assert_includes manifest["icons"].pluck("purpose"), "maskable"
  end

  test "manifest icons exist" do
    get pwa_manifest_url(format: :json)

    response.parsed_body["icons"].each do |icon|
      assert Rails.public_path.join(icon["src"].delete_prefix("/")).exist?, "#{icon["src"]} is missing in public/"
    end
  end

  test "service worker is served as javascript" do
    get pwa_service_worker_url, headers: {"Accept" => "*/*"} # what browsers send for a service worker script
    assert_response :success
    assert_match %r{javascript}, response.media_type
    assert_includes response.body, "addEventListener(\"fetch\""
  end

  test "service worker loads with forgery protection on, as in production" do
    ActionController::Base.allow_forgery_protection = true
    get pwa_service_worker_url, headers: {"Accept" => "*/*"}
    assert_response :success
  ensure
    ActionController::Base.allow_forgery_protection = false
  end

  test "manifest and offline page follow the visitor's language" do
    get pwa_manifest_url(format: :json), headers: {"Accept-Language" => "de-DE"}
    assert_equal "de", response.parsed_body["lang"]

    get pwa_service_worker_url, headers: {"Accept" => "*/*", "Accept-Language" => "de-DE"}
    assert_includes response.body, "Keine Verbindung"
  end

  test "every page links the manifest" do
    get root_url
    assert_select "link[rel=manifest][href=?]", pwa_manifest_path(format: :json)
  end
end
