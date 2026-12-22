require "test_helper"

# The Hotwire Native apps (native/) wrap these pages: same HTML, native navigation instead of the web header and footer.
class NativeTest < ActionDispatch::IntegrationTest
  NATIVE_UA = {"User-Agent" => "Einbuergerungstest Hotwire Native Android; Turbo Native Android; bridge-components: []"}.freeze

  test "the web header and footer are shown in a browser" do
    get root_path

    assert_select "body > header nav[aria-label='Main navigation']"
    assert_select "body > footer"
  end

  test "the native apps get the page without the web header and footer" do
    get root_path, headers: NATIVE_UA

    assert_response :success
    assert_select "body > header", false
    assert_select "body > footer", false
    assert_select "h1", "Practice questions"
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

  # The AltStore/SideStore source (native/ios/altstore/source.json) is how iOS users get the app, so it must stay in
  # step with the app itself, and must not leak private addresses.
  test "the AltStore source matches the iOS app" do
    source = JSON.parse(Rails.root.join("native/ios/altstore/source.json").read)
    app = source["apps"].first
    plist = Rails.root.join("native/ios/Info.plist").read
    bundle_id = Rails.root.join("native/ios/xtool.yml").read[/^bundleID:\s*(\S+)/, 1]
    version = plist[/CFBundleShortVersionString<\/key>\s*<string>([^<]+)</, 1]

    assert_equal bundle_id, app["bundleIdentifier"]
    assert_equal version, app["versions"].first["version"], "run native/ios/bin/update-source after bumping the version"
    assert_equal({"entitlements" => [], "privacy" => {}}, app["appPermissions"])
    assert app["versions"].all? { |v| v["downloadURL"].start_with?("https://github.com/") && v["size"].to_i > 0 }

    urls = JSON.generate(source).scan(%r{https?://[^"\s]+})
    assert urls.all? { |url| url.start_with?("https://") }, "all source URLs must be https"
    assert_no_match(/localhost|127\.0\.0\.1|192\.168\.|10\.0\.2\.2/, JSON.generate(source))
    app["screenshots"]["iphone"].each do |shot|
      path = shot["imageURL"].sub(%r{\Ahttps://raw\.githubusercontent\.com/[^/]+/[^/]+/main/}, "")
      assert Rails.root.join(path).file?, "#{path} is referenced by the source but missing"
    end
  end

  test "the iOS app declares its icons and version" do
    plist = Rails.root.join("native/ios/Info.plist").read
    config = Rails.root.join("native/ios/xtool.yml").read

    assert_match(/CFBundleVersion<\/key>\s*<string>\d+</, plist)
    %w[AppIcon60x60@2x.png AppIcon60x60@3x.png AppIcon76x76@2x~ipad.png AppIcon83.5x83.5@2x~ipad.png].each do |icon|
      assert_includes config, "Resources/#{icon}"
      assert Rails.root.join("native/ios/Resources", icon).file?
    end
  end
end
