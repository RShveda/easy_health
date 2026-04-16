class CsvHeaderValidator
  Result = Struct.new(:valid, :error, :rows, keyword_init: true) do
    def valid? = valid
  end

  def initialize(content_or_path, file_type)
    @file_type = file_type.to_s
    @content_or_path = content_or_path
  end

  def call
    rows = parse_csv
    return Result.new(valid: false, error: rows) if rows.is_a?(String)

    check_headers(rows)
  end

  private

  def parse_csv
    content = read_content
    CSV.parse(content, headers: true)
  rescue CSV::MalformedCSVError => e
    "Malformed CSV: #{e.message}"
  end

  def read_content
    if @content_or_path.respond_to?(:read)
      data = @content_or_path.read.force_encoding('UTF-8')
      @content_or_path.rewind
      data
    elsif File.exist?(@content_or_path.to_s)
      File.read(@content_or_path.to_s, encoding: 'bom|utf-8')
    else
      @content_or_path.to_s.force_encoding('UTF-8')
    end
  end

  def check_headers(rows)
    heading_map = CsvFileTypeConfig.heading_map(@file_type)
    missing = heading_map.keys - rows.headers.compact.map(&:strip)

    if missing.empty?
      Result.new(valid: true, rows: rows)
    else
      Result.new(valid: false, error: "Missing required headers: #{missing.join(', ')}")
    end
  end
end
