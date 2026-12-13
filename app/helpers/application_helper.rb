module ApplicationHelper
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
