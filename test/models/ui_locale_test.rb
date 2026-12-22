require "test_helper"
require "native_strings"

class UiLocaleTest < ActiveSupport::TestCase
  SOURCE = "en-US"
  LEGAL_KEYS = /\A(pages\.privacy\.|legal\.disclaimer\z)/

  test "finds a locale for browser and device language tags" do
    {"en" => "en-US", "en-GB" => "en-US", "de-AT" => "de", "pt" => "pt-BR", "pt-PT" => "pt-PT", "fr-CA" => "fr-CA",
     "fr-CH" => "fr", "zh-Hant-HK" => "zh-TW", "zh-CN" => "zh-CN", "iw" => "he", "nb-NO" => "nb", "tl" => "fil"}
      .each { |tag, locale| assert_equal locale, UiLocale.find(tag), tag }
    assert_nil UiLocale.find("xx")
  end

  test "knows the other tags some devices send" do
    {"pa-PK" => "pa-Arab", "pa-IN" => "pa", "nqo" => "bm-Nkoo", "mni" => "mni-Mtei", "zgh" => "ber", "kmr" => "ku"}
      .each { |tag, locale| assert_equal locale, UiLocale.find(tag), tag }
  end

  test "ignores absurdly long tags and headers quickly" do
    long = "a-" * 100_000
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    assert_nil UiLocale.find(long)
    assert_nil UiLocale.from_header(long)
    assert_nil UiLocale.from_header("#{long}," * 3)
    UiLocale.suggested(long)
    assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - started, :<, 1
  end

  test "takes the most preferred language of the browser that exists" do
    assert_equal "de", UiLocale.from_header("xx, fr;q=0.5, de;q=0.8")
    assert_nil UiLocale.from_header("*")
    assert_nil UiLocale.from_header(nil)
  end

  test "every language has the same strings and placeholders as English" do
    source = strings(SOURCE)

    UiLocale.codes.each do |locale|
      translated = strings(locale)
      expected = UiLocale::LEGAL.include?(locale) ? source.keys : source.keys.grep_v(LEGAL_KEYS)
      assert_equal expected.sort, translated.keys.sort, "#{locale}: keys differ"
      translated.each do |key, value|
        assert_predicate value.to_s.strip, :present?, "#{locale}: #{key} is empty"
        assert_equal placeholders(source[key]), placeholders(value), "#{locale}: #{key}"
        # copyright_html is marked safe, and nothing else needs markup.
        assert_no_match(/<[a-z\/!]/i, value.to_s, "#{locale}: #{key} contains markup")
      end
    end
  end

  test "the iOS app gets tab titles and the language list for every language" do
    files = NativeStrings.files
    plist = files.fetch(NativeStrings::PLIST)
    swift = files.fetch(NativeStrings::SWIFT)

    UiLocale.codes.each do |locale|
      assert_includes plist, "<string>#{locale}</string>"
      assert_includes swift, "#{locale.inspect}: ["
    end
    assert_includes plist, "<key>HotwireBaseURL</key>"
  end

  private

  def strings(locale)
    flatten(YAML.safe_load_file(Rails.root.join("config/locales/#{locale}.yml")).fetch(locale))
  end

  def flatten(node, prefix = nil)
    case node
    when Hash then node.reduce({}) { |all, (key, value)| all.merge(flatten(value, [prefix, key].compact.join("."))) }
    when Array then node.each_with_index.reduce({}) { |all, (value, index)| all.merge(flatten(value, "#{prefix}.#{index}")) }
    else {prefix => node}
    end
  end

  def placeholders(value)
    value.to_s.scan(/%\{\w+\}/).sort
  end
end
