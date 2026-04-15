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

    it 'imports a valid members CSV' do
      post files_path, params: { file: valid_csv, file_type: 'Members' }
      expect(response.body).to include('Imported 3 of 3 rows')
      expect(UploadedFile.last.status).to eq('complete')
    end

    it 'imports a valid conditions CSV' do
      %w[MBR00001 MBR00002 MBR00003].each do |mid|
        create(:member, member_id: mid)
      end
      csv = fixture_file_upload('valid_conditions.csv', 'text/csv')
      post files_path, params: { file: csv, file_type: 'Conditions' }
      expect(response.body).to include('Imported 3 of 3 rows')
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
      expect(response.body).to include('Imported 2 of 4 rows')
      expect(response.body).to include('2 rows rejected')
    end

    it 'shows error when file is missing' do
      post files_path, params: { file_type: 'Members' }
      expect(response.body).to include('Please select a file type and choose a file')
    end

    it 'shows error when file type is missing' do
      post files_path, params: { file: valid_csv }
      expect(response.body).to include('Please select a file type and choose a file')
    end

    it 'persists import errors for rejected rows' do
      csv = fixture_file_upload('mixed_valid_invalid_members.csv', 'text/csv')
      post files_path, params: { file: csv, file_type: 'Members' }
      uploaded_file = UploadedFile.last
      expect(uploaded_file.import_errors.count).to be >= 1
    end

    it 'sets status to partial when some rows are rejected' do
      csv = fixture_file_upload('mixed_valid_invalid_members.csv', 'text/csv')
      post files_path, params: { file: csv, file_type: 'Members' }
      expect(UploadedFile.last.status).to eq('partial')
    end

    it 'displays error count in files table' do
      csv = fixture_file_upload('mixed_valid_invalid_members.csv', 'text/csv')
      post files_path, params: { file: csv, file_type: 'Members' }
      get files_path
      expect(response.body).to match(/\d+ errors?/)
    end
  end
end
