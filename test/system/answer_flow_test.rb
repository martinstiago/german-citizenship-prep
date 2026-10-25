require "application_system_test_case"

class AnswerFlowTest < ApplicationSystemTestCase
  test "answer a question, see feedback and move on" do
    visit question_path(questions(:general_one))

    find("label", text: "München").click
    click_on "Antwort prüfen"

    assert_selector "label[data-result=correct]", text: "Berlin"
    assert_button "Antwort prüfen", disabled: true
    click_on "Weiter"

    assert_selector "h1", text: "Frage 2"
  end

  test "open a question from the index" do
    visit questions_path

    click_on "Welches Recht gehört zu den Grundrechten?"

    assert_current_path question_path(questions(:general_two))
    assert_selector "h1", text: "Frage 2"
  end

  test "clicking a question picture opens it enlarged and closes again" do
    visit question_path(questions(:general_two))

    find("a[data-action='lightbox#open']").click
    assert_selector "dialog[open] img"

    find("button[data-action='lightbox#close']").click
    assert_no_selector "dialog[open]"
  end

  test "keyboard shortcuts pick and check an answer" do
    visit question_path(questions(:general_one))

    find("body").send_keys("2", :enter)

    assert_text "Richtig!"
  end
end
