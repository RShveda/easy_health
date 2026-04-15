class UploadedFile < ApplicationRecord
  has_many :import_errors, dependent: :destroy

  enum :file_type, { members: 0, conditions: 1, medications: 2 }
  enum :status, { pending: 0, processing: 1, complete: 2, partial: 3, failed: 4 }

  validates :file_name, presence: true
  validates :file_type, presence: true
  validates :uploaded_at, presence: true

  scope :by_name_and_type, ->(name, type) { where(file_name: name, file_type: type) }
end
