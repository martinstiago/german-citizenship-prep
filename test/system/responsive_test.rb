require "application_system_test_case"

# Layout checks in real Chrome with device emulation: phones, tablets and a foldable spanned across a hinge.
class ResponsiveTest < ApplicationSystemTestCase
  VIEWPORTS = {
    "small phone" => [320, 568],
    "phone" => [390, 844],
    "phone landscape" => [844, 390],
    "tablet" => [768, 1024],
    "tablet landscape" => [1024, 768]
  }.freeze

  INTERACTIVE = "a, button, select, summary, label, input:not([type=radio]):not([type=hidden])"

  teardown do
    cdp("Emulation.clearDeviceMetricsOverride")
    cdp("Emulation.setTouchEmulationEnabled", enabled: false)
  end

  test "pages never scroll sideways and touch targets are at least 44px on every touch viewport" do
    VIEWPORTS.each do |name, (width, height)|
      emulate_touch_device(width, height)

      pages.each do |label, path|
        visit path

        assert_equal 0, horizontal_overflow, "#{label} scrolls sideways on #{name}"
        assert_empty small_targets, "#{label} has touch targets under 44px on #{name}"
      end
    end
  end

  test "the header keeps the app reachable on the narrowest phone" do
    emulate_touch_device(320, 568)
    visit root_path

    assert_link "Einbürgerungstest", href: root_path
    assert_link "Questions"
    assert_link "Mock test"
    assert_button "Switch between light and dark design"
  end

  test "the question and its answers sit on separate screens when spanned across a hinge" do
    hinge = 557
    emulate_touch_device(1114, 705, display_feature: {orientation: "vertical", offset: hinge, maskLength: 0})
    visit question_path(questions(:general_two))

    assert page.evaluate_script("matchMedia('(horizontal-viewport-segments: 2)').matches"), "the hinge is not emulated"
    assert_empty elements_crossing(hinge), "content runs across the hinge"
    assert_equal 0, horizontal_overflow
    assert_operator element_left(".//fieldset"), :>=, hinge
    assert_operator element_right(".//h1[contains(., 'Question')]"), :<=, hinge
  end

  test "one column below the dual-screen layout keeps the answers under the question" do
    emulate_touch_device(768, 1024)
    visit question_path(questions(:general_two))

    assert_operator element_top(".//fieldset"), :>, element_top(".//h1[contains(., 'Question')]")
  end

  private

  def pages
    {
      "home" => root_path,
      "catalogue" => questions_path,
      "catalogue (filtered)" => questions_path(tag: Topic.first.slug),
      "question" => question_path(questions(:general_two)),
      "answered question" => question_path(questions(:general_two), answer: 1),
      "mock test start" => new_mock_test_path,
      "languages" => languages_path
    }
  end

  def cdp(command, params = {})
    page.driver.browser.execute_cdp(command, **params)
  end

  def emulate_touch_device(width, height, display_feature: nil)
    metrics = {width: width, height: height, deviceScaleFactor: 1, mobile: true}
    metrics[:displayFeature] = display_feature if display_feature
    cdp("Emulation.setDeviceMetricsOverride", metrics)
    cdp("Emulation.setTouchEmulationEnabled", enabled: true, maxTouchPoints: 5)
    cdp("Emulation.setEmulatedMedia", media: "", features: [{name: "pointer", value: "coarse"}])
  end

  def horizontal_overflow
    page.evaluate_script("document.documentElement.scrollWidth - document.documentElement.clientWidth")
  end

  # Visible links, buttons and fields smaller than 44px (WCAG 2.5.5 / Apple HIG) in either direction.
  def small_targets
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("#{INTERACTIVE}")].flatMap((el) => {
        const r = el.getBoundingClientRect()
        if (r.width === 0 || r.height === 0 || (r.width >= 43.5 && r.height >= 43.5)) return []
        return [`${el.tagName.toLowerCase()} "${(el.innerText || el.getAttribute("aria-label") || "").trim().slice(0, 30)}" ${Math.round(r.width)}x${Math.round(r.height)}`]
      })
    JS
  end

  # Text, links, buttons and pictures in the page body that straddle the vertical hinge at x.
  def elements_crossing(x)
    page.evaluate_script(<<~JS)
      [...document.querySelectorAll("main p, main h1, main h2, main li, main a, main label, main button, main img, main summary")].flatMap((el) => {
        const r = el.getBoundingClientRect()
        const leaf = el.children.length === 0 || ["A", "BUTTON", "LABEL", "IMG"].includes(el.tagName)
        if (!leaf || r.width === 0 || r.height === 0 || r.left >= #{x} - 0.5 || r.right <= #{x} + 0.5) return []
        return [`${el.tagName.toLowerCase()} ${Math.round(r.left)}-${Math.round(r.right)}`]
      })
    JS
  end

  def element_left(xpath) = bounds(xpath, "left")

  def element_right(xpath) = bounds(xpath, "right")

  def element_top(xpath) = bounds(xpath, "top")

  def bounds(xpath, side)
    node = find(:xpath, xpath, match: :first)
    page.evaluate_script("arguments[0].getBoundingClientRect().#{side}", node)
  end
end
