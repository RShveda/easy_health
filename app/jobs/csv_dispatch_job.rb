class CsvDispatchJob
  include Sidekiq::Job

  sidekiq_options queue: 'default', retry: 3

  def perform(uploaded_file_id, file_path, file_type)
    @uploaded_file = UploadedFile.find(uploaded_file_id)
    @file_type = file_type
    @file_path = file_path
    @heading_map = CsvFileTypeConfig.heading_map(file_type)

    @uploaded_file.update!(status: :processing)

    rows = parse_csv
    return unless rows && valid_headers?(rows)

    dispatch_rows(rows)
  ensure
    FileUtils.rm_f(@file_path)
  end

  private

  def parse_csv
    content = File.read(@file_path, encoding: 'bom|utf-8')
    CSV.parse(content, headers: true)
  rescue CSV::MalformedCSVError => e
    @uploaded_file.update!(status: :failed, error_message: "Malformed CSV: #{e.message}")
    nil
  end

  def valid_headers?(rows)
    missing = @heading_map.keys - rows.headers.compact.map(&:strip)
    return true if missing.empty?

    @uploaded_file.update!(status: :failed, error_message: "Missing required headers: #{missing.join(', ')}")
    false
  end

  def dispatch_rows(rows)
    mapped_rows = collect_mapped_rows(rows)
    return mark_empty if mapped_rows.empty?

    @uploaded_file.update!(total_rows: mapped_rows.size)
    init_redis_counter(mapped_rows.size)
    clear_existing_records(mapped_rows) if %w[conditions medications].include?(@file_type)
    enqueue_row_jobs(mapped_rows)
  end

  def collect_mapped_rows(rows)
    rows.each_with_object([]) do |row, result|
      next if row.fields.all? { |v| v.nil? || v.strip.empty? }

      result << map_row(row)
    end
  end

  def mark_empty
    @uploaded_file.update!(status: :failed, error_message: 'No data rows found')
  end

  def enqueue_row_jobs(mapped_rows)
    mapped_rows.each_with_index do |row_data, index|
      CsvRowJob.perform_async(@uploaded_file.id, row_data.transform_keys(&:to_s), index + 2, @file_type)
    end
  end

  def map_row(row)
    @heading_map.each_with_object({}) do |(header, attr), hash|
      hash[attr] = row[header]&.strip
    end
  end

  def init_redis_counter(count)
    Sidekiq.redis do |conn|
      conn.set(@uploaded_file.redis_remaining_key, count)
      conn.expire(@uploaded_file.redis_remaining_key, 86_400)
    end
  end

  def clear_existing_records(mapped_rows)
    member_ids = mapped_rows.filter_map { |r| r[:member_id] }.uniq
    Member.where(member_id: member_ids).find_each do |member|
      member.public_send(@file_type.to_sym).delete_all
    end
  end
end
