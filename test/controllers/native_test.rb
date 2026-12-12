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

  test "native apps step between questions with full replacing visits, browsers swap the frame" do
    question = questions(:general_one)

    get question_path(question)
    assert_select "a[data-turbo-frame=question][data-turbo-action=advance]"
    assert_select "[data-turbo-frame=_top][data-turbo-action=replace]", false

    get question_path(question), headers: NATIVE_UA
    assert_select "a[data-turbo-frame=_top][data-turbo-action=replace]"
    assert_select "form#answer_form[data-turbo-frame=_top][data-turbo-action=replace]"
    assert_select "[data-turbo-frame=question]", false
  end

  test "only the iOS app gets room for its floating tab bar, at the top on iPad" do
    iphone = {"User-Agent" => "Einbuergerungstest; Hotwire Native iOS; Turbo Native iOS; bridge-components: []"}
    ipad = {"User-Agent" => "Einbuergerungstest; iPad; Hotwire Native iOS; Turbo Native iOS; bridge-components: []"}

    get root_path, headers: iphone
    assert_select "main.pb-32"
    assert_select "main.sm\\:pt-18", false

    get root_path, headers: ipad
    assert_select "main.pb-32.sm\\:pt-18"

    get root_path, headers: NATIVE_UA
    assert_select "main.pb-32", false

    get root_path
    assert_select "main.pb-32", false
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

  test "the apps bundle the same path configuration the server serves" do
    served = Rails.public_path.join("configurations/ios_v1.json").read

    assert_equal served, Rails.root.join("native/ios/Resources/path-configuration.json").read
    assert_equal served, Rails.public_path.join("configurations/android_v1.json").read
  end

  test "both platforms share the same rules" do
    android = JSON.parse(Rails.public_path.join("configurations/android_v1.json").read)
    ios = JSON.parse(Rails.public_path.join("configurations/ios_v1.json").read)

    assert_equal android, ios
  end
end
