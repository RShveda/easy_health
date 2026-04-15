require 'rails_helper'

RSpec.describe ConditionRowContract do
  subject(:contract) { described_class.new }

  let(:valid_params) do
    {
      member_id: 'ABC12345',
      diagnosis: 'Type 2 Diabetes Mellitus',
      code: 'E11.9',
      active: 'true'
    }
  end

  describe 'valid input' do
    it 'passes with all valid fields' do
      result = contract.call(valid_params)
      expect(result).to be_success
    end

    it 'passes with blank active (defaults to false)' do
      result = contract.call(valid_params.merge(active: ''))
      expect(result).to be_success
    end

    it 'passes without active field' do
      result = contract.call(valid_params.except(:active))
      expect(result).to be_success
    end
  end

  describe 'member_id' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(member_id: ''))
      expect(result.errors[:member_id]).to include('must be filled')
    end
  end

  describe 'diagnosis' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(diagnosis: ''))
      expect(result.errors[:diagnosis]).to include('must be filled')
    end
  end

  describe 'code' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(code: ''))
      expect(result.errors[:code]).to include('must be filled')
    end

    it 'rejects invalid ICD-10 format' do
      result = contract.call(valid_params.merge(code: 'INVALID'))
      expect(result.errors[:code]).to include('must be a valid ICD-10 format')
    end

    it 'rejects lowercase letter' do
      result = contract.call(valid_params.merge(code: 'e11.9'))
      expect(result.errors[:code]).to include('must be a valid ICD-10 format')
    end

    it 'accepts code without decimal' do
      result = contract.call(valid_params.merge(code: 'E11'))
      expect(result).to be_success
    end

    it 'accepts code with 1-digit decimal' do
      result = contract.call(valid_params.merge(code: 'A00.1'))
      expect(result).to be_success
    end

    it 'accepts code with 4-digit decimal' do
      result = contract.call(valid_params.merge(code: 'J45.998'))
      expect(result).to be_success
    end
  end

  describe 'active' do
    %w[true yes 1 t y false no 0 f n].each do |val|
      it "accepts boolean value '#{val}'" do
        result = contract.call(valid_params.merge(active: val))
        expect(result).to be_success
        expect(result.errors.filter(:active).map(&:to_s)).to be_empty
      end
    end

    it 'rejects invalid boolean string' do
      result = contract.call(valid_params.merge(active: 'maybe'))
      expect(result.errors[:active]).to include('must be a boolean value')
    end
  end
end
