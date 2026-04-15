require 'rails_helper'

RSpec.describe Condition do
  subject(:condition) { build(:condition) }

  describe 'associations' do
    it { is_expected.to belong_to(:member) }
  end

  describe 'validations' do
    it { is_expected.to be_valid }
    it { is_expected.to validate_presence_of(:diagnosis) }
    it { is_expected.to validate_presence_of(:code) }

    context 'with ICD-10 code format' do
      it 'accepts valid codes' do
        %w[E11 E11.9 A00.1 Z99.89 J45.998].each do |code|
          condition.code = code
          expect(condition).to be_valid, "expected #{code} to be valid"
        end
      end

      it 'rejects invalid codes' do
        %w[11 E1 EE11 123.4 E11.99999].each do |code|
          condition.code = code
          expect(condition).not_to be_valid, "expected #{code} to be invalid"
        end
      end
    end

    context 'with active field' do
      it 'defaults to false' do
        condition = described_class.new
        expect(condition.active).to be false
      end
    end
  end
end
