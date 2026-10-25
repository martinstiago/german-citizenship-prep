require "test_helper"

class MockTestsControllerTest < ActionDispatch::IntegrationTest
  setup { fill_catalogue_for_mock_test }

  test "new offers the Bundesland choice" do
    get new_mock_test_url
    assert_response :success
    assert_select "select[name=state]"
  end

  test "create starts a test and opens the first question" do
    post mock_test_url, params: {state: "Berlin"}
    assert_redirected_to mock_test_url(position: 1)
  end

  test "create without a valid Bundesland shows the form again" do
    post mock_test_url, params: {state: "Atlantis"}
    assert_response :unprocessable_entity
  end

  test "show without a running test goes back to the start page" do
    get mock_test_url
    assert_redirected_to new_mock_test_url
  end

  test "show displays a question without revealing the answer" do
    post mock_test_url, params: {state: "Berlin"}
    get mock_test_url(position: 1)
    assert_response :success
    assert_select "input[name=answer][type=radio]", count: 4
    assert_select "[data-result]", count: 0
  end

  test "update keeps the answer and moves on" do
    post mock_test_url, params: {state: "Berlin"}
    patch mock_test_url(position: 1), params: {answer: 2, move: "next"}
    assert_redirected_to mock_test_url(position: 2)

    get mock_test_url(position: 1)
    assert_select "input[name=answer][value='2'][checked]"
  end

  test "previous goes back one question" do
    post mock_test_url, params: {state: "Berlin"}
    patch mock_test_url(position: 2), params: {answer: 1, move: "previous"}
    assert_redirected_to mock_test_url(position: 1)
  end

  test "the last question leads to the result" do
    post mock_test_url, params: {state: "Berlin"}
    patch mock_test_url(position: MockTest::TOTAL), params: {answer: 1, move: "next"}
    assert_redirected_to mock_test_result_url
  end

  test "result shows the score and every question not answered correctly" do
    post mock_test_url, params: {state: "Berlin"}
    get mock_test_result_url
    assert_response :success
    assert_select "p", text: "0 von #{MockTest::TOTAL} richtig"
    assert_select "ol > li", count: MockTest::TOTAL
  end

  test "result without a running test goes back to the start page" do
    get mock_test_result_url
    assert_redirected_to new_mock_test_url
  end
end
