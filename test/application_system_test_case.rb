require "test_helper"

# Capybara 3.40 ends every session reset with CDP Storage.clearDataForOrigin(origin: "*"), which
# Chrome 159+ rejects ("* is not a valid URL"). That call also wiped localStorage between tests, so clear the
# current page's origin explicitly before the reset and skip the wildcard call. Remove once Capybara ships a fix.
module ClearStorageByOrigin
  def reset!
    uri = URI.parse(current_url.to_s)
    if uri.is_a?(URI::HTTP)
      execute_cdp("Storage.clearDataForOrigin", origin: "#{uri.scheme}://#{uri.host}:#{uri.port}", storageTypes: "cookies,local_storage")
    end
    super
  end

  private

  def execute_cdp(cmd, params = {})
    return if cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageByOrigin)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1400]
end
