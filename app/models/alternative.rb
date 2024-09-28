class Alternative < ApplicationRecord
  belongs_to :question

  validates :number, presence: true
  validates :correct, inclusion: {in: [true, false]}
end
