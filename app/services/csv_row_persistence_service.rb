class CsvRowPersistenceService
  def initialize(file_type, validated_attrs, duplicate_mode: 'overwrite')
    @file_type = file_type.to_s
    @attrs = validated_attrs.transform_keys(&:to_sym)
    @duplicate_mode = duplicate_mode.to_s
  end

  def call
    case @file_type
    when 'members' then persist_member
    when 'conditions' then persist_condition
    when 'medications' then persist_medication
    else
      CsvRowResult.new(success: false, errors: { base: "Unknown file type: #{@file_type}" })
    end
  end

  private

  def persist_member
    dob = parse_date(@attrs[:date_of_birth])
    db_attrs = @attrs.except(:date_of_birth).merge(date_of_birth: dob)
    member = append? ? Member.new : find_or_initialize_member(dob)
    member.assign_attributes(db_attrs)

    if member.save
      CsvRowResult.new(success: true)
    else
      CsvRowResult.new(success: false, errors: member.errors.messages.transform_values(&:first))
    end
  end

  def persist_condition
    member = resolve_member
    return member unless member.is_a?(Member)

    Condition.create!(member: member, diagnosis: @attrs[:diagnosis],
                      code: @attrs[:code], active: active?(@attrs[:active]))
    CsvRowResult.new(success: true)
  end

  def persist_medication
    member = resolve_member
    return member unless member.is_a?(Member)

    Medication.create!(member: member, medication: @attrs[:medication], code: @attrs[:code],
                       dosage: @attrs[:dosage], route: @attrs[:route], frequency: @attrs[:frequency])
    CsvRowResult.new(success: true)
  end

  def find_or_initialize_member(dob)
    Member.find_by(member_id: @attrs[:member_id]) ||
      Member.find_by(first_name: @attrs[:first_name], last_name: @attrs[:last_name],
                     date_of_birth: dob, gender: @attrs[:gender]) ||
      Member.new
  end

  def resolve_member
    member = Member.find_by(member_id: @attrs[:member_id])
    return member if member

    CsvRowResult.new(success: false, errors: { member_id: "Member ID #{@attrs[:member_id]} does not exist" })
  end

  def active?(value)
    return false if value.blank?

    ConditionRowContract::ACTIVE_TRUE_VALUES.include?(value.to_s.downcase)
  end

  def parse_date(date_string)
    Date.strptime(date_string, '%m/%d/%Y')
  rescue Date::Error, TypeError
    Date.parse(date_string)
  end

  def append?
    @duplicate_mode == 'append'
  end
end
