require "test_helper"

class AlternativeTest < ActiveSupport::TestCase
  setup do
    @alternative = alternatives(:general_one_1).dup
  end

  test "is valid with fixture attributes" do
    assert @alternative.valid?
  end

  test "requires a number between 1 and 4" do
    @alternative.number = 5
    assert_not @alternative.valid?
  end

  test "allows an image-only answer" do
    @alternative.body = nil
    @alternative.image = "questions/general/2-a1.png"
    assert @alternative.valid?
  end

  test "requires a body or an image" do
    @alternative.body = nil
    assert_not @alternative.valid?
    assert_includes @alternative.errors[:body], "or image must be present"
  end
end
