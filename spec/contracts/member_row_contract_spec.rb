require 'rails_helper'

RSpec.describe MemberRowContract do
  subject(:contract) { described_class.new }

  let(:valid_params) do
    {
      member_id: 'ABC12345',
      first_name: 'Jane',
      last_name: 'Doe',
      date_of_birth: '1990-01-15',
      gender: 'F',
      language: 'English',
      phone: '555-123-4567',
      address_1: '123 Main St',
      city: 'Springfield',
      state: 'IL',
      zip: '62701',
      email: 'jane@example.com'
    }
  end

  describe 'valid input' do
    it 'passes with all valid fields' do
      result = contract.call(valid_params)
      expect(result).to be_success
    end

    it 'passes with optional fields blank' do
      result = contract.call(valid_params.merge(language: '', address_2: '', email: ''))
      expect(result).to be_success
    end

    it 'passes without optional fields' do
      result = contract.call(valid_params.except(:language, :address_2, :email))
      expect(result).to be_success
    end
  end

  describe 'member_id' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(member_id: ''))
      expect(result.errors[:member_id]).to include('must be filled')
    end

    it 'rejects less than 8 characters' do
      result = contract.call(valid_params.merge(member_id: 'SHORT'))
      expect(result.errors[:member_id]).to include('must be exactly 8 alphanumeric characters')
    end

    it 'rejects more than 8 characters' do
      result = contract.call(valid_params.merge(member_id: 'TOOLONGID'))
      expect(result.errors[:member_id]).to include('must be exactly 8 alphanumeric characters')
    end

    it 'rejects special characters' do
      result = contract.call(valid_params.merge(member_id: 'ABC-1234'))
      expect(result.errors[:member_id]).to include('must be exactly 8 alphanumeric characters')
    end

    it 'accepts exactly 8 alphanumeric characters' do
      result = contract.call(valid_params.merge(member_id: 'MBR00001'))
      expect(result).to be_success
    end
  end

  describe 'date_of_birth' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(date_of_birth: ''))
      expect(result.errors[:date_of_birth]).to include('must be filled')
    end

    it 'rejects invalid date' do
      result = contract.call(valid_params.merge(date_of_birth: 'not-a-date'))
      expect(result.errors[:date_of_birth]).to include('must be a valid date')
    end

    it 'accepts YYYY-MM-DD format' do
      result = contract.call(valid_params.merge(date_of_birth: '1990-01-15'))
      expect(result).to be_success
    end

    it 'accepts MM/DD/YYYY format' do
      result = contract.call(valid_params.merge(date_of_birth: '01/15/1990'))
      expect(result).to be_success
    end
  end

  describe 'gender' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(gender: ''))
      expect(result.errors[:gender]).to include('must be filled')
    end

    it 'rejects invalid value' do
      result = contract.call(valid_params.merge(gender: 'X'))
      expect(result.errors[:gender]).to include('must be one of: M, F, U')
    end

    %w[M F U].each do |gender|
      it "accepts '#{gender}'" do
        result = contract.call(valid_params.merge(gender: gender))
        expect(result).to be_success
      end
    end
  end

  describe 'language' do
    it 'rejects invalid value' do
      result = contract.call(valid_params.merge(language: 'French'))
      expect(result.errors[:language]).to include('must be one of: English, Spanish, Other')
    end

    %w[English Spanish Other].each do |lang|
      it "accepts '#{lang}'" do
        result = contract.call(valid_params.merge(language: lang))
        expect(result).to be_success
      end
    end

    it 'accepts blank' do
      result = contract.call(valid_params.merge(language: ''))
      expect(result).to be_success
    end
  end

  describe 'phone' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(phone: ''))
      expect(result.errors[:phone]).to include('must be filled')
    end

    it 'rejects invalid format' do
      result = contract.call(valid_params.merge(phone: '1234567890'))
      expect(result.errors[:phone]).to include('must match format xxx-xxx-xxxx')
    end

    it 'rejects partial format' do
      result = contract.call(valid_params.merge(phone: '555-1234'))
      expect(result.errors[:phone]).to include('must match format xxx-xxx-xxxx')
    end

    it 'accepts valid format' do
      result = contract.call(valid_params.merge(phone: '555-123-4567'))
      expect(result).to be_success
    end
  end

  describe 'required string fields' do
    %i[first_name last_name address_1 city].each do |field|
      it "rejects blank #{field}" do
        result = contract.call(valid_params.merge(field => ''))
        expect(result.errors[field]).to include('must be filled')
      end
    end
  end

  describe 'state' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(state: ''))
      expect(result.errors[:state]).to include('must be filled')
    end

    it 'rejects invalid abbreviation' do
      result = contract.call(valid_params.merge(state: 'ZZ'))
      expect(result.errors[:state]).to include('must be a valid 2-letter US state abbreviation')
    end

    it 'rejects lowercase' do
      result = contract.call(valid_params.merge(state: 'il'))
      expect(result.errors[:state]).to include('must be a valid 2-letter US state abbreviation')
    end

    it 'accepts valid state' do
      result = contract.call(valid_params.merge(state: 'CA'))
      expect(result).to be_success
    end
  end

  describe 'zip' do
    it 'rejects blank' do
      result = contract.call(valid_params.merge(zip: ''))
      expect(result.errors[:zip]).to include('must be filled')
    end

    it 'rejects less than 5 digits' do
      result = contract.call(valid_params.merge(zip: '1234'))
      expect(result.errors[:zip]).to include('must be exactly 5 digits')
    end

    it 'rejects more than 5 digits' do
      result = contract.call(valid_params.merge(zip: '123456'))
      expect(result.errors[:zip]).to include('must be exactly 5 digits')
    end

    it 'rejects non-numeric' do
      result = contract.call(valid_params.merge(zip: 'ABCDE'))
      expect(result.errors[:zip]).to include('must be exactly 5 digits')
    end

    it 'accepts exactly 5 digits' do
      result = contract.call(valid_params.merge(zip: '90210'))
      expect(result).to be_success
    end
  end

  describe 'email' do
    it 'rejects invalid format' do
      result = contract.call(valid_params.merge(email: 'not-an-email'))
      expect(result.errors[:email]).to include('must match format handle@domain.xxx')
    end

    it 'accepts valid email' do
      result = contract.call(valid_params.merge(email: 'user@example.com'))
      expect(result).to be_success
    end

    it 'accepts blank' do
      result = contract.call(valid_params.merge(email: ''))
      expect(result).to be_success
    end
  end
end
