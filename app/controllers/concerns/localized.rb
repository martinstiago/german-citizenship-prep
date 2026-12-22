# Picks the interface language: the visitor's choice (?locale=, remembered in a cookie), otherwise the browser's or
# the device's language, otherwise English (US).
module Localized
  extend ActiveSupport::Concern

  included do
    around_action :use_ui_locale
  end

  private

  def use_ui_locale(&action)
    chosen = UiLocale.find(params[:locale]) if params[:locale].present?
    cookies[:locale] = {value: chosen, expires: 1.year, same_site: :lax} if chosen
    locale = chosen || UiLocale.find(cookies[:locale]) || UiLocale.from_header(request.headers["Accept-Language"])

    response.headers["Vary"] = [response.headers["Vary"], "Accept-Language"].compact.join(", ")
    I18n.with_locale(locale || I18n.default_locale, &action)
  end
end
