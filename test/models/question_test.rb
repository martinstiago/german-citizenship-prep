require "test_helper"

class QuestionTest < ActiveSupport::TestCase
  test "general scope excludes state questions" do
    assert_equal %w[1 2], Question.general.order(:number).pluck(:number).map(&:to_s)
  end

  test "for_state scope returns only that state" do
    assert_equal ["Berlin"], Question.for_state("Berlin").pluck(:state).uniq
  end

  test "catalogue_order puts general questions first, then by state and number" do
    numbers = Question.catalogue_order.map { |q| [q.state, q.number] }
    assert_equal [[nil, 1], [nil, 2], ["Berlin", 1]], numbers
  end

  test "matching searches the body and matches numbers exactly" do
    assert_equal [questions(:general_two)], Question.general.matching("grundrechte").to_a
    assert_equal [questions(:general_one)], Question.general.matching("1").to_a
  end

  test "matching escapes LIKE wildcards" do
    assert_empty Question.matching("%")
  end

  test "matching also searches the answers" do
    assert_equal [questions(:general_two)], Question.general.matching("Meinungsfreiheit").to_a
  end

  test "tagged returns the questions with that topic" do
    assert_equal [questions(:general_one)], Question.tagged("wahlen").to_a
  end

  test "filtered combines topic and search" do
    assert_equal [questions(:general_one)], Question.filtered(topic: "wahlen", query: "Hauptstadt").to_a
    assert_empty Question.filtered(topic: "grundrechte", query: "Hauptstadt")
  end

  test "filtered without arguments keeps every question" do
    assert_equal Question.count, Question.filtered.count
  end

  test "correct_alternative returns the single correct answer" do
    assert_equal 2, questions(:general_one).correct_alternative.number
  end

  test "neighbours_in returns previous and next within the scope" do
    previous, following = questions(:general_two).neighbours_in(Question.general)
    assert_equal questions(:general_one), previous
    assert_nil following
  end

  test "neighbours_in returns nil at the boundaries" do
    assert_equal [nil, questions(:general_two)], questions(:general_one).neighbours_in(Question.general)
  end

  test "position_in is one-based within the scope" do
    assert_equal 2, questions(:general_two).position_in(Question.general)
  end

  test "requires a body" do
    question = Question.new(number: 9, body: nil)
    assert_not question.valid?
  end

  test "number is unique per state" do
    duplicate = Question.new(number: 1, state: nil, body: "x")
    assert_not duplicate.valid?
    assert_empty Question.new(number: 1, state: "Bayern", body: "x").tap(&:valid?).errors[:number]
  end

  test "requires exactly one correct alternative" do
    question = Question.new(number: 9, body: "Frage")
    question.alternatives.build(number: 1, body: "a", correct: true)
    question.alternatives.build(number: 2, body: "b", correct: true)
    assert_not question.valid?
    assert_includes question.errors[:alternatives], "must include exactly one correct answer"
  end
end
