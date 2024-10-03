class QuestionsController < ApplicationController
  def index
    @questions = Question.all
  end

  def show
    @question = Question.includes(:alternatives).find(params[:id])
  end

  def check
    @question = Question.find(params[:id])
    @alternative = @question.alternatives.find(params[:alternative_id])

    turbo_stream
  end
end
