class MockTestsController < ApplicationController
  def new
    @state = session[:state]
  end

  def create
    @state = params[:state].presence_in(Question::STATES)
    if @state.nil?
      @state = session[:state]
      return render :new, status: :unprocessable_content
    end

    session[:state] = @state
    session[:mock_test] = MockTest.build(@state).to_session
    redirect_to mock_test_path(position: 1)
  end

  def show
    return redirect_to new_mock_test_path unless current_mock_test

    @position = requested_position
    @question = @mock_test.question_at(@position)
    @answer = @mock_test.answer_at(@position)
  end

  def update
    return redirect_to new_mock_test_path unless current_mock_test

    position = requested_position
    number = Integer(params[:answer], exception: false)
    @mock_test.answer(position, number) if (1..4).cover?(number)
    session[:mock_test] = @mock_test.to_session

    redirect_to next_destination(position, params[:move]), status: :see_other
  end

  def result
    redirect_to new_mock_test_path unless current_mock_test
  end

  private

  def current_mock_test
    @mock_test ||= MockTest.from_session(session[:mock_test])
  end

  def requested_position
    params[:position].to_i.clamp(1, MockTest::TOTAL)
  end

  def next_destination(position, move)
    case move
    when "previous" then mock_test_path(position: [position - 1, 1].max)
    when "finish" then mock_test_result_path
    else
      (position < MockTest::TOTAL) ? mock_test_path(position: position + 1) : mock_test_result_path
    end
  end
end
