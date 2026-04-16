class CsvImportProgress
  TTL = 86_400 # 24 hours

  def initialize(uploaded_file)
    @uploaded_file = uploaded_file
  end

  def redis_key
    "csv_import:#{@uploaded_file.id}:remaining"
  end

  def init_counter(count)
    Sidekiq.redis do |conn|
      conn.set(redis_key, count)
      conn.expire(redis_key, TTL)
    end
  end

  def decrement!
    Sidekiq.redis { |conn| conn.decr(redis_key) }
  end

  def percentage
    return 100 if @uploaded_file.terminal?
    return 0 if @uploaded_file.total_rows.nil? || @uploaded_file.total_rows.zero?

    remaining = Sidekiq.redis { |conn| conn.get(redis_key) }.to_i
    ((1.0 - (remaining.to_f / @uploaded_file.total_rows)) * 100).round
  end

  def cleanup!
    Sidekiq.redis { |conn| conn.del(redis_key) }
  end
end
