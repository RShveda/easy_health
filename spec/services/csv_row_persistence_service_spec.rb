require 'rails_helper'

RSpec.describe CsvRowPersistenceService do
  describe '#call' do
    context 'with members' do
      let(:valid_attrs) do
        {
          member_id: 'MBR00001', first_name: 'Jane', last_name: 'Doe',
          date_of_birth: '01/15/1990', gender: 'F', language: 'English',
          phone: '555-123-4567', address_1: '123 Main St', address_2: 'Apt 4B',
          city: 'Springfield', state: 'IL', zip: '62701', email: 'jane@example.com'
        }
      end

      it 'creates a new member' do
        result = described_class.new('members', valid_attrs).call
        expect(result.success?).to be true
        expect(Member.find_by(member_id: 'MBR00001')).to be_present
      end

      it 'upserts existing member by member_id' do
        create(:member, member_id: 'MBR00001', first_name: 'Old')
        result = described_class.new('members', valid_attrs).call
        expect(result.success?).to be true
        expect(Member.find_by(member_id: 'MBR00001').first_name).to eq('Jane')
      end

      it 'upserts by natural key' do
        create(:member, member_id: 'MBR99999', first_name: 'Jane', last_name: 'Doe',
                        date_of_birth: Date.new(1990, 1, 15), gender: 'F')
        result = described_class.new('members', valid_attrs).call
        expect(result.success?).to be true
        expect(Member.count).to eq(1)
      end
    end

    context 'with append mode' do
      let(:valid_attrs) do
        {
          member_id: 'MBR00001', first_name: 'Jane', last_name: 'Doe',
          date_of_birth: '01/15/1990', gender: 'F', language: 'English',
          phone: '555-123-4567', address_1: '123 Main St', address_2: 'Apt 4B',
          city: 'Springfield', state: 'IL', zip: '62701', email: 'jane@example.com'
        }
      end

      it 'creates a new member even when duplicate exists' do
        create(:member, member_id: 'MBR00001', first_name: 'Old')
        result = described_class.new('members', valid_attrs, duplicate_mode: 'append').call
        expect(result.success?).to be false
        expect(Member.count).to eq(1)
        expect(Member.find_by(member_id: 'MBR00001').first_name).to eq('Old')
      end

      it 'creates a new member when no duplicate exists' do
        result = described_class.new('members', valid_attrs, duplicate_mode: 'append').call
        expect(result.success?).to be true
        expect(Member.count).to eq(1)
      end
    end

    context 'with conditions' do
      let(:member) { create(:member, member_id: 'MBR00001') }
      let(:attrs) do
        { member_id: member.member_id, diagnosis: 'Diabetes', code: 'E11.9', active: 'true' }
      end

      it 'creates a condition' do
        result = described_class.new('conditions', attrs).call
        expect(result.success?).to be true
        expect(Condition.count).to eq(1)
      end

      it 'returns error for non-existent member' do
        bad_attrs = attrs.merge(member_id: 'ZZZ99999')
        result = described_class.new('conditions', bad_attrs).call
        expect(result.success?).to be false
        expect(result.errors).to have_key(:member_id)
      end
    end

    context 'with medications' do
      let(:member) { create(:member, member_id: 'MBR00001') }
      let(:attrs) do
        { member_id: member.member_id, medication: 'Aspirin', code: '12345-678-90' }
      end

      it 'creates a medication' do
        result = described_class.new('medications', attrs).call
        expect(result.success?).to be true
        expect(Medication.count).to eq(1)
      end
    end
  end
end
