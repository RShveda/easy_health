require 'rails_helper'
require 'sidekiq/testing'

RSpec.describe CsvDispatchJob do
  let(:uploaded_file) { create(:uploaded_file, status: :pending, file_type: :members) }
  let(:fixture_path) { Rails.root.join('spec', 'fixtures', 'files', 'valid_members.csv') }
  let(:tmp_path) { Rails.root.join('tmp', 'uploads', "#{SecureRandom.uuid}.csv") }

  before do
    FileUtils.mkdir_p(Rails.root.join('tmp', 'uploads'))
    FileUtils.cp(fixture_path, tmp_path)
  end

  after do
    FileUtils.rm_f(tmp_path)
  end

  it 'transitions uploaded_file to processing' do
    Sidekiq::Testing.fake! do
      described_class.new.perform(uploaded_file.id, tmp_path.to_s, 'members')
      uploaded_file.reload
      expect(uploaded_file.status).to eq('processing').or eq('complete')
    end
  end

  it 'sets total_rows on uploaded_file' do
    Sidekiq::Testing.inline! do
      described_class.new.perform(uploaded_file.id, tmp_path.to_s, 'members')
      uploaded_file.reload
      expect(uploaded_file.total_rows).to eq(3)
    end
  end

  it 'enqueues CsvRowJob for each data row' do
    Sidekiq::Testing.fake! do
      described_class.new.perform(uploaded_file.id, tmp_path.to_s, 'members')
      expect(CsvRowJob.jobs.size).to eq(3)
    end
  end

  it 'deletes the file after dispatching' do
    Sidekiq::Testing.fake! do
      described_class.new.perform(uploaded_file.id, tmp_path.to_s, 'members')
      expect(File.exist?(tmp_path)).to be false
    end
  end

  it 'sets Redis counter to number of rows' do
    Sidekiq::Testing.fake! do
      described_class.new.perform(uploaded_file.id, tmp_path.to_s, 'members')
      remaining = Sidekiq.redis { |conn| conn.get("csv_import:#{uploaded_file.id}:remaining") }
      expect(remaining.to_i).to eq(3)
      # Clean up
      Sidekiq.redis { |conn| conn.del("csv_import:#{uploaded_file.id}:remaining") }
    end
  end

  it 'marks file as failed for invalid headers' do
    bad_csv = Rails.root.join('tmp', 'uploads', "#{SecureRandom.uuid}.csv")
    FileUtils.cp(Rails.root.join('spec', 'fixtures', 'files', 'wrong_headings.csv'), bad_csv)

    described_class.new.perform(uploaded_file.id, bad_csv.to_s, 'members')
    uploaded_file.reload
    expect(uploaded_file.status).to eq('failed')
    expect(uploaded_file.error_message).to include('Missing required headers')

    FileUtils.rm_f(bad_csv)
  end
end
