class ImportError < ApplicationRecord
  belongs_to :uploaded_file

  validates :row_number, presence: true
  validates :field_name, presence: true
  validates :error_message, presence: true
end
