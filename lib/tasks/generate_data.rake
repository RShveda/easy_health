# frozen_string_literal: true

# rubocop:disable Metrics/BlockLength
desc 'Generate sample CSV files for Members, Conditions, and Medications'
task generate_data: :environment do
  require 'csv'
  require 'fileutils'

  member_count = ENV.fetch('MEMBER_COUNT', 100).to_i
  conditions_per_member = ENV.fetch('CONDITIONS_PER_MEMBER', 2).to_i
  medications_per_member = ENV.fetch('MEDICATIONS_PER_MEMBER', 3).to_i

  output_dir = Rails.root.join('tmp/sample_data')
  FileUtils.mkdir_p(output_dir)

  # --- Data pools ---

  first_names_male = %w[James John Robert Michael David William Richard Joseph Thomas Charles Daniel Matthew
                        Anthony Mark Donald Steven Paul Andrew Joshua Kenneth]
  first_names_female = %w[Mary Patricia Jennifer Linda Barbara Elizabeth Susan Jessica Sarah Karen Lisa Nancy
                          Betty Margaret Sandra Ashley Dorothy Kimberly Emily Donna]
  last_names = %w[Smith Johnson Williams Brown Jones Garcia Miller Davis Rodriguez Martinez Hernandez Lopez
                  Gonzalez Wilson Anderson Thomas Taylor Moore Jackson Martin Lee Perez Thompson White Harris
                  Sanchez Clark Ramirez Lewis Robinson Walker Young Allen King Wright Scott]

  # Cities with spaces kept in arrays (can't use %w)
  cities_by_state = {
    'CA' => %w[Sacramento Oakland Fresno Bakersfield Riverside],
    'TX' => ['Houston', 'Dallas', 'Austin', 'San Antonio', 'Fort Worth'],
    'NY' => ['New York', 'Buffalo', 'Rochester', 'Syracuse', 'Albany'],
    'FL' => %w[Miami Orlando Tampa Jacksonville Tallahassee],
    'IL' => %w[Chicago Aurora Naperville Joliet Rockford],
    'PA' => %w[Philadelphia Pittsburgh Allentown Erie Reading],
    'OH' => %w[Columbus Cleveland Cincinnati Toledo Akron],
    'GA' => %w[Atlanta Augusta Savannah Athens Macon],
    'NC' => %w[Charlotte Raleigh Durham Greensboro Fayetteville],
    'MI' => %w[Detroit Lansing Flint Dearborn Troy]
  }

  zip_ranges = {
    'CA' => (90_001..96_162), 'TX' => (73_301..79_999), 'NY' => (10_001..14_975),
    'FL' => (32_004..34_997), 'IL' => (60_001..62_999), 'PA' => (15_001..19_640),
    'OH' => (43_001..45_999), 'GA' => (30_002..31_999), 'NC' => (27_006..28_909),
    'MI' => (48_001..49_971)
  }

  street_names = %w[Main Oak Elm Maple Pine Cedar Birch Walnut Cherry Willow Spruce Ash Poplar Hickory
                    Chestnut Sycamore Magnolia Dogwood Laurel Juniper]
  street_types = %w[St Ave Blvd Dr Ln Ct Rd Way Pl Ter]
  apt_prefixes = ['Apt', 'Suite', 'Unit', '#']

  languages = %w[English Spanish Other]
  genders = %w[M F U]
  active_values = %w[true false]

  diagnoses = [
    { diagnosis: 'Essential Hypertension', code: 'I10' },
    { diagnosis: 'Type 2 Diabetes Mellitus without Complications', code: 'E11.9' },
    { diagnosis: 'Major Depressive Disorder, Single Episode', code: 'F32.1' },
    { diagnosis: 'Generalized Anxiety Disorder', code: 'F41.1' },
    { diagnosis: 'Hyperlipidemia, Unspecified', code: 'E78.5' },
    { diagnosis: 'Asthma, Unspecified', code: 'J45.90' },
    { diagnosis: 'Gastro-esophageal Reflux Disease', code: 'K21.0' },
    { diagnosis: 'Chronic Obstructive Pulmonary Disease', code: 'J44.1' },
    { diagnosis: 'Hypothyroidism, Unspecified', code: 'E03.9' },
    { diagnosis: 'Chronic Kidney Disease, Stage 3', code: 'N18.3' },
    { diagnosis: 'Atrial Fibrillation', code: 'I48.91' },
    { diagnosis: 'Osteoarthritis, Unspecified', code: 'M19.90' },
    { diagnosis: 'Iron Deficiency Anemia', code: 'D50.9' },
    { diagnosis: 'Obstructive Sleep Apnea', code: 'G47.33' },
    { diagnosis: 'Allergic Rhinitis, Unspecified', code: 'J30.9' },
    { diagnosis: 'Migraine without Aura', code: 'G43.00' },
    { diagnosis: 'Heart Failure, Unspecified', code: 'I50.9' },
    { diagnosis: 'Low Back Pain', code: 'M54.5' },
    { diagnosis: 'Vitamin D Deficiency', code: 'E55.9' },
    { diagnosis: 'Obesity, Unspecified', code: 'E66.9' }
  ]

  medications_pool = [
    { medication: 'Lisinopril', code: '0591-0408-01', dosage: '10 mg', route: 'Oral', frequency: 'Daily' },
    { medication: 'Metformin HCl', code: '0093-7212-01', dosage: '500 mg', route: 'Oral',
      frequency: 'Twice daily' },
    { medication: 'Amlodipine Besylate', code: '0069-1530-66', dosage: '5 mg', route: 'Oral',
      frequency: 'Daily' },
    { medication: 'Atorvastatin Calcium', code: '0071-0155-23', dosage: '20 mg', route: 'Oral',
      frequency: 'Daily' },
    { medication: 'Omeprazole', code: '0186-5020-31', dosage: '20 mg', route: 'Oral', frequency: 'Daily' },
    { medication: 'Levothyroxine Sodium', code: '0074-6622-13', dosage: '50 mcg', route: 'Oral',
      frequency: 'Daily' },
    { medication: 'Sertraline HCl', code: '0049-4960-60', dosage: '50 mg', route: 'Oral', frequency: 'Daily' },
    { medication: 'Albuterol Sulfate', code: '0173-0682-20', dosage: '90 mcg', route: 'Inhalation',
      frequency: 'As needed' },
    { medication: 'Metoprolol Tartrate', code: '0378-0118-01', dosage: '25 mg', route: 'Oral',
      frequency: 'Twice daily' },
    { medication: 'Losartan Potassium', code: '0093-7365-56', dosage: '50 mg', route: 'Oral',
      frequency: 'Daily' },
    { medication: 'Gabapentin', code: '0228-2636-11', dosage: '300 mg', route: 'Oral',
      frequency: 'Three times daily' },
    { medication: 'Hydrochlorothiazide', code: '0591-0141-01', dosage: '25 mg', route: 'Oral',
      frequency: 'Daily' },
    { medication: 'Simvastatin', code: '0006-0749-31', dosage: '20 mg', route: 'Oral', frequency: 'Daily' },
    { medication: 'Escitalopram Oxalate', code: '0456-2010-01', dosage: '10 mg', route: 'Oral',
      frequency: 'Daily' },
    { medication: 'Pantoprazole Sodium', code: '0008-0841-81', dosage: '40 mg', route: 'Oral',
      frequency: 'Daily' },
    { medication: 'Furosemide', code: '0039-0067-10', dosage: '40 mg', route: 'Oral', frequency: 'Daily' },
    { medication: 'Prednisone', code: '0054-4741-25', dosage: '10 mg', route: 'Oral', frequency: 'Daily' },
    { medication: 'Warfarin Sodium', code: '0056-0172-70', dosage: '5 mg', route: 'Oral', frequency: 'Daily' },
    { medication: 'Ibuprofen', code: '0573-0150-50', dosage: '200 mg', route: 'Oral', frequency: 'As needed' },
    { medication: 'Acetaminophen', code: '0045-0449-10', dosage: '500 mg', route: 'Oral',
      frequency: 'As needed' }
  ]

  # --- Generate member IDs ---

  member_ids = Array.new(member_count) do |i|
    format('%<prefix>s%<num>05d', prefix: ('A'..'Z').to_a.sample(3).join, num: i + 1)
  end

  # --- Members CSV ---

  members_path = output_dir.join('members.csv')
  CSV.open(members_path, 'w') do |csv|
    csv << ['Member ID', 'First Name', 'Last Name', 'Date of Birth', 'Gender', 'Language',
            'Phone', 'Address 1', 'Address 2', 'City', 'State', 'Zip', 'Email']

    member_ids.each do |member_id|
      gender = genders.sample
      first_name = gender == 'F' ? first_names_female.sample : first_names_male.sample
      last_name = last_names.sample
      dob = Date.new(rand(1940..2005), rand(1..12), rand(1..28)).strftime('%m/%d/%Y')
      language = [languages.sample, ''].sample
      phone = format('%<a>03d-%<b>03d-%<c>04d', a: rand(200..999), b: rand(200..999), c: rand(1000..9999))
      state = cities_by_state.keys.sample
      city = cities_by_state[state].sample
      zip = format('%05d', rand(zip_ranges[state]))
      address_1 = "#{rand(100..9999)} #{street_names.sample} #{street_types.sample}"
      address_2 = rand < 0.3 ? "#{apt_prefixes.sample} #{rand(1..999)}" : ''
      email = rand < 0.85 ? "#{first_name.downcase}.#{last_name.downcase}#{rand(1..999)}@example.com" : ''

      csv << [member_id, first_name, last_name, dob, gender, language,
              phone, address_1, address_2, city, state, zip, email]
    end
  end

  puts "Generated #{member_count} members → #{members_path}"

  # --- Conditions CSV ---

  conditions_path = output_dir.join('conditions.csv')
  condition_count = 0
  CSV.open(conditions_path, 'w') do |csv|
    csv << ['Member ID', 'Diagnosis', 'Code', 'Active']

    member_ids.each do |member_id|
      count = rand(0..conditions_per_member)
      diagnoses.sample(count).each do |diag|
        csv << [member_id, diag[:diagnosis], diag[:code], active_values.sample]
        condition_count += 1
      end
    end
  end

  puts "Generated #{condition_count} conditions → #{conditions_path}"

  # --- Medications CSV ---

  medications_path = output_dir.join('medications.csv')
  medication_count = 0
  CSV.open(medications_path, 'w') do |csv|
    csv << ['Member ID', 'Medication', 'Code', 'Dosage', 'Route', 'Frequency']

    member_ids.each do |member_id|
      count = rand(0..medications_per_member)
      medications_pool.sample(count).each do |med|
        csv << [member_id, med[:medication], med[:code], med[:dosage], med[:route], med[:frequency]]
        medication_count += 1
      end
    end
  end

  puts "Generated #{medication_count} medications → #{medications_path}"

  puts "\nAll files written to #{output_dir}"
end
# rubocop:enable Metrics/BlockLength
