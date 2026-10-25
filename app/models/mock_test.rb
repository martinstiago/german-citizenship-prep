# A practice test of 30 general questions and 3 for the chosen Bundesland.
# The test lives in the session as plain data (see MockTestsController), so it needs no account.
class MockTest
  GENERAL_COUNT = 30
  STATE_COUNT = 3
  TOTAL = GENERAL_COUNT + STATE_COUNT
  PASS_MARK = 17

  attr_reader :state, :question_ids, :answers

  def self.build(state)
    general_ids = Question.general.order(Arel.sql("RANDOM()")).limit(GENERAL_COUNT).pluck(:id)
    state_ids = Question.for_state(state).order(Arel.sql("RANDOM()")).limit(STATE_COUNT).pluck(:id)
    new(state: state, question_ids: general_ids + state_ids, answers: Array.new(TOTAL))
  end

  def self.from_session(data)
    return if data.blank?

    new(state: data["state"], question_ids: data["question_ids"], answers: data["answers"])
  end

  def initialize(state:, question_ids:, answers:)
    @state = state
    @question_ids = question_ids
    @answers = answers
  end

  def to_session
    {"state" => state, "question_ids" => question_ids, "answers" => answers}
  end

  def questions
    @questions ||= Question.includes(:alternatives).index_by(&:id).values_at(*question_ids)
  end

  def question_at(position)
    questions[position - 1]
  end

  def answer_at(position)
    answers[position - 1]
  end

  def answer(position, number)
    @answers = answers.dup.tap { |copy| copy[position - 1] = number }
    self
  end

  def answered_count
    answers.compact.size
  end

  def correct?(position)
    answer_at(position) == question_at(position).correct_alternative.number
  end

  def score
    (1..TOTAL).count { |position| correct?(position) }
  end

  # Positions that were answered wrongly or not at all.
  def missed_positions
    (1..TOTAL).reject { |position| correct?(position) }
  end
end
