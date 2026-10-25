require "test_helper"

class QuestionsControllerTest < ActionDispatch::IntegrationTest
  test "index lists general questions" do
    get questions_url
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:general_one))
    assert_select "a[href=?]", question_path(questions(:berlin_one)), count: 0
  end

  test "index with a Bundesland shows only that state's questions" do
    get questions_url(tag: "berlin")
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:berlin_one))
    assert_select "a[href=?]", question_path(questions(:general_one)), count: 0
  end

  test "index ignores unknown states" do
    get questions_url(tag: "atlantis")
    assert_response :success
    assert_select "h2", text: /Fragen für/, count: 0
  end

  test "index filters by search term" do
    get questions_url(q: "Grundrechte")
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:general_two))
    assert_select "a[href=?]", question_path(questions(:general_one)), count: 0
  end

  test "root shows the index" do
    get root_url
    assert_response :success
  end

  test "index filters by subject" do
    get questions_url(tag: "grundrechte")
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:general_two))
    assert_select "a[href=?]", question_path(questions(:general_one)), count: 0
  end

  test "index search also matches answers" do
    get questions_url(q: "Meinungsfreiheit")
    assert_select "a[href=?]", question_path(questions(:general_two))
  end

  test "Bundesland tags sit in the sidebar next to the subjects" do
    get questions_url
    assert_select "nav[aria-label=Themen] a[href=?]", questions_path(tag: "berlin")
    assert_select "nav[aria-label=Themen] a[href=?]", questions_path(tag: "wahlen")
    assert_select "select[name=state]", count: 0
  end

  test "one tag applies at a time: choosing another replaces the first" do
    get questions_url(tag: "berlin")
    assert_select "a[href=?]", question_path(questions(:berlin_one))
    assert_select "a[href=?]", question_path(questions(:general_two)), count: 0

    get questions_url(tag: "grundrechte")
    assert_select "a[href=?]", question_path(questions(:general_two))
    assert_select "a[href=?]", question_path(questions(:berlin_one)), count: 0
  end

  test "a chosen Bundesland is remembered for the Probetest" do
    get questions_url(tag: "berlin")
    get new_mock_test_url
    assert_select "select[name=state] option[selected][value=?]", "Berlin"
  end

  test "landing page offers subjects and Bundesland tiles without the Landeskunde subject" do
    get root_url
    assert_response :success
    assert_select "a[href=?]", questions_path(tag: "grundrechte")
    assert_select "a[href=?]", questions_path(tag: "landeskunde"), count: 0
    assert_select "a[href=?]", questions_path(tag: "berlin")
  end

  test "the Landeskunde subject is not a list of its own and falls back to the general questions" do
    get questions_url(tag: "landeskunde")
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:general_one))
    assert_select "a[href=?]", question_path(questions(:berlin_one)), count: 0
  end

  test "index paginates 25 questions per page" do
    (100..124).each { |number| create_question(number: number) }

    get questions_url
    assert_select "ol > li", count: 25
    assert_select "nav[aria-label=Seiten] a[rel=next]"

    get questions_url(page: 2)
    assert_select "ol > li", count: 2
    assert_select "nav[aria-label=Seiten] a[rel=prev]"
  end

  test "index keeps filters in pagination links" do
    (100..126).each { |number| create_question(number: number) }

    get questions_url(q: "Frage", page: 1)
    assert_select "nav[aria-label=Seiten] a[rel=next][href*=?]", "q=Frage"
  end

  test "index clamps pages beyond the last one" do
    get questions_url(page: 99)
    assert_response :success
    assert_select "ol > li", count: 2
  end

  test "show keeps the subject filter for previous and next" do
    get question_url(questions(:general_two), tag: "grundrechte")
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:general_one)), count: 0
  end

  test "show links the question's subjects" do
    get question_url(questions(:general_two))
    assert_select "a[href=?]", questions_path(tag: "grundrechte")
  end

  test "show an unanswered question without feedback" do
    get question_url(questions(:general_one))
    assert_response :success
    assert_select "input[name=answer][type=radio]", count: 4
    assert_select "[role=status]", text: ""
    assert_select "[data-result=correct]", count: 0
  end

  test "show with a correct answer marks it green and confirms" do
    get question_url(questions(:general_one), answer: 2)
    assert_response :success
    assert_select "[data-result=correct]", count: 1
    assert_select "[role=status]", text: "Richtig!"
  end

  test "show with a wrong answer reveals the correct one" do
    get question_url(questions(:general_one), answer: 3)
    assert_response :success
    assert_select "[data-result=wrong]", count: 1
    assert_select "[data-result=correct]", count: 1
    assert_select "[role=status]", text: ""
  end

  test "show disables the answer button once answered" do
    get question_url(questions(:general_one))
    assert_select "#answer_form input[type=submit]:not([disabled])"

    get question_url(questions(:general_one), answer: 3)
    assert_select "#answer_form input[type=submit][disabled]"
  end

  test "show ignores invalid answers" do
    get question_url(questions(:general_one), answer: 9)
    assert_response :success
    assert_select "[data-result=correct], [data-result=wrong], [data-result=dim]", count: 0
  end

  test "show renders prev and next links within the scope" do
    get question_url(questions(:general_two))
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:general_one))
    assert_select "a[href=?]", question_path(questions(:berlin_one)), count: 0
  end

  test "show renders the question image" do
    get question_url(questions(:general_two))
    assert_select "img[src*=?]", "/assets/questions/general/21-"
  end

  test "show returns 404 for an unknown question" do
    get question_url(id: 0)
    assert_response :not_found
  end
end
