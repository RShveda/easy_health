require 'rails_helper'

RSpec.describe CsvImportService do
  let(:fixtures_path) { Rails.root.join('spec/fixtures/files') }

  def fixture_file(name)
    fixtures_path.join(name).to_s
  end

  describe 'file validation' do
    it 'rejects non-CSV files' do
      result = described_class.new(fixture_file('invalid_file.txt'), 'members').call
      expect(result.success?).to be false
      expect(result.file_error).to eq('File must be a CSV')
    end

    it 'rejects malformed CSV content' do
      bad_csv = Tempfile.new(['malformed', '.csv'])
      bad_csv.write("a,b,c\n\"unclosed quote")
      bad_csv.rewind
      bad_csv_path = bad_csv.path
      # Rename to ensure .csv extension
      csv_path = "#{bad_csv_path}.csv"
      FileUtils.cp(bad_csv_path, csv_path)

      result = described_class.new(csv_path, 'members').call
      expect(result.success?).to be false
      expect(result.file_error).to start_with('Malformed CSV')
    ensure
      bad_csv.close!
      FileUtils.rm_f(csv_path)
    end

    it 'creates an UploadedFile with failed status for non-CSV' do
      described_class.new(fixture_file('invalid_file.txt'), 'members').call
      uploaded = UploadedFile.last
      expect(uploaded.status).to eq('failed')
      expect(uploaded.error_message).to eq('File must be a CSV')
    end
  end

  describe 'heading validation' do
    it 'rejects CSV with wrong headings' do
      result = described_class.new(fixture_file('wrong_headings.csv'), 'members').call
      expect(result.success?).to be false
      expect(result.file_error).to include('Missing required headers')
    end

    it 'accepts CSV with all required headings' do
      result = described_class.new(fixture_file('valid_members.csv'), 'members').call
      expect(result.success?).to be true
    end

    it 'accepts CSV with extra columns' do
      csv = Tempfile.new(['extra_cols', '.csv'])
      headers = 'Member ID,First Name,Last Name,Date of Birth,Gender,Language,Phone,Address 1,Address 2,'
      headers += "City,State,Zip,Email,Extra\n"
      csv.write(headers)
      csv.write("MBR00001,Jane,Doe,01/15/1990,F,English,555-123-4567,123 Main St,,Springfield,IL,62701,,bonus\n")
      csv.rewind
      csv_path = "#{csv.path}.csv"
      FileUtils.cp(csv.path, csv_path)

      result = described_class.new(csv_path, 'members').call
      expect(result.success?).to be true
      expect(result.rows_imported).to eq(1)
    ensure
      csv.close!
      FileUtils.rm_f(csv_path)
    end
  end

  describe 'members import' do
    it 'imports all valid member rows' do
      result = described_class.new(fixture_file('valid_members.csv'), 'members').call
      expect(result.rows_imported).to eq(3)
      expect(result.rows_rejected).to eq(0)
      expect(Member.count).to eq(3)
    end

    it 'sets correct attributes on imported members' do
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      member = Member.find_by(member_id: 'MBR00001')

      expect(member.first_name).to eq('Jane')
      expect(member.last_name).to eq('Doe')
      expect(member.date_of_birth).to eq(Date.new(1990, 1, 15))
      expect(member.gender).to eq('F')
      expect(member.language).to eq('English')
      expect(member.phone).to eq('555-123-4567')
      expect(member.address_1).to eq('123 Main St')
      expect(member.address_2).to eq('Apt 4B')
      expect(member.city).to eq('Springfield')
      expect(member.state).to eq('IL')
      expect(member.zip).to eq('62701')
      expect(member.email).to eq('jane.doe@example.com')
    end

    it 'handles optional fields as nil' do
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      member = Member.find_by(member_id: 'MBR00003')
      expect(member.language).to be_nil
      expect(member.email).to be_nil
    end

    it 'imports valid rows and rejects invalid ones' do
      result = described_class.new(fixture_file('mixed_valid_invalid_members.csv'), 'members').call
      expect(result.rows_imported).to eq(2)
      expect(result.rows_rejected).to eq(2)
      expect(result.row_errors.size).to be >= 2
    end

    it 'records row errors with row number and field info' do
      result = described_class.new(fixture_file('mixed_valid_invalid_members.csv'), 'members').call
      missing_name_error = result.row_errors.find { |e| e[:field] == 'last_name' }
      expect(missing_name_error).not_to be_nil
      expect(missing_name_error[:row]).to eq(3)

      bad_phone_error = result.row_errors.find { |e| e[:field] == 'phone' }
      expect(bad_phone_error).not_to be_nil
      expect(bad_phone_error[:row]).to eq(4)
    end

    it 'parses dates in mm/dd/yyyy format' do
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      member = Member.find_by(member_id: 'MBR00002')
      expect(member.date_of_birth).to eq(Date.new(1985, 3, 22))
    end
  end

  describe 'member duplicate handling' do
    it 'updates existing member matched by member_id' do
      create(:member, member_id: 'MBR00001', first_name: 'OldName')
      result = described_class.new(fixture_file('valid_members.csv'), 'members').call

      expect(result.rows_imported).to eq(3)
      expect(Member.count).to eq(3)
      expect(Member.find_by(member_id: 'MBR00001').first_name).to eq('Jane')
    end

    it 'updates existing member matched by natural key' do
      create(:member, member_id: 'OLDID001',
                      first_name: 'Jane', last_name: 'Doe',
                      date_of_birth: Date.new(1990, 1, 15), gender: 'F',
                      phone: '555-000-0000', address_1: '999 Old St',
                      city: 'OldCity', state: 'CA', zip: '90001')

      described_class.new(fixture_file('valid_members.csv'), 'members').call
      member = Member.find_by(first_name: 'Jane', last_name: 'Doe', date_of_birth: Date.new(1990, 1, 15))

      expect(Member.where(first_name: 'Jane', last_name: 'Doe').count).to eq(1)
      expect(member.member_id).to eq('MBR00001')
      expect(member.city).to eq('Springfield')
    end

    it 'does not create duplicates on re-import' do
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      expect(Member.count).to eq(3)
    end
  end

  describe 'conditions import' do
    before do
      create(:member, member_id: 'MBR00001')
      create(:member, member_id: 'MBR00002')
    end

    it 'imports all valid condition rows' do
      result = described_class.new(fixture_file('valid_conditions.csv'), 'conditions').call
      expect(result.rows_imported).to eq(3)
      expect(result.rows_rejected).to eq(0)
      expect(Condition.count).to eq(3)
    end

    it 'rejects conditions for non-existent members' do
      result = described_class.new(fixture_file('conditions_missing_members.csv'), 'conditions').call
      expect(result.rows_imported).to eq(0)
      expect(result.rows_rejected).to eq(2)
      expect(result.row_errors.first[:message]).to include('does not exist')
    end

    it 'coerces active boolean correctly' do
      described_class.new(fixture_file('valid_conditions.csv'), 'conditions').call
      member1_conditions = Member.find_by(member_id: 'MBR00001').conditions.order(:diagnosis)

      hypertension = member1_conditions.find_by(diagnosis: 'Essential Hypertension')
      diabetes = member1_conditions.find_by(diagnosis: 'Type 2 Diabetes Mellitus')
      asthma = Member.find_by(member_id: 'MBR00002').conditions.find_by(diagnosis: 'Asthma')

      expect(diabetes.active).to be true
      expect(hypertension.active).to be true
      expect(asthma.active).to be false
    end

    it 'replaces existing conditions on re-import' do
      member = Member.find_by(member_id: 'MBR00001')
      create(:condition, member: member, diagnosis: 'Old Condition', code: 'A01')

      described_class.new(fixture_file('valid_conditions.csv'), 'conditions').call
      expect(member.conditions.reload.pluck(:diagnosis)).not_to include('Old Condition')
      expect(member.conditions.count).to eq(2)
    end
  end

  describe 'medications import' do
    before do
      create(:member, member_id: 'MBR00001')
      create(:member, member_id: 'MBR00002')
    end

    it 'imports all valid medication rows' do
      result = described_class.new(fixture_file('valid_medications.csv'), 'medications').call
      expect(result.rows_imported).to eq(3)
      expect(result.rows_rejected).to eq(0)
      expect(Medication.count).to eq(3)
    end

    it 'rejects medications for non-existent members' do
      csv = Tempfile.new(['missing_member_meds', '.csv'])
      csv.write("Member ID,Medication,Code,Dosage,Route,Frequency\n")
      csv.write("XYZ99999,Metformin,0378-1805-01,500mg,Oral,Twice daily\n")
      csv.rewind
      csv_path = "#{csv.path}.csv"
      FileUtils.cp(csv.path, csv_path)

      result = described_class.new(csv_path, 'medications').call
      expect(result.rows_rejected).to eq(1)
      expect(result.row_errors.first[:message]).to include('does not exist')
    ensure
      csv.close!
      FileUtils.rm_f(csv_path)
    end

    it 'replaces existing medications on re-import' do
      member = Member.find_by(member_id: 'MBR00001')
      create(:medication, member: member, medication: 'Old Med', code: '0378-1805-01')

      described_class.new(fixture_file('valid_medications.csv'), 'medications').call
      expect(member.medications.reload.pluck(:medication)).not_to include('Old Med')
      expect(member.medications.count).to eq(2)
    end

    it 'sets correct attributes on imported medications' do
      described_class.new(fixture_file('valid_medications.csv'), 'medications').call
      med = Medication.find_by(medication: 'Metformin')

      expect(med.code).to eq('0378-1805-01')
      expect(med.dosage).to eq('500mg')
      expect(med.route).to eq('Oral')
      expect(med.frequency).to eq('Twice daily')
    end
  end

  describe 'UploadedFile tracking' do
    it 'creates an UploadedFile record with processing status' do
      expect do
        described_class.new(fixture_file('valid_members.csv'), 'members').call
      end.to change(UploadedFile, :count).by(1)
    end

    it 'sets complete status when rows are imported' do
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      uploaded = UploadedFile.last
      expect(uploaded.status).to eq('complete')
      expect(uploaded.total_rows).to eq(3)
      expect(uploaded.file_type).to eq('members')
    end

    it 'sets failed status when no rows are imported' do
      result = described_class.new(fixture_file('conditions_missing_members.csv'), 'conditions').call
      uploaded = UploadedFile.last
      expect(uploaded.status).to eq('failed')
      expect(result.rows_imported).to eq(0)
    end

    it 'sets failed status with error for bad file format' do
      described_class.new(fixture_file('invalid_file.txt'), 'members').call
      uploaded = UploadedFile.last
      expect(uploaded.status).to eq('failed')
      expect(uploaded.error_message).to eq('File must be a CSV')
    end

    it 'records uploaded_at timestamp' do
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      expect(UploadedFile.last.uploaded_at).to be_within(5.seconds).of(Time.current)
    end

    it 'tracks last_processed_row' do
      described_class.new(fixture_file('valid_members.csv'), 'members').call
      expect(UploadedFile.last.last_processed_row).to eq(4) # header + 3 data rows
    end
  end

  describe 'start_row parameter' do
    it 'skips rows before start_row' do
      result = described_class.new(fixture_file('valid_members.csv'), 'members', start_row: 2).call
      expect(result.rows_imported).to eq(2)
      expect(Member.count).to eq(2)
      expect(Member.find_by(member_id: 'MBR00001')).to be_nil
    end
  end

  describe 'progress block' do
    it 'yields row number and result for each processed row' do
      progress = []
      described_class.new(fixture_file('valid_members.csv'), 'members').call do |row_number, result|
        progress << { row: row_number, imported: result.rows_imported }
      end

      expect(progress.size).to eq(3)
      expect(progress.first[:row]).to eq(2)
      expect(progress.last[:imported]).to eq(3)
    end
  end
end
