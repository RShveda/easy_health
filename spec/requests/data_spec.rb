require 'rails_helper'

RSpec.describe 'Data' do
  describe 'GET /data' do
    it 'returns success' do
      get data_path
      expect(response).to have_http_status(:ok)
    end

    it 'renders members in the table' do
      create(:member, member_id: 'MBR00001', first_name: 'Jane', last_name: 'Doe')
      get data_path
      expect(response.body).to include('MBR00001')
      expect(response.body).to include('Jane')
    end

    it 'paginates at 25 per page' do
      30.times do |i|
        create(:member, member_id: format('MBR%05d', i + 1))
      end
      get data_path
      expect(response.body.scan('<tr>').count - 1).to eq(25)
    end

    it 'searches by member_id' do
      create(:member, member_id: 'ABC12345')
      create(:member, member_id: 'XYZ99999')
      get data_path, params: { search: 'ABC12345' }
      expect(response.body).to include('ABC12345')
      expect(response.body).not_to include('XYZ99999')
    end

    it 'searches by first name' do
      create(:member, member_id: 'MBR00001', first_name: 'Alice')
      create(:member, member_id: 'MBR00002', first_name: 'Bob')
      get data_path, params: { search: 'Alice' }
      expect(response.body).to include('Alice')
      expect(response.body).not_to include('Bob')
    end

    it 'searches by last name' do
      create(:member, member_id: 'MBR00001', last_name: 'Garcia')
      create(:member, member_id: 'MBR00002', last_name: 'Williams')
      get data_path, params: { search: 'Garcia' }
      expect(response.body).to include('Garcia')
      expect(response.body).not_to include('Williams')
    end

    it 'displays formatted address' do
      create(:member, member_id: 'MBR00001', address_1: '123 Main St', address_2: 'Apt 4B',
                      city: 'Springfield', state: 'IL', zip: '62701')
      get data_path
      expect(response.body).to include('123 Main St Apt 4B, Springfield, IL 62701')
    end

    it 'shows empty state when no members' do
      get data_path
      expect(response.body).to include('No members found')
    end

    it 'filters by gender' do
      create(:member, :male, member_id: 'MBR00001', first_name: 'John')
      create(:member, member_id: 'MBR00002', first_name: 'Jane', gender: 'F')
      get data_path, params: { gender: 'M' }
      expect(response.body).to include('John')
      expect(response.body).not_to include('Jane')
    end

    it 'filters by state' do
      create(:member, member_id: 'MBR00001', state: 'IL')
      create(:member, member_id: 'MBR00002', state: 'CO')
      get data_path, params: { state: 'IL' }
      expect(response.body).to include('MBR00001')
      expect(response.body).not_to include('MBR00002')
    end

    it 'filters by phone' do
      create(:member, member_id: 'MBR00001', phone: '555-111-2222')
      create(:member, member_id: 'MBR00002', phone: '555-999-8888')
      get data_path, params: { phone: '111' }
      expect(response.body).to include('MBR00001')
      expect(response.body).not_to include('MBR00002')
    end

    it 'filters by date of birth range' do
      create(:member, member_id: 'MBR00001', date_of_birth: Date.new(1980, 1, 15))
      create(:member, member_id: 'MBR00002', date_of_birth: Date.new(2000, 6, 20))
      get data_path, params: { dob_from: '1975-01-01', dob_to: '1990-12-31' }
      expect(response.body).to include('MBR00001')
      expect(response.body).not_to include('MBR00002')
    end
  end

  describe 'GET /data/:id' do
    it 'returns member detail' do
      member = create(:member, member_id: 'ABC12345', first_name: 'John', last_name: 'Doe')
      get datum_path(member)
      expect(response.body).to include('ABC12345')
      expect(response.body).to include('John')
    end

    it 'includes conditions' do
      member = create(:member, :with_conditions)
      get datum_path(member)
      expect(response.body).to include('Diagnosis')
      expect(response.body).to include(member.conditions.first.diagnosis)
    end

    it 'includes medications' do
      member = create(:member, :with_medications)
      get datum_path(member)
      expect(response.body).to include('Medication')
      expect(response.body).to include(member.medications.first.medication)
    end

    it 'shows no conditions message when empty' do
      member = create(:member)
      get datum_path(member)
      expect(response.body).to include('No conditions found')
    end

    it 'shows no medications message when empty' do
      member = create(:member)
      get datum_path(member)
      expect(response.body).to include('No medications found')
    end

    it 'shows edit button' do
      member = create(:member)
      get datum_path(member)
      expect(response.body).to include('Edit')
    end
  end

  describe 'GET /data/:id/edit' do
    it 'returns edit form' do
      member = create(:member, member_id: 'ABC12345', first_name: 'John')
      get edit_datum_path(member)
      expect(response.body).to include('member_first_name')
      expect(response.body).to include('John')
    end
  end

  describe 'PATCH /data/:id' do
    let(:member) { create(:member, member_id: 'ABC12345', first_name: 'John', last_name: 'Doe') }

    it 'updates member with valid params' do
      patch datum_path(member), params: { member: { first_name: 'Jonathan' } }
      expect(response).to have_http_status(:ok)
      expect(member.reload.first_name).to eq('Jonathan')
    end

    it 'shows success message after update' do
      patch datum_path(member), params: { member: { first_name: 'Jonathan' } }
      expect(response.body).to include('Member updated successfully')
    end

    it 'returns validation errors for invalid params' do
      patch datum_path(member), params: { member: { first_name: '' } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include('edit-errors')
    end

    it 'does not allow editing member_id' do
      patch datum_path(member), params: { member: { member_id: 'HACKED01' } }
      expect(member.reload.member_id).to eq('ABC12345')
    end
  end
end
