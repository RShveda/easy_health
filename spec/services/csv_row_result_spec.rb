require 'rails_helper'

RSpec.describe CsvRowResult do
  describe '#success?' do
    it 'returns true for successful result' do
      result = described_class.new(success: true)
      expect(result).to be_success
    end

    it 'returns false for failed result' do
      result = described_class.new(success: false, errors: { phone: 'invalid' })
      expect(result).not_to be_success
    end
  end

  describe '#errors' do
    it 'returns empty hash for success' do
      result = described_class.new(success: true)
      expect(result.errors).to eq({})
    end

    it 'returns errors hash for failure' do
      result = described_class.new(success: false, errors: { phone: 'invalid' })
      expect(result.errors).to eq(phone: 'invalid')
    end
  end
end
