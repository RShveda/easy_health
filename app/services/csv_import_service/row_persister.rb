class CsvImportService
  module RowPersister
    private

    def persist(attrs, row_number)
      case @file_type
      when 'members' then persist_member(attrs, row_number)
      when 'conditions' then persist_condition(attrs, row_number)
      when 'medications' then persist_medication(attrs, row_number)
      end
    end

    def persist_member(attrs, row_number)
      dob = parse_date(attrs[:date_of_birth])
      db_attrs = attrs.except(:date_of_birth).merge(date_of_birth: dob)
      member = find_or_initialize_member(attrs, dob)
      member.assign_attributes(db_attrs)
      save_member(member, row_number)
    end

    def find_or_initialize_member(attrs, dob)
      Member.find_by(member_id: attrs[:member_id]) ||
        Member.find_by(first_name: attrs[:first_name], last_name: attrs[:last_name],
                       date_of_birth: dob, gender: attrs[:gender]) ||
        Member.new
    end

    def save_member(member, row_number)
      if member.save
        @result.record_imported!
      else
        errors_hash = member.errors.messages.transform_values(&:first)
        @result.record_rejected!(row_number, errors_hash)
      end
    end

    def persist_condition(attrs, row_number)
      member = resolve_member(attrs[:member_id], row_number)
      return unless member

      clear_existing_records!(member, :conditions)
      Condition.create!(member: member, diagnosis: attrs[:diagnosis],
                        code: attrs[:code], active: active?(attrs[:active]))
      @result.record_imported!
    end

    def persist_medication(attrs, row_number)
      member = resolve_member(attrs[:member_id], row_number)
      return unless member

      clear_existing_records!(member, :medications)
      Medication.create!(member: member, medication: attrs[:medication], code: attrs[:code],
                         dosage: attrs[:dosage], route: attrs[:route], frequency: attrs[:frequency])
      @result.record_imported!
    end

    def resolve_member(member_id, row_number)
      member = Member.find_by(member_id: member_id)
      @result.record_rejected!(row_number, { member_id: "Member ID #{member_id} does not exist" }) unless member
      member
    end

    def clear_existing_records!(member, association)
      cache_key = "#{association}:#{member.id}"
      return if @cleared_member_ids.include?(cache_key)

      member.public_send(association).delete_all
      @cleared_member_ids.add(cache_key)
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
  end
end
