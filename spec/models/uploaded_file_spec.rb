require 'rails_helper'

RSpec.describe UploadedFile do
  subject(:uploaded_file) { build(:uploaded_file) }

  describe 'associations' do
    it { is_expected.to have_many(:import_errors).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to be_valid }
    it { is_expected.to validate_presence_of(:file_name) }
    it { is_expected.to validate_presence_of(:uploaded_at) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:file_type).with_values(members: 0, conditions: 1, medications: 2) }

    it 'defines status enum' do
      expect(uploaded_file).to define_enum_for(:status)
        .with_values(pending: 0, processing: 1, complete: 2, partial: 3, failed: 4)
    end
  end

  describe '.by_name_and_type' do
    it 'finds files by name and type' do
      file = create(:uploaded_file, file_name: 'test.csv', file_type: :members)
      create(:uploaded_file, file_name: 'other.csv', file_type: :members)

      results = described_class.by_name_and_type('test.csv', :members)
      expect(results).to eq([file])
    end
  end
end
