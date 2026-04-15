class MedicationRowContract < Dry::Validation::Contract
  params do
    required(:member_id).filled(:string)
    required(:medication).filled(:string)
    required(:code).filled(:string)
    optional(:dosage).maybe(:string)
    optional(:route).maybe(:string)
    optional(:frequency).maybe(:string)
  end

  rule(:code) do
    key.failure('must be a valid NDC format') unless /\A\d{4,5}-\d{3,4}-\d{1,2}\z/.match?(value)
  end
end
