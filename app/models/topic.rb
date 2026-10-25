class Topic < ApplicationRecord
  # Tag of the questions that depend on the Bundesland; browsed through the state filter, not as a subject.
  LANDESKUNDE = "landeskunde".freeze

  has_many :question_topics, dependent: :destroy
  has_many :questions, through: :question_topics

  validates :slug, :name, :area, presence: true
  validates :slug, uniqueness: true
  validates :position, presence: true

  scope :ordered, -> { order(:position) }
  scope :general, -> { where.not(slug: LANDESKUNDE) }
end
