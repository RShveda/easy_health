# frozen_string_literal: true

require 'rails_helper'

RSpec.describe MemberSearchQuery do
  describe '#call' do
    let!(:john) { create(:member, :male, first_name: 'John', last_name: 'Smith', state: 'IL', phone: '555-111-2222') }
    let!(:jane) do
      create(:member, first_name: 'Jane', last_name: 'Doe', gender: 'F', state: 'CO', phone: '555-999-8888')
    end

    it 'returns all members with no params' do
      results = described_class.new(params: {}).call
      expect(results).to contain_exactly(john, jane)
    end

    it 'searches by name' do
      results = described_class.new(params: { search: 'John' }).call
      expect(results).to eq([john])
    end

    it 'filters by gender' do
      results = described_class.new(params: { gender: 'M' }).call
      expect(results).to eq([john])
    end

    it 'filters by state' do
      results = described_class.new(params: { state: 'CO' }).call
      expect(results).to eq([jane])
    end

    it 'filters by phone' do
      results = described_class.new(params: { phone: '111' }).call
      expect(results).to eq([john])
    end

    it 'filters by date of birth range' do
      john.update!(date_of_birth: Date.new(1980, 1, 15))
      jane.update!(date_of_birth: Date.new(2000, 6, 20))
      results = described_class.new(params: { dob_from: '1975-01-01', dob_to: '1990-12-31' }).call
      expect(results).to eq([john])
    end

    it 'filters by date loaded range' do
      old_member = travel_to(Time.zone.parse('2026-01-15')) { create(:member, first_name: 'Old') }
      new_member = travel_to(Time.zone.parse('2026-04-10')) { create(:member, first_name: 'New') }
      results = described_class.new(params: { loaded_from: '2026-04-01', loaded_to: '2026-04-30' }).call
      expect(results).to include(new_member)
      expect(results).not_to include(old_member)
    end

    it 'combines search with gender filter' do
      create(:member, first_name: 'Bob', last_name: 'Smith', gender: 'F')
      results = described_class.new(params: { search: 'Smith', gender: 'M' }).call
      expect(results).to eq([john])
    end

    it 'ignores blank filter params' do
      results = described_class.new(params: { gender: '', state: '', phone: '' }).call
      expect(results).to contain_exactly(john, jane)
    end
  end
end
