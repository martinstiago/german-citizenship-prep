class QuestionsController < ApplicationController
  def index
    @questions = Question.all
  end

  def show
    @question = Question.find(params[:id])
    @alternatives = @question.alternatives.order(:number)
  end

  def check
    @question = Question.find(params[:id])
    @alternatives = @question.alternatives.order(:number)
    @selected_alternative = @alternatives.find(params[:alternative_id])

    turbo_stream
  end
end
