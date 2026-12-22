require "test_helper"

class LocalizationTest < ActionDispatch::IntegrationTest
  test "English (US) is the default, also for unknown languages" do
    get root_path
    assert_select "html[lang=en-US][dir=ltr]"

    get root_path, headers: {"Accept-Language" => "xx"}
    assert_select "html[lang=en-US]"
  end

  test "follows the browser's language, right to left where needed" do
    get root_path, headers: {"Accept-Language" => "ar-EG,ar;q=0.9,en;q=0.5"}
    assert_select "html[lang=ar][dir=rtl]"
    assert_equal "Accept-Language", response.headers["Vary"].split(", ").find { |value| value == "Accept-Language" }
  end

  test "a chosen language wins and is remembered" do
    get root_path(locale: "de"), headers: {"Accept-Language" => "fr"}
    assert_select "h1", "Fragen üben"

    get root_path, headers: {"Accept-Language" => "fr"}
    assert_select "html[lang=de]"
  end

  test "an unknown choice is ignored" do
    get root_path(locale: "../../etc")
    assert_select "html[lang=en-US]"
    assert_nil cookies[:locale].presence
  end

  test "the picker lists every language and leads back to the page" do
    get languages_path(return_to: "/questions?tag=berlin")

    assert_select "a[href=?]", "/questions?tag=berlin&locale=fr"
    assert_select "#all-languages + ul li", UiLocale.codes.size
  end

  test "the picker never leads to another site" do
    ["https://example.test/", "//example.test/x", "/\\example.test", "javascript:alert(1)"].each do |address|
      get languages_path(return_to: address)

      assert_select "a[href=?]", "/?locale=fr"
      assert_select "a[href*='example.test'][href$='locale=fr']", false, address
    end
  end

  test "every language has an English name for the search" do
    assert_empty UiLocale.codes - UiLocale::ENGLISH_NAMES.keys
  end

  test "a crafted return address does not break the picker" do
    ["/?a=1&a[b]=2", "/?#{"a" + "[b]" * 200}=1", "/?q=%FF"].each do |address|
      get languages_path(return_to: address)

      assert_response :success, address
    end
  end

  test "legal texts are English, marked as such, where the language has none of its own" do
    get privacy_path(locale: "dz")
    assert_select "html[lang=dz]"
    assert_select "article[lang='en-US'][dir=ltr] h1", "Privacy policy"
    assert_select "p[lang='en-US']", /Independent practice tool/

    get privacy_path(locale: "ar")
    assert_select "article[lang=ar][dir=rtl]"
  end

  test "questions stay German and are marked as such" do
    get question_path(questions(:general_one)), headers: {"Accept-Language" => "fr"}
    assert_select "p[lang=de]", questions(:general_one).body
  end

  test "every language renders its pages" do
    UiLocale.codes.each do |locale|
      [root_path, new_mock_test_path, privacy_path, languages_path, question_path(questions(:general_two))].each do |path|
        get path, params: {locale: locale}
        assert_response :success, "#{locale} #{path}"
        assert_no_match(/translation[_ ]missing/i, response.body, "#{locale} #{path}")
      end
    end
  end
end
