class CsvImportResult
  attr_reader :rows_imported, :rows_rejected, :row_errors, :file_error

  def initialize
    @rows_imported = 0
    @rows_rejected = 0
    @row_errors = []
    @file_error = nil
  end

  def success?
    @file_error.nil?
  end

  def add_file_error(message)
    @file_error = message
  end

  def record_imported!
    @rows_imported += 1
  end

  def record_rejected!(row_number, errors_hash)
    @rows_rejected += 1
    errors_hash.each do |field, messages|
      Array(messages).each do |message|
        @row_errors << { row: row_number, field: field.to_s, message: message }
      end
    end
  end
end
