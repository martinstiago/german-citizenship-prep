require "test_helper"

# The Hotwire Native apps (native/) wrap these pages: same HTML, native navigation instead of the web header and footer.
class NativeTest < ActionDispatch::IntegrationTest
  NATIVE_UA = {"User-Agent" => "Einbuergerungstest Hotwire Native Android; Turbo Native Android; bridge-components: []"}.freeze

  test "the web header and footer are shown in a browser" do
    get root_path

    assert_select "body > header nav[aria-label='Hauptnavigation']"
    assert_select "body > footer"
  end

  test "the native apps get the page without the web header and footer" do
    get root_path, headers: NATIVE_UA

    assert_response :success
    assert_select "body > header", false
    assert_select "body > footer", false
    assert_select "h1", "Fragen üben"
  end

  %w[android ios].each do |platform|
    test "the #{platform} path configuration is served as JSON with rules" do
      get "/configurations/#{platform}_v1.json"

      assert_response :success
      assert_equal "application/json", response.media_type
      config = response.parsed_body
      assert_kind_of Hash, config["settings"]
      assert config["rules"].all? { |rule| rule["patterns"].is_a?(Array) && rule["properties"].is_a?(Hash) }
      assert_equal false, config["rules"].find { |rule| rule["patterns"] == ["^/mock_test"] }.dig("properties", "pull_to_refresh_enabled")
    end
  end

  test "both platforms share the same rules" do
    android = JSON.parse(Rails.public_path.join("configurations/android_v1.json").read)
    ios = JSON.parse(Rails.public_path.join("configurations/ios_v1.json").read)

    assert_equal android, ios
  end
end
