class Alternative < ApplicationRecord
  belongs_to :question

  validates :number, presence: true
  validates :correct, presence: true
end
