class CsvDispatchJob
  include Sidekiq::Job

  sidekiq_options queue: 'default', retry: 3

  def perform(uploaded_file_id, file_path, file_type, duplicate_mode = 'overwrite')
    @uploaded_file = UploadedFile.find(uploaded_file_id)
    @file_type = file_type
    @file_path = file_path
    @duplicate_mode = duplicate_mode

    @uploaded_file.update!(status: :processing)

    validation = CsvHeaderValidator.new(file_path, file_type).call
    return fail_with(validation.error) unless validation.valid?

    dispatch_rows(validation.rows)
  ensure
    FileUtils.rm_f(@file_path)
  end

  private

  def fail_with(message)
    @uploaded_file.update!(status: :failed, error_message: message)
  end

  def dispatch_rows(rows)
    mapped_rows = collect_mapped_rows(rows)
    return fail_with('No data rows found') if mapped_rows.empty?

    @uploaded_file.update!(total_rows: mapped_rows.size)
    CsvImportProgress.new(@uploaded_file).init_counter(mapped_rows.size)
    clear_existing_records(mapped_rows) if overwrite?
    enqueue_row_jobs(mapped_rows)
  end

  def collect_mapped_rows(rows)
    heading_map = CsvFileTypeConfig.heading_map(@file_type)
    rows.each_with_object([]) do |row, result|
      next if row.fields.all? { |v| v.nil? || v.strip.empty? }

      result << heading_map.each_with_object({}) { |(header, attr), hash| hash[attr] = row[header]&.strip }
    end
  end

  def enqueue_row_jobs(mapped_rows)
    mapped_rows.each_with_index do |row_data, index|
      CsvRowJob.perform_async(@uploaded_file.id, row_data.transform_keys(&:to_s), index + 2,
                              @file_type, @duplicate_mode)
    end
  end

  def clear_existing_records(mapped_rows)
    association = CsvFileTypeConfig.association(@file_type)
    return unless association

    member_ids = mapped_rows.filter_map { |r| r[:member_id] }.uniq
    Member.where(member_id: member_ids).find_each do |member|
      member.public_send(association).delete_all
    end
  end

  def overwrite?
    @duplicate_mode == 'overwrite'
  end
end
