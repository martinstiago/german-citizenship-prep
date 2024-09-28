class Question < ApplicationRecord
  has_many :alternatives, dependent: :destroy

  validates :body, presence: true
  validates :number, presence: true, uniqueness: {scope: :state}
end
