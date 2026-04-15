class MemberRowContract < Dry::Validation::Contract
  US_STATES = %w[
    AL AK AZ AR CA CO CT DE FL GA HI ID IL IN IA KS KY LA ME MD
    MA MI MN MS MO MT NE NV NH NJ NM NY NC ND OH OK OR PA RI SC
    SD TN TX UT VT VA WA WV WI WY DC
  ].freeze

  params do
    required(:member_id).filled(:string)
    required(:first_name).filled(:string)
    required(:last_name).filled(:string)
    required(:date_of_birth).filled(:string)
    required(:gender).filled(:string)
    optional(:language).maybe(:string)
    required(:phone).filled(:string)
    required(:address_1).filled(:string)
    optional(:address_2).maybe(:string)
    required(:city).filled(:string)
    required(:state).filled(:string)
    required(:zip).filled(:string)
    optional(:email).maybe(:string)
  end

  rule(:member_id) do
    key.failure('must be exactly 8 alphanumeric characters') unless /\A[A-Za-z0-9]{8}\z/.match?(value)
  end

  rule(:date_of_birth) do
    Date.strptime(value, '%m/%d/%Y')
  rescue Date::Error, TypeError
    begin
      Date.parse(value)
    rescue Date::Error, TypeError
      key.failure('must be a valid date')
    end
  end

  rule(:gender) do
    key.failure('must be one of: M, F, U') unless %w[M F U].include?(value)
  end

  rule(:language) do
    next if value.blank?

    key.failure('must be one of: English, Spanish, Other') unless %w[English Spanish Other].include?(value)
  end

  rule(:phone) do
    key.failure('must match format xxx-xxx-xxxx') unless /\A\d{3}-\d{3}-\d{4}\z/.match?(value)
  end

  rule(:state) do
    key.failure('must be a valid 2-letter US state abbreviation') unless US_STATES.include?(value)
  end

  rule(:zip) do
    key.failure('must be exactly 5 digits') unless /\A\d{5}\z/.match?(value)
  end

  rule(:email) do
    next if value.blank?

    key.failure('must match format handle@domain.xxx') unless URI::MailTo::EMAIL_REGEXP.match?(value)
  end
end
