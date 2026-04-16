require 'rails_helper'
require 'sidekiq/testing'

RSpec.describe CsvRowJob do
  let(:uploaded_file) { create(:uploaded_file, status: :processing, file_type: :members, total_rows: 1) }

  let(:valid_row_data) do
    {
      'member_id' => 'MBR00001', 'first_name' => 'Jane', 'last_name' => 'Doe',
      'date_of_birth' => '01/15/1990', 'gender' => 'F', 'language' => 'English',
      'phone' => '555-123-4567', 'address_1' => '123 Main St', 'address_2' => 'Apt 4B',
      'city' => 'Springfield', 'state' => 'IL', 'zip' => '62701', 'email' => 'jane@example.com'
    }
  end

  before do
    Sidekiq.redis { |conn| conn.set("csv_import:#{uploaded_file.id}:remaining", 1) }
  end

  after do
    Sidekiq.redis { |conn| conn.del("csv_import:#{uploaded_file.id}:remaining") }
  end

  it 'persists a valid member row' do
    described_class.new.perform(uploaded_file.id, valid_row_data, 2, 'members')
    expect(Member.find_by(member_id: 'MBR00001')).to be_present
  end

  it 'finalizes uploaded_file when last row' do
    described_class.new.perform(uploaded_file.id, valid_row_data, 2, 'members')
    uploaded_file.reload
    expect(uploaded_file.status).to eq('complete')
  end

  it 'creates import error for invalid row' do
    invalid_data = valid_row_data.merge('phone' => 'bad-phone')
    described_class.new.perform(uploaded_file.id, invalid_data, 2, 'members')
    expect(uploaded_file.import_errors.count).to eq(1)
  end

  it 'decrements Redis counter' do
    Sidekiq.redis { |conn| conn.set("csv_import:#{uploaded_file.id}:remaining", 2) }
    described_class.new.perform(uploaded_file.id, valid_row_data, 2, 'members')
    remaining = Sidekiq.redis { |conn| conn.get("csv_import:#{uploaded_file.id}:remaining") }
    expect(remaining.to_i).to eq(1)
  end

  context 'with conditions' do
    let(:uploaded_file) { create(:uploaded_file, status: :processing, file_type: :conditions, total_rows: 1) }
    let(:member) { create(:member, member_id: 'MBR00001') }

    let(:condition_data) do
      { 'member_id' => member.member_id, 'diagnosis' => 'Diabetes', 'code' => 'E11.9', 'active' => 'true' }
    end

    it 'persists a valid condition row' do
      described_class.new.perform(uploaded_file.id, condition_data, 2, 'conditions')
      expect(Condition.count).to eq(1)
    end

    it 'rejects condition for non-existent member' do
      bad_data = condition_data.merge('member_id' => 'ZZZ99999')
      described_class.new.perform(uploaded_file.id, bad_data, 2, 'conditions')
      expect(uploaded_file.import_errors.count).to eq(1)
    end
  end
end
