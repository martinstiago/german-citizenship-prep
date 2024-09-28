require "test_helper"
class AlternativeTest < ActiveSupport::TestCase
  def setup
    @question = Question.create!(body: "Sample question", state: "active", number: 1)
    @alternative = Alternative.new(number: 1, correct: true, question: @question)
  end

  test "should be valid with valid attributes" do
    assert @alternative.valid?
  end

  test "should belong to question" do
    assert_respond_to @alternative, :question
  end

  test "should validate presence of number" do
    @alternative.number = nil
    assert_not @alternative.valid?
    assert_includes @alternative.errors[:number], "can't be blank"
  end

  test "should validate presence of correct" do
    @alternative.correct = nil
    assert_not @alternative.valid?
    assert_includes @alternative.errors[:correct], "is not included in the list"
  end
end
