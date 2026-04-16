class CsvDispatchJob
  include Sidekiq::Job

  sidekiq_options queue: 'default', retry: 3

  def perform(uploaded_file_id, file_path, file_type)
    @uploaded_file = UploadedFile.find(uploaded_file_id)
    @file_type = file_type
    @file_path = file_path
    @heading_map = CsvImportService::HEADING_MAP[file_type]

    @uploaded_file.update!(status: :processing)

    rows = parse_and_validate
    return unless rows

    dispatch_rows(rows)
  ensure
    FileUtils.rm_f(@file_path)
  end

  private

  def parse_and_validate
    content = File.read(@file_path, encoding: 'bom|utf-8')
    rows = CSV.parse(content, headers: true)

    missing = @heading_map.keys - rows.headers.compact.map(&:strip)
    if missing.any?
      @uploaded_file.update!(status: :failed, error_message: "Missing required headers: #{missing.join(', ')}")
      return nil
    end

    rows
  rescue CSV::MalformedCSVError => e
    @uploaded_file.update!(status: :failed, error_message: "Malformed CSV: #{e.message}")
    nil
  end

  def dispatch_rows(rows)
    mapped_rows = []
    rows.each do |row|
      next if row.fields.all? { |v| v.nil? || v.strip.empty? }

      mapped_rows << map_row(row)
    end

    total = mapped_rows.size
    @uploaded_file.update!(total_rows: total)

    if total.zero?
      @uploaded_file.update!(status: :failed, error_message: 'No data rows found')
      return
    end

    set_redis_counter(total)
    clear_existing_records(mapped_rows) if %w[conditions medications].include?(@file_type)

    mapped_rows.each_with_index do |row_data, index|
      row_number = index + 2
      CsvRowJob.perform_async(@uploaded_file.id, row_data.transform_keys(&:to_s), row_number, @file_type)
    end
  end

  def map_row(row)
    @heading_map.each_with_object({}) do |(header, attr), hash|
      hash[attr] = row[header]&.strip
    end
  end

  def set_redis_counter(count)
    Sidekiq.redis do |conn|
      conn.set(@uploaded_file.redis_remaining_key, count)
      conn.expire(@uploaded_file.redis_remaining_key, 86_400)
    end
  end

  def clear_existing_records(mapped_rows)
    member_ids = mapped_rows.map { |r| r[:member_id] }.compact.uniq
    members = Member.where(member_id: member_ids)

    association = @file_type.to_sym
    members.each do |member|
      member.public_send(association).delete_all
    end
  end
end
