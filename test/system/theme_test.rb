require "application_system_test_case"

class ThemeTest < ApplicationSystemTestCase
  def emulate_color_scheme(value)
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [{name: "prefers-color-scheme", value: value}])
  end

  setup {
    begin
      evaluate_script("localStorage.clear()")
    rescue
      nil
    end
  }

  test "follows a dark system setting by default" do
    emulate_color_scheme("dark")
    visit questions_path
    assert_selector "html.dark"
  end

  test "follows a light system setting by default" do
    emulate_color_scheme("light")
    visit questions_path
    assert_no_selector "html.dark"
  end

  test "the toggle overrides the system setting and is remembered" do
    emulate_color_scheme("dark")
    visit questions_path
    find("button[data-action='theme#toggle']").click
    assert_no_selector "html.dark"

    visit questions_path
    assert_no_selector "html.dark"
  end

  test "follows a system change while the page is open, unless a theme was chosen" do
    emulate_color_scheme("light")
    visit questions_path
    assert_no_selector "html.dark"

    emulate_color_scheme("dark")
    assert_selector "html.dark"

    find("button[data-action='theme#toggle']").click
    assert_no_selector "html.dark"
    emulate_color_scheme("light")
    emulate_color_scheme("dark")
    assert_no_selector "html.dark"
  end

  test "the browser bar color follows the theme, also after navigating" do
    emulate_color_scheme("light")
    visit root_path
    assert_selector "meta[name='theme-color'][content='#f5f5f4']", visible: :all

    find("button[data-action='theme#toggle']").click
    assert_selector "meta[name='theme-color'][content='#1e2939']", visible: :all

    find("header a[href='/questions']").click
    assert_current_path questions_path
    assert_selector "meta[name='theme-color'][content='#1e2939']", visible: :all
  end

  test "the browser bar color follows the system setting, at load and while the page is open" do
    emulate_color_scheme("dark")
    visit questions_path
    assert_selector "meta[name='theme-color'][content='#1e2939']", visible: :all

    emulate_color_scheme("light")
    assert_selector "meta[name='theme-color'][content='#f5f5f4']", visible: :all
  end
end
