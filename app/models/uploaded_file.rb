class UploadedFile < ApplicationRecord
  has_many :import_errors, dependent: :destroy

  enum :file_type, { members: 0, conditions: 1, medications: 2 }
  enum :status, { pending: 0, processing: 1, complete: 2, partial: 3, failed: 4 }

  validates :file_name, presence: true
  validates :file_type, presence: true
  validates :uploaded_at, presence: true

  scope :by_name_and_type, ->(name, type) { where(file_name: name, file_type: type) }

  TERMINAL_STATUSES = %w[complete partial failed].freeze

  def redis_remaining_key
    "csv_import:#{id}:remaining"
  end

  def progress_percentage
    return 100 if TERMINAL_STATUSES.include?(status)
    return 0 if total_rows.nil? || total_rows.zero?

    remaining = Sidekiq.redis { |conn| conn.get(redis_remaining_key) }.to_i
    ((1.0 - (remaining.to_f / total_rows)) * 100).round
  end

  def finalize_status!
    new_status = determine_final_status
    attrs = { status: new_status }
    attrs[:error_message] = 'No rows were successfully imported' if new_status == :failed
    update!(attrs)
    Sidekiq.redis { |conn| conn.del(redis_remaining_key) }
  end

  def determine_final_status
    rejected = import_errors.count
    imported = (total_rows || 0) - rejected
    return :failed if imported.zero?

    rejected.positive? ? :partial : :complete
  end

  def terminal?
    TERMINAL_STATUSES.include?(status)
  end
end
