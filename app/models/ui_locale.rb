require "yaml"

# Which language the interface uses. The questions and answers are always German.
module UiLocale
  RIGHT_TO_LEFT = %w[ar bal bm-Nkoo ckb dv fa fa-AF he ms-Arab pa-Arab ps sd ug ur yi].freeze
  # Browser language tags that don't match a file name by themselves.
  ALIASES = {
    "en" => "en-US", "pt" => "pt-BR", "zh" => "zh-CN", "zh-hans" => "zh-CN", "zh-sg" => "zh-CN",
    "zh-hant" => "zh-TW", "zh-hk" => "zh-TW", "zh-mo" => "zh-TW", "iw" => "he", "in" => "id", "ji" => "yi",
    "no" => "nb", "nn" => "nb", "tl" => "fil", "jw" => "jv"
  }.freeze

  # File.expand_path, not Rails.root: bin/native-strings loads this file without Rails.
  ENGLISH_NAMES = YAML.safe_load_file(File.expand_path("../../config/language_names.yml", __dir__)).freeze

  class << self
    def codes
      I18n.available_locales.map(&:to_s).sort
    end

    # The available locale for one language tag such as "de-AT", "zh-Hant-HK" or "pt", or nil.
    def find(tag)
      parts = tag.to_s.tr("_", "-").downcase.split("-")
      # From the most specific form ("zh-hant-hk") to the bare language ("zh").
      parts.size.downto(1) do |length|
        candidate = parts.first(length).join("-")
        match = index[candidate] || ALIASES[candidate]
        return match if match
      end
      nil
    end

    # The first language of an Accept-Language header that we have, by the browser's preference.
    def from_header(header)
      tags = header.to_s.split(",").filter_map.with_index do |entry, position|
        tag, *parameters = entry.strip.split(";")
        quality = parameters.filter_map { |parameter| parameter.strip[/\Aq=([\d.]+)\z/, 1] }.first
        quality = quality ? quality.to_f : 1.0
        [tag, -quality, position] if tag && quality.positive?
      end
      tags.sort_by { |_, quality, position| [quality, position] }.lazy.filter_map { |tag, _| find(tag) }.first
    end

    def right_to_left?(locale)
      RIGHT_TO_LEFT.include?(locale.to_s)
    end

    def english_name(locale)
      ENGLISH_NAMES.fetch(locale.to_s, locale.to_s)
    end

    # What the picker's search matches: own name, English name and code, without accents or case.
    def search_text(locale)
      [name_of(locale), english_name(locale), locale].join(" ").unicode_normalize(:nfd).gsub(/\p{Mn}/, "").downcase
    end

    # Shown first in the picker: the current language, the browser's, German and English.
    def suggested(header)
      browser = header.to_s.split(",").filter_map { |entry| find(entry.split(";").first.to_s.strip) }
      [I18n.locale.to_s, *browser, "de", I18n.default_locale.to_s].uniq.first(5)
    end

    # The language's name in itself, for the language picker.
    def name_of(locale)
      I18n.t("language_name", locale: locale)
    end

    private

    def index
      @index ||= codes.index_by(&:downcase)
    end
  end
end
