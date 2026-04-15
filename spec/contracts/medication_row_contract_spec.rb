require 'rails_helper'

RSpec.describe MedicationRowContract do
  subject(:contract) { described_class.new }

  let(:valid_params) do
    {
      member_id: 'ABC12345',
      medication: 'Metformin',
      code: '0378-1805-01',
      dosage: '500mg',
      route: 'oral',
      frequency: 'twice daily'
    }
  end

  describe 'valid input' do
    it 'passes with all valid fields' do
      result = contract.call(valid_params)
      expect(result).to be_success
    end

    it 'passes with optional fields blank' do
      result = contract.call(valid_params.merge(dosage: '', route: '', frequency: ''))
      expect(result).to be_success
    end

    it 'passes without optional fields' do
      result = contract.call(valid_params.except(:dosage, :route, :frequency))
      expect(result).to be_success
    end
  end

  describe 'member_id' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(member_id: ''))
      expect(result.errors[:member_id]).to include('must be filled')
    end
  end

  describe 'medication' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(medication: ''))
      expect(result.errors[:medication]).to include('must be filled')
    end
  end

  describe 'code' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(code: ''))
      expect(result.errors[:code]).to include('must be filled')
    end

    it 'rejects invalid NDC format' do
      result = contract.call(valid_params.merge(code: 'INVALID'))
      expect(result.errors[:code]).to include('must be a valid NDC format')
    end

    it 'rejects NDC without dashes' do
      result = contract.call(valid_params.merge(code: '03781805001'))
      expect(result.errors[:code]).to include('must be a valid NDC format')
    end

    it 'accepts 5-4-2 format' do
      result = contract.call(valid_params.merge(code: '12345-678-90'))
      expect(result).to be_success
    end

    it 'accepts 4-4-2 format' do
      result = contract.call(valid_params.merge(code: '0378-1805-01'))
      expect(result).to be_success
    end

    it 'accepts 5-3-2 format' do
      result = contract.call(valid_params.merge(code: '12345-678-01'))
      expect(result).to be_success
    end
  end
end
