require "test_helper"
require "capybara/selenium/driver"
require "capybara/selenium/driver_specializations/chrome_driver"

# Capybara 3.40 clears storage between tests with the origin "*", which
# Chrome 158+ rejects (teamcapybara/capybara#2865). Clear cookies directly,
# and the rest for the app's own origin instead. Remove once Capybara fixes it.
module ClearStorageWithoutWildcardOrigin
  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    types = params[:storageTypes].to_s.split(",")
    super("Network.clearBrowserCookies") if types.delete("cookies")

    origin = Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin: origin, storageTypes: types.join(","))) if origin && types.any?
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageWithoutWildcardOrigin)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include Devise::Test::IntegrationHelpers

  # Headless Chrome at the size of the phone frame: SKIPO is mobile-first
  driven_by :selenium, using: :headless_chrome, screen_size: [ 402, 874 ]

  # Find icon buttons by their aria-label, like a screen reader does
  Capybara.enable_aria_label = true
end
