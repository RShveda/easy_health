require 'rails_helper'

RSpec.describe CsvImportProgress do
  let(:uploaded_file) { create(:uploaded_file, status: :processing, total_rows: 10) }
  let(:progress) { described_class.new(uploaded_file) }

  after do
    Sidekiq.redis { |conn| conn.del(progress.redis_key) }
  end

  describe '#init_counter' do
    it 'sets the Redis counter' do
      progress.init_counter(10)
      value = Sidekiq.redis { |conn| conn.get(progress.redis_key) }
      expect(value.to_i).to eq(10)
    end
  end

  describe '#decrement!' do
    it 'decrements the counter and returns remaining' do
      progress.init_counter(5)
      remaining = progress.decrement!
      expect(remaining).to eq(4)
    end
  end

  describe '#percentage' do
    it 'returns percentage based on remaining counter' do
      progress.init_counter(5)
      expect(progress.percentage).to eq(50)
    end

    it 'returns 100 for terminal status' do
      uploaded_file.update!(status: :complete)
      expect(progress.percentage).to eq(100)
    end

    it 'returns 0 when total_rows is nil' do
      uploaded_file.update!(total_rows: nil)
      expect(progress.percentage).to eq(0)
    end
  end

  describe '#cleanup!' do
    it 'deletes the Redis key' do
      progress.init_counter(5)
      progress.cleanup!
      value = Sidekiq.redis { |conn| conn.get(progress.redis_key) }
      expect(value).to be_nil
    end
  end
end
