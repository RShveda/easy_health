class CsvFileTypeConfig
  TYPES = %w[members conditions medications].freeze

  HEADING_MAP = {
    'members' => {
      'Member ID' => :member_id, 'First Name' => :first_name, 'Last Name' => :last_name,
      'Date of Birth' => :date_of_birth, 'Gender' => :gender, 'Language' => :language,
      'Phone' => :phone, 'Address 1' => :address_1, 'Address 2' => :address_2,
      'City' => :city, 'State' => :state, 'Zip' => :zip, 'Email' => :email
    },
    'conditions' => {
      'Member ID' => :member_id, 'Diagnosis' => :diagnosis, 'Code' => :code, 'Active' => :active
    },
    'medications' => {
      'Member ID' => :member_id, 'Medication' => :medication, 'Code' => :code,
      'Dosage' => :dosage, 'Route' => :route, 'Frequency' => :frequency
    }
  }.freeze

  CONTRACT_MAP = {
    'members' => MemberRowContract,
    'conditions' => ConditionRowContract,
    'medications' => MedicationRowContract
  }.freeze

  ASSOCIATION_MAP = {
    'conditions' => :conditions,
    'medications' => :medications
  }.freeze

  def self.heading_map(file_type)
    HEADING_MAP.fetch(file_type.to_s)
  end

  def self.contract(file_type)
    CONTRACT_MAP.fetch(file_type.to_s)
  end

  def self.valid_type?(file_type)
    TYPES.include?(file_type.to_s)
  end

  def self.association(file_type)
    ASSOCIATION_MAP[file_type.to_s]
  end
end
