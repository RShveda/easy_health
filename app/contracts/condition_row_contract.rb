class ConditionRowContract < Dry::Validation::Contract
  ACTIVE_TRUE_VALUES = %w[true yes 1 t y].freeze
  ACTIVE_FALSE_VALUES = %w[false no 0 f n].freeze
  ACTIVE_ALL_VALUES = (ACTIVE_TRUE_VALUES + ACTIVE_FALSE_VALUES).freeze

  params do
    required(:member_id).filled(:string)
    required(:diagnosis).filled(:string)
    required(:code).filled(:string)
    optional(:active).maybe(:string)
  end

  rule(:code) do
    key.failure('must be a valid ICD-10 format') unless /\A[A-Z]\d{2}(\.\d{1,4})?\z/.match?(value)
  end

  rule(:active) do
    next if value.blank?

    key.failure('must be a boolean value') unless ACTIVE_ALL_VALUES.include?(value.downcase)
  end
end
