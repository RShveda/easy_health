require 'rails_helper'

RSpec.describe Medication do
  subject(:medication) { build(:medication) }

  describe 'associations' do
    it { is_expected.to belong_to(:member) }
  end

  describe 'validations' do
    it { is_expected.to be_valid }
    it { is_expected.to validate_presence_of(:medication) }
    it { is_expected.to validate_presence_of(:code) }

    context 'with NDC code format' do
      it 'accepts valid NDC codes' do
        %w[0378-1805-01 12345-678-90 1234-5678-01].each do |code|
          medication.code = code
          expect(medication).to be_valid, "expected #{code} to be valid"
        end
      end

      it 'rejects invalid NDC codes' do
        %w[12345 123-456-789-0 ABC-DEF-GH].each do |code|
          medication.code = code
          expect(medication).not_to be_valid, "expected #{code} to be invalid"
        end
      end
    end

    context 'with optional fields' do
      it 'allows blank dosage, route, and frequency' do
        medication.dosage = nil
        medication.route = nil
        medication.frequency = nil
        expect(medication).to be_valid
      end
    end
  end
end
