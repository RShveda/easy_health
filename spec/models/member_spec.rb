require 'rails_helper'

RSpec.describe Member do
  subject(:member) { build(:member) }

  describe 'associations' do
    it { is_expected.to have_many(:conditions).dependent(:destroy) }
    it { is_expected.to have_many(:medications).dependent(:destroy) }
  end

  describe 'validations' do
    it { is_expected.to be_valid }

    context 'with required fields' do
      %i[member_id first_name last_name date_of_birth gender phone address_1 city state zip].each do |field|
        it { is_expected.to validate_presence_of(field) }
      end
    end

    context 'with member_id' do
      it { is_expected.to validate_uniqueness_of(:member_id) }

      it 'rejects non-8-character IDs' do
        member.member_id = 'SHORT'
        expect(member).not_to be_valid
        expect(member.errors[:member_id]).to include('must be exactly 8 alphanumeric characters')
      end

      it 'rejects IDs with special characters' do
        member.member_id = 'MBR!@#$%'
        expect(member).not_to be_valid
      end

      it 'accepts valid 8-char alphanumeric IDs' do
        member.member_id = 'ABC12345'
        expect(member).to be_valid
      end
    end

    context 'with gender' do
      it { is_expected.to validate_inclusion_of(:gender).in_array(%w[M F U]) }
    end

    context 'with language' do
      it { is_expected.to validate_inclusion_of(:language).in_array(%w[English Spanish Other]) }

      it 'allows blank language' do
        member.language = nil
        expect(member).to be_valid
      end
    end

    context 'with phone format' do
      it 'rejects invalid phone format' do
        member.phone = '5551234567'
        expect(member).not_to be_valid
        expect(member.errors[:phone]).to include('must be in xxx-xxx-xxxx format')
      end

      it 'accepts valid phone format' do
        member.phone = '555-123-4567'
        expect(member).to be_valid
      end
    end

    context 'with state format' do
      it 'rejects lowercase state' do
        member.state = 'il'
        expect(member).not_to be_valid
      end

      it 'rejects 3-letter state' do
        member.state = 'ILL'
        expect(member).not_to be_valid
      end
    end

    context 'with zip format' do
      it 'rejects non-5-digit zip' do
        member.zip = '1234'
        expect(member).not_to be_valid
      end

      it 'rejects zip with letters' do
        member.zip = '1234A'
        expect(member).not_to be_valid
      end
    end

    context 'with email format' do
      it 'allows blank email' do
        member.email = nil
        expect(member).to be_valid
      end

      it 'rejects invalid email' do
        member.email = 'not-an-email'
        expect(member).not_to be_valid
      end

      it 'accepts valid email' do
        member.email = 'test@example.com'
        expect(member).to be_valid
      end
    end
  end

  describe '#formatted_address' do
    it 'formats address without address_2' do
      expect(member.formatted_address).to eq('123 Main St, Springfield, IL 62701')
    end

    it 'formats address with address_2' do
      member.address_2 = 'Apt 4B'
      expect(member.formatted_address).to eq('123 Main St Apt 4B, Springfield, IL 62701')
    end
  end
end
