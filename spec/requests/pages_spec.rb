require 'rails_helper'

RSpec.describe 'Pages' do
  describe 'GET /' do
    it 'returns success' do
      get root_path
      expect(response).to have_http_status(:ok)
    end

    it 'renders the files tab' do
      get root_path
      expect(response.body).to include('Files')
      expect(response.body).to include('EasyHealth')
    end
  end

  describe 'GET /files' do
    it 'returns success' do
      get files_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'GET /data' do
    it 'returns success' do
      get data_path
      expect(response).to have_http_status(:ok)
    end

    it 'renders the members table' do
      get data_path
      expect(response.body).to include('Members')
    end
  end
end
