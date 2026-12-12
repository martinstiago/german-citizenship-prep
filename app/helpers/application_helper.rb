module ApplicationHelper
  # The iOS app draws its (floating) tab bar over the web view instead of below it, so the page needs its own room
  # at the bottom to scroll the last content clear of the bar. The Android app lays the web view out above its bar.
  def native_ios_app?
    hotwire_native_app? && request.user_agent.to_s.include?("Hotwire Native iOS")
  end
end
