require 'rails_helper'

RSpec.describe CsvFileTypeConfig do
  describe '.heading_map' do
    it 'returns heading map for members' do
      map = described_class.heading_map('members')
      expect(map).to include('Member ID' => :member_id, 'First Name' => :first_name)
    end

    it 'returns heading map for conditions' do
      map = described_class.heading_map('conditions')
      expect(map).to include('Member ID' => :member_id, 'Diagnosis' => :diagnosis)
    end

    it 'raises for unknown type' do
      expect { described_class.heading_map('unknown') }.to raise_error(KeyError)
    end
  end

  describe '.contract' do
    it 'returns MemberRowContract for members' do
      expect(described_class.contract('members')).to eq(MemberRowContract)
    end

    it 'returns ConditionRowContract for conditions' do
      expect(described_class.contract('conditions')).to eq(ConditionRowContract)
    end

    it 'returns MedicationRowContract for medications' do
      expect(described_class.contract('medications')).to eq(MedicationRowContract)
    end
  end

  describe '.valid_type?' do
    it 'returns true for valid types' do
      %w[members conditions medications].each do |type|
        expect(described_class.valid_type?(type)).to be true
      end
    end

    it 'returns false for invalid types' do
      expect(described_class.valid_type?('unknown')).to be false
    end
  end

  describe '.association' do
    it 'returns :conditions for conditions' do
      expect(described_class.association('conditions')).to eq(:conditions)
    end

    it 'returns nil for members' do
      expect(described_class.association('members')).to be_nil
    end
  end
end
