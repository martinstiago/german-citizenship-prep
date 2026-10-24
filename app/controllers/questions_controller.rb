class QuestionsController < ApplicationController
  def index
    @query = params[:q].to_s.strip
    @state = params[:state].presence_in(Question::STATES)
    @general = Question.general.matching(@query).order(:number)
    @state_questions = @state ? Question.for_state(@state).matching(@query).order(:number) : []
  end

  # Answering is a side-effect-free GET: /questions/21?answer=3 is linkable and cacheable.
  def show
    @question = Question.find(params[:id])
    @answer = Integer(params[:answer], exception: false) if params[:answer].in?(%w[1 2 3 4])
    @scope = @question.general? ? Question.general : Question.for_state(@question.state)
    @previous, @next = @question.neighbours_in(@scope)
    @position = @question.position_in(@scope)
    @total = @scope.count
  end
end
