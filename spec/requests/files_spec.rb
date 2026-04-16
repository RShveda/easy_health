require 'rails_helper'

RSpec.describe 'Files' do
  describe 'GET /files' do
    it 'returns success' do
      get files_path
      expect(response).to have_http_status(:ok)
    end

    it 'renders the uploaded files table' do
      create(:uploaded_file, :complete, file_name: 'test.csv')
      get files_path
      expect(response.body).to include('test.csv')
    end

    it 'paginates at 25 per page' do
      create_list(:uploaded_file, 30, :complete) do |file, i|
        file.update!(file_name: "file_#{i}.csv")
      end
      get files_path
      expect(response.body.scan('<tr>').count - 1).to be <= 25
    end

    it 'searches by file name' do
      create(:uploaded_file, :complete, file_name: 'members_2024.csv', file_type: :conditions)
      create(:uploaded_file, :complete, file_name: 'report_xyz.csv', file_type: :conditions)
      get files_path, params: { search: 'members' }
      expect(response.body).to include('members_2024.csv')
      expect(response.body).not_to include('report_xyz.csv')
    end

    it 'searches by status' do
      create(:uploaded_file, :complete, file_name: 'good.csv')
      create(:uploaded_file, :failed, file_name: 'bad.csv')
      get files_path, params: { search: 'failed' }
      expect(response.body).to include('bad.csv')
      expect(response.body).not_to include('good.csv')
    end

    it 'sorts by file name ascending' do
      create(:uploaded_file, :complete, file_name: 'beta.csv')
      create(:uploaded_file, :complete, file_name: 'alpha.csv')
      get files_path, params: { sort: 'file_name', direction: 'asc' }
      expect(response.body.index('alpha.csv')).to be < response.body.index('beta.csv')
    end
  end

  describe 'POST /files' do
    let(:valid_csv) { fixture_file_upload('valid_members.csv', 'text/csv') }

    before do
      # Use Sidekiq inline mode so jobs execute synchronously in tests
      require 'sidekiq/testing'
      Sidekiq::Testing.inline!
    end

    it 'enqueues a CsvDispatchJob for valid CSV and redirects' do
      post files_path, params: { file: valid_csv, file_type: 'Members' }
      expect(response).to redirect_to(files_path)
      follow_redirect!
      expect(response.body).to include('File uploaded successfully. Processing started.')
    end

    it 'creates an UploadedFile with pending status before processing' do
      # Use fake mode to check the file is created before job runs
      Sidekiq::Testing.fake! do
        post files_path, params: { file: valid_csv, file_type: 'Members' }
        uploaded = UploadedFile.last
        expect(uploaded.status).to eq('pending')
        expect(uploaded.file_name).to eq('valid_members.csv')
      end
    end

    it 'saves file to tmp/uploads directory' do
      Sidekiq::Testing.fake! do
        post files_path, params: { file: valid_csv, file_type: 'Members' }
        uploaded = UploadedFile.last
        # The file path is stored in the job args
        job = CsvDispatchJob.jobs.last
        file_path = job['args'][1]
        expect(file_path).to start_with('tmp/uploads/')
        expect(File.exist?(Rails.root.join(file_path))).to be true
        # Clean up
        FileUtils.rm_f(Rails.root.join(file_path))
      end
    end

    it 'processes rows and sets status to complete for valid CSV' do
      post files_path, params: { file: valid_csv, file_type: 'Members' }
      expect(UploadedFile.last.status).to eq('complete')
      expect(Member.count).to eq(3)
    end

    it 'rejects a non-CSV file' do
      txt = fixture_file_upload('invalid_file.txt', 'text/plain')
      post files_path, params: { file: txt, file_type: 'Members' }
      expect(response.body).to include('Invalid file format')
    end

    it 'rejects CSV with wrong headings' do
      csv = fixture_file_upload('wrong_headings.csv', 'text/csv')
      post files_path, params: { file: csv, file_type: 'Members' }
      expect(response.body).to include('Column headings do not match expected layout')
    end

    it 'handles partial import' do
      csv = fixture_file_upload('mixed_valid_invalid_members.csv', 'text/csv')
      post files_path, params: { file: csv, file_type: 'Members' }
      expect(UploadedFile.last.status).to eq('partial')
      expect(UploadedFile.last.import_errors.count).to be >= 1
    end

    it 'shows error when file is missing' do
      post files_path, params: { file_type: 'Members' }
      expect(response.body).to include('Please select a file type and choose a file')
    end

    it 'shows error when file type is missing' do
      post files_path, params: { file: valid_csv }
      expect(response.body).to include('Please select a file type and choose a file')
    end
  end

  describe 'GET /files/:id/progress' do
    it 'returns JSON with status and progress for a processing file' do
      uploaded_file = create(:uploaded_file, status: :processing, total_rows: 100)
      # Simulate Redis counter
      redis_key = "csv_import:#{uploaded_file.id}:remaining"
      Sidekiq.redis { |conn| conn.set(redis_key, 50) }

      get progress_file_path(uploaded_file), as: :json
      json = response.parsed_body

      expect(response).to have_http_status(:ok)
      expect(json['status']).to eq('processing')
      expect(json['progress']).to eq(50)
      expect(json['total_rows']).to eq(100)

      # Clean up
      Sidekiq.redis { |conn| conn.del(redis_key) }
    end

    it 'returns 100% progress for a completed file' do
      uploaded_file = create(:uploaded_file, :complete, total_rows: 100)

      get progress_file_path(uploaded_file), as: :json
      json = response.parsed_body

      expect(json['status']).to eq('complete')
      expect(json['progress']).to eq(100)
    end
  end
end
