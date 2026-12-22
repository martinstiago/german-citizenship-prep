# The language picker. Choosing is a plain link back to where the visitor was, with ?locale= (see Localized).
class LanguagesController < ApplicationController
  def index
    @return_to = local_path(params[:return_to])
    @suggested = UiLocale.suggested(request.headers["Accept-Language"])
    @locales = UiLocale.codes.sort_by { |locale| UiLocale.english_name(locale) }
  end

  private

  # Only a path on this site: never an address that leads elsewhere.
  def local_path(value)
    path = value.to_s
    return root_path unless path.match?(%r{\A/(?![/\\])[^\s\\]*\z}) && !path.start_with?(languages_path)

    path
  end
end
