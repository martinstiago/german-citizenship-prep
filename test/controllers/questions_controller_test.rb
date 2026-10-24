require "test_helper"

class QuestionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @question = Question.create!(body: "Sample question", number: 1)
    @alternative = @question.alternatives.create!(number: 1, body: "Sample answer", correct: true)
  end

  test "should get index" do
    get questions_url
    assert_response :success
  end

  test "should get root" do
    get root_url
    assert_response :success
  end

  test "should show question" do
    get question_url(@question)
    assert_response :success
  end

  test "should check alternative via turbo stream" do
    post check_question_url(@question), params: {alternative_id: @alternative.id}, as: :turbo_stream
    assert_response :success
  end
end
