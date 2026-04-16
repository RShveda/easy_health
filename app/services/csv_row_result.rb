class CsvRowResult
  attr_reader :errors

  def initialize(success:, errors: {})
    @success = success
    @errors = errors
  end

  def success?
    @success
  end
end
