module ApplicationHelper
  # BAMF's three headings for the general questions (and the state tag), as stored in the database.
  AREA_KEYS = {
    "Leben in der Demokratie" => "democracy", "Geschichte und Verantwortung" => "history",
    "Mensch und Gesellschaft" => "people", "Bundesland" => "state"
  }.freeze

  def topic_name(topic)
    t("topics_names.#{topic.slug}", default: topic.name)
  end

  def area_name(area)
    AREA_KEYS.key?(area) ? t("areas.#{AREA_KEYS[area]}") : area
  end

  # The page at path, in another language. The query is not parsed into nested parameters: a crafted one would raise.
  def path_in_language(path, locale)
    uri = URI.parse(path)
    query = URI.decode_www_form(uri.query.to_s).reject { |pair| pair.first == "locale" }
    "#{uri.path}?#{URI.encode_www_form(query + [["locale", locale]])}"
  rescue URI::InvalidURIError, ArgumentError
    root_path(locale: locale)
  end

  # Language and direction of the legal texts, which are English where the current language has none.
  def legal_attributes
    locale = UiLocale.legal_locale(I18n.locale)
    {lang: locale, dir: UiLocale.right_to_left?(locale) ? "rtl" : "ltr"}
  end

  def legal_t(key)
    t(key, locale: UiLocale.legal_locale(I18n.locale))
  end

  def text_direction
    UiLocale.right_to_left?(I18n.locale) ? "rtl" : "ltr"
  end

  # The iOS app draws its (floating) tab bar over the web view instead of next to it, so the page needs its own room
  # for it: at the bottom on iPhone (scroll the last content clear of the bar), at the top on iPad (the app says
  # "iPad" in its user agent prefix, since an iPad web view otherwise looks like a Mac). The Android app lays the web
  # view out next to its bar.
  def native_ios_app?
    hotwire_native_app? && request.user_agent.to_s.include?("Hotwire Native iOS")
  end

  def native_ipad_app?
    native_ios_app? && request.user_agent.to_s.include?("Einbuergerungstest; iPad;")
  end

  def native_main_class
    if native_ipad_app?
      "pb-32 sm:pt-18"
    elsif native_ios_app?
      "pb-32"
    else
      ""
    end
  end

  # Links in the footer/legal text: underlined, and 44px tall on touch screens.
  def legal_link_class
    "inline-flex items-center py-2 underline underline-offset-2 hover:text-accent pointer-coarse:min-h-11"
  end
end
