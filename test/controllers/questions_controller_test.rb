require "test_helper"

class QuestionsControllerTest < ActionDispatch::IntegrationTest
  test "index lists general questions" do
    get questions_url
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:general_one))
    assert_select "a[href=?]", question_path(questions(:berlin_one)), count: 0
  end

  test "index with a state adds that state's questions" do
    get questions_url(state: "Berlin")
    assert_response :success
    assert_select "a[href=?]", question_path(questions(:berlin_one))
    assert_select "h2", text: /Fragen für Berlin/
  end

  test "index ignores unknown states" do
    get questions_url(state: "Atlantis")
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
    assert_select "[role=status]", text: "Leider falsch – richtig ist Antwort 2."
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
