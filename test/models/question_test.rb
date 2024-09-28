require "test_helper"

class QuestionTest < ActiveSupport::TestCase
  def setup
    @question = Question.new(body: "Sample question", number: 1)
  end

  test "should be valid with valid attributes" do
    assert @question.valid?
  end

  test "should have many alternatives" do
    assert_respond_to @question, :alternatives
  end

  test "should validate presence of body" do
    @question.body = nil
    assert_not @question.valid?
    assert_includes @question.errors[:body], "can't be blank"
  end

  test "should validate presence of number" do
    @question.number = nil
    assert_not @question.valid?
    assert_includes @question.errors[:number], "can't be blank"
  end

  test "should validate uniqueness of number scoped to state" do
    duplicate_question = @question.dup
    @question.save
    assert_not duplicate_question.valid?
    assert_includes duplicate_question.errors[:number], "has already been taken"
  end
end
