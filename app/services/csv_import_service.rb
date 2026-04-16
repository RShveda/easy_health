class CsvImportService
  include RowPersister

  # Backward-compat aliases — canonical source is CsvFileTypeConfig
  HEADING_MAP = CsvFileTypeConfig::HEADING_MAP
  CONTRACT_MAP = CsvFileTypeConfig::CONTRACT_MAP

  def initialize(file, file_type, start_row: 1)
    @file = file
    @file_type = file_type.to_s
    @start_row = start_row
    @contract = CsvFileTypeConfig.contract(@file_type)&.new
    @heading_map = CsvFileTypeConfig.heading_map(@file_type)
    @cleared_member_ids = Set.new
  end

  def call(&)
    @result = CsvImportResult.new
    @uploaded_file = create_uploaded_file
    return tap_result { fail_with('File must be a CSV') } unless valid_extension?

    rows = parse_csv(read_content)
    return @result unless @result.success? && valid_headings?(rows)

    process_rows(rows, &)
    finalize
    @result
  end

  private

  def create_uploaded_file
    UploadedFile.create!(file_name: filename, file_type: @file_type, status: :processing, uploaded_at: Time.current)
  end

  def filename
    @file.respond_to?(:original_filename) ? @file.original_filename : File.basename(@file.to_s)
  end

  def valid_extension? = filename.to_s.downcase.end_with?('.csv')

  def read_content
    @file.respond_to?(:read) ? @file.read.force_encoding('UTF-8') : File.read(@file.to_s, encoding: 'bom|utf-8')
  end

  def parse_csv(content)
    CSV.parse(content, headers: true)
  rescue CSV::MalformedCSVError => e
    fail_with("Malformed CSV: #{e.message}")
    nil
  end

  def valid_headings?(rows)
    return false if rows.nil?

    missing = @heading_map.keys - rows.headers.compact.map(&:strip)
    return true if missing.empty?

    fail_with("Missing required headers: #{missing.join(', ')}")
    false
  end

  def process_rows(rows, &)
    rows.each_with_index do |row, index|
      row_number = index + 2
      next if row_number < @start_row + 1
      next if row.fields.all? { |v| v.nil? || v.strip.empty? }

      process_single_row(row, row_number, &)
    end
  end

  def process_single_row(row, row_number)
    attrs = map_row(row)
    validation = @contract.call(attrs)
    if validation.failure?
      @result.record_rejected!(row_number, validation.errors(full: false).to_h)
    else
      persist(validation.to_h, row_number)
    end
    yield(row_number, @result) if block_given?
    # Row tracking handled by Redis counter in async mode
  end

  def map_row(row)
    @heading_map.each_with_object({}) do |(header, attr), hash|
      hash[attr] = row[header]&.strip
    end
  end

  def tap_result
    yield
    @result
  end

  def fail_with(message)
    @result.add_file_error(message)
    @uploaded_file.update!(status: :failed, error_message: message)
  end

  def finalize
    persist_import_errors
    status = determine_status
    attrs = { status: status, total_rows: @result.rows_imported + @result.rows_rejected }
    attrs[:error_message] = 'No rows were successfully imported' unless @result.rows_imported.positive?
    @uploaded_file.update!(attrs)
  end

  def determine_status
    if @result.rows_imported.zero?
      :failed
    elsif @result.rows_rejected.positive?
      :partial
    else
      :complete
    end
  end

  def persist_import_errors
    @result.row_errors.each do |error|
      @uploaded_file.import_errors.create!(row_number: error[:row], field_name: error[:field],
                                           error_message: error[:message])
    end
  end
end
