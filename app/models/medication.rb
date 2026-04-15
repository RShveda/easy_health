class Medication < ApplicationRecord
  belongs_to :member

  validates :medication, presence: true
  validates :code, presence: true,
                   format: { with: /\A\d{4,5}-\d{3,4}-\d{1,2}\z/, message: 'must be a valid NDC format' }
end
