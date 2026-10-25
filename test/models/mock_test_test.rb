require "test_helper"

class MockTestTest < ActiveSupport::TestCase
  setup { fill_catalogue_for_mock_test }

  test "build draws 30 general questions and 3 for the chosen state" do
    mock_test = MockTest.build("Berlin")

    assert_equal MockTest::TOTAL, mock_test.question_ids.size
    assert_equal MockTest::TOTAL, mock_test.question_ids.uniq.size

    questions = mock_test.questions
    assert_equal 30, questions.first(30).count(&:general?)
    assert_equal ["Berlin"] * 3, questions.last(3).map(&:state)
  end

  test "build leaves every answer open" do
    assert_equal [nil] * MockTest::TOTAL, MockTest.build("Berlin").answers
  end

  test "answer records a choice at a position without touching the rest" do
    mock_test = MockTest.build("Berlin").answer(5, 2)

    assert_equal 2, mock_test.answer_at(5)
    assert_equal 1, mock_test.answered_count
  end

  test "score counts correct answers and missed_positions lists the rest" do
    mock_test = MockTest.build("Berlin")
    (1..10).each { |position| mock_test = mock_test.answer(position, mock_test.question_at(position).correct_alternative.number) }
    mock_test = mock_test.answer(11, wrong_number(mock_test.question_at(11)))

    assert_equal 10, mock_test.score
    assert_equal (11..MockTest::TOTAL).to_a, mock_test.missed_positions
  end

  test "session data round-trips" do
    mock_test = MockTest.build("Berlin").answer(1, 4)
    restored = MockTest.from_session(JSON.parse(mock_test.to_session.to_json))

    assert_equal mock_test.question_ids, restored.question_ids
    assert_equal "Berlin", restored.state
    assert_equal 4, restored.answer_at(1)
  end

  test "from_session returns nil without stored data" do
    assert_nil MockTest.from_session(nil)
  end

  private

  def wrong_number(question)
    question.alternatives.find { |alternative| !alternative.correct? }.number
  end
end
