class Question < ApplicationRecord
  STATES = %w[
    Baden-Württemberg Bayern Berlin Brandenburg Bremen Hamburg Hessen
    Mecklenburg-Vorpommern Niedersachsen Nordrhein-Westfalen Rheinland-Pfalz
    Saarland Sachsen Sachsen-Anhalt Schleswig-Holstein Thüringen
  ].freeze

  has_many :alternatives, -> { order(:number) }, dependent: :destroy, inverse_of: :question
  has_many :question_topics, dependent: :destroy
  has_many :topics, through: :question_topics

  validates :body, presence: true
  validates :number, presence: true, uniqueness: {scope: :state}
  validate :exactly_one_correct_alternative

  scope :general, -> { where(state: nil) }
  scope :for_state, ->(state) { where(state: state) }
  scope :catalogue_order, -> { order(Arel.sql("state IS NOT NULL"), :state, :number) }

  # Free-text search over the question and its answers, or an exact number match when the query is numeric.
  def self.matching(query)
    return all if query.blank?

    where(<<~SQL.squish, pattern: "%#{sanitize_sql_like(query)}%", number: query.to_i)
      questions.body LIKE :pattern
        OR questions.number = :number
        OR questions.id IN (SELECT question_id FROM alternatives WHERE alternatives.body LIKE :pattern)
    SQL
  end

  def self.tagged(slug)
    where(id: QuestionTopic.joins(:topic).where(topics: {slug: slug}).select(:question_id))
  end

  # Narrows the catalogue to a subject and/or search term; blank arguments leave it unchanged.
  def self.filtered(topic: nil, query: nil)
    scope = all
    scope = scope.tagged(topic) if topic.present?
    scope.matching(query)
  end

  def general?
    state.nil?
  end

  def correct_alternative
    alternatives.find(&:correct?)
  end

  # Previous and next question within the given scope (e.g. Question.general or Question.for_state("Berlin")).
  def neighbours_in(scope)
    ordered = scope.catalogue_order.to_a
    index = ordered.index(self)
    return [nil, nil] unless index

    [index.positive? ? ordered[index - 1] : nil, ordered[index + 1]]
  end

  def position_in(scope)
    scope.catalogue_order.pluck(:id).index(id) + 1
  end

  private

  def exactly_one_correct_alternative
    return if alternatives.reject(&:marked_for_destruction?).count(&:correct?) == 1

    errors.add(:alternatives, "must include exactly one correct answer")
  end
end
