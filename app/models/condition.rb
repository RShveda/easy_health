class Condition < ApplicationRecord
  belongs_to :member

  validates :diagnosis, presence: true
  validates :code, presence: true,
                   format: { with: /\A[A-Z]\d{2}(\.\d{1,4})?\z/, message: 'must be a valid ICD-10 format' }
end
