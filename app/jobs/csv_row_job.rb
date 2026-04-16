class CsvRowJob
  include Sidekiq::Job

  sidekiq_options queue: 'default', retry: 3

  def perform(uploaded_file_id, row_data, row_number, file_type)
    @uploaded_file = UploadedFile.find(uploaded_file_id)
    attrs = row_data.transform_keys(&:to_sym)

    validate_and_persist(attrs, row_number, file_type)
    finalize_if_last
  end

  private

  def validate_and_persist(attrs, row_number, file_type)
    contract = CsvImportService::CONTRACT_MAP[file_type].new
    validation = contract.call(attrs)

    if validation.failure?
      record_errors(row_number, validation.errors(full: false).to_h)
    else
      persist_row(validation.to_h, row_number, file_type)
    end
  end

  def persist_row(validated_attrs, row_number, file_type)
    result = CsvRowPersistenceService.new(file_type, validated_attrs).call
    return if result[:success]

    record_errors(row_number, result[:errors])
  end

  def record_errors(row_number, errors_hash)
    errors_hash.each do |field, messages|
      Array(messages).each do |message|
        @uploaded_file.import_errors.create!(row_number: row_number, field_name: field.to_s,
                                             error_message: message)
      end
    end
  end

  def finalize_if_last
    remaining = Sidekiq.redis { |conn| conn.decr(@uploaded_file.redis_remaining_key) }
    @uploaded_file.finalize_status! if remaining <= 0
  end
end
