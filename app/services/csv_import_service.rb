class CsvImportService
  # Backward-compat aliases — canonical source is CsvFileTypeConfig
  HEADING_MAP = CsvFileTypeConfig::HEADING_MAP
  CONTRACT_MAP = CsvFileTypeConfig::CONTRACT_MAP

  def initialize(file, file_type, start_row: 1)
    @file = file
    @file_type = file_type.to_s
    @start_row = start_row
    @contract = CsvFileTypeConfig.contract(@file_type)&.new
    @heading_map = CsvFileTypeConfig.heading_map(@file_type)
  end

  def call(&)
    @result = CsvImportResult.new
    @uploaded_file = create_uploaded_file
    return tap_result { fail_with('File must be a CSV') } unless valid_extension?

    validation = CsvHeaderValidator.new(@file, @file_type).call
    return tap_result { fail_with(validation.error) } unless validation.valid?

    clear_existing_records(validation.rows)
    process_rows(validation.rows, &)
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

  def clear_existing_records(rows)
    association = CsvFileTypeConfig.association(@file_type)
    return unless association

    member_ids = rows.each_with_object(Set.new) do |row, set|
      mid = row['Member ID']&.strip
      set.add(mid) if mid.present?
    end

    Member.where(member_id: member_ids.to_a).find_each do |member|
      member.public_send(association).delete_all
    end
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
      persist_row(validation.to_h, row_number)
    end
    yield(row_number, @result) if block_given?
  end

  def persist_row(validated_attrs, row_number)
    result = CsvRowPersistenceService.new(@file_type, validated_attrs).call
    if result[:success]
      @result.record_imported!
    else
      @result.record_rejected!(row_number, result[:errors])
    end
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
