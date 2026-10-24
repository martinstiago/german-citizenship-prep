class Alternative < ApplicationRecord
  belongs_to :question, inverse_of: :alternatives

  validates :number, presence: true, inclusion: {in: 1..4}
  validates :correct, inclusion: {in: [true, false]}
  validate :body_or_image_present

  private

  def body_or_image_present
    return if body.present? || image.present?

    errors.add(:body, "or image must be present")
  end
end
