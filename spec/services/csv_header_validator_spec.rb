require 'rails_helper'

RSpec.describe CsvHeaderValidator do
  let(:fixtures_path) { Rails.root.join('spec/fixtures/files') }

  describe '#call' do
    it 'returns valid result for correct headers' do
      result = described_class.new(fixtures_path.join('valid_members.csv').to_s, 'members').call
      expect(result).to be_valid
      expect(result.rows).to be_a(CSV::Table)
    end

    it 'returns invalid result for missing headers' do
      result = described_class.new(fixtures_path.join('wrong_headings.csv').to_s, 'members').call
      expect(result).not_to be_valid
      expect(result.error).to include('Missing required headers')
    end

    it 'returns invalid result for malformed CSV' do
      file = Tempfile.new(['bad', '.csv'])
      file.write("a,b\n\"unclosed")
      file.rewind

      result = described_class.new(file.path, 'members').call
      expect(result).not_to be_valid
      expect(result.error).to start_with('Malformed CSV')
    ensure
      file.close!
    end

    it 'accepts file-like objects (IO)' do
      file = File.open(fixtures_path.join('valid_members.csv'))
      result = described_class.new(file, 'members').call
      expect(result).to be_valid
    ensure
      file.close
    end

    it 'works with conditions file type' do
      result = described_class.new(fixtures_path.join('valid_conditions.csv').to_s, 'conditions').call
      expect(result).to be_valid
    end

    it 'accepts CSV with extra columns' do
      content = "Member ID,First Name,Last Name,Date of Birth,Gender,Language,Phone,"
      content += "Address 1,Address 2,City,State,Zip,Email,Extra\n"
      content += "MBR00001,Jane,Doe,01/15/1990,F,English,555-123-4567,123 Main,,Springfield,IL,62701,,bonus\n"

      result = described_class.new(content, 'members').call
      expect(result).to be_valid
    end
  end
end
