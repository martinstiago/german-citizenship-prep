require "application_system_test_case"

class LanguageTest < ApplicationSystemTestCase
  test "find a language by typing, choose it with Enter and stay on the same page" do
    visit question_path(questions(:general_one))
    find("header a[href^='/languages']").click

    find("input[type=search]").send_keys("germ", :enter)

    assert_selector "h1", text: "Frage 1"
    assert_selector "html[lang=de]", visible: :all
  end

  test "searching without a match says so" do
    visit languages_path
    find("input[type=search]").send_keys("qqqq")

    assert_text "No language found"
    assert_no_selector "li[data-search]"
  end

  test "a language code picks that language, and Enter while composing text picks none" do
    visit languages_path(return_to: "/")
    find("input[type=search]").send_keys("es")
    execute_script("document.querySelector('input[type=search]').dispatchEvent(new KeyboardEvent('keydown', {key: 'Enter', isComposing: true, bubbles: true}))")
    assert_current_path languages_path(return_to: "/")

    find("input[type=search]").send_keys(:enter)
    assert_selector "html[lang=es]", visible: :all
  end
end
