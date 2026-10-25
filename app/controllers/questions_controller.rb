class QuestionsController < ApplicationController
  PER_PAGE = 25

  # Landing page: browse by subject or pick one Bundesland.
  def home
    @topics = Topic.ordered.general
    @topic_counts = QuestionTopic.group(:topic_id).count
    @state_counts = Question.where.not(state: nil).group(:state).count
  end

  # Either the general questions (optionally filtered by subject) or one Bundesland's questions, never both.
  def index
    @query = params[:q].to_s.strip
    @topic, @state = resolve_tag(params[:tag])
    @topics = Topic.ordered.general
    @topic_counts = QuestionTopic.joins(:question).where(questions: {state: nil}).group(:topic_id).count
    @state_counts = Question.where.not(state: nil).group(:state).count
    session[:state] = @state if @state

    base = @state ? Question.for_state(@state) : Question.general
    scope = base.filtered(topic: @topic&.slug, query: @query).catalogue_order
    @total = scope.count
    @pages = [(@total.to_f / PER_PAGE).ceil, 1].max
    @page = params[:page].to_i.clamp(1, @pages)
    @from = (@page - 1) * PER_PAGE + 1
    @to = [@page * PER_PAGE, @total].min
    @questions = scope.offset(@from - 1).limit(PER_PAGE)
  end

  # Answering is a side-effect-free GET: /questions/21?answer=3 is linkable and cacheable.
  def show
    @question = Question.find(params[:id])
    @answer = Integer(params[:answer], exception: false) if params[:answer].in?(%w[1 2 3 4])
    @query = params[:q].to_s.strip
    @topic, = resolve_tag(params[:tag])
    @scope = catalogue_scope_for(@question)
    @previous, @next = @question.neighbours_in(@scope)
    @position = @question.position_in(@scope)
    @total = @scope.count
  end

  private

  # One filter for the list: a subject (general questions) or a Bundesland (its own questions).
  # Returns [topic, state]; both are nil when the tag is unknown or missing.
  def resolve_tag(tag)
    return [Topic.general.find_by(slug: tag), nil] if Topic.general.exists?(slug: tag)

    [nil, Question::STATES.find { |state| state.parameterize == tag }]
  end

  # Prev/next follow the same subject and search as the list the visitor came from, when the question is part of it.
  def catalogue_scope_for(question)
    base = question.general? ? Question.general : Question.for_state(question.state)
    filtered = base.filtered(topic: @topic&.slug, query: @query)
    filtered.exists?(question.id) ? filtered : base
  end
end
