# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ImportError do
  describe 'associations' do
    it { is_expected.to belong_to(:uploaded_file) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:row_number) }
    it { is_expected.to validate_presence_of(:field_name) }
    it { is_expected.to validate_presence_of(:error_message) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:import_error)).to be_valid
    end
  end
end
