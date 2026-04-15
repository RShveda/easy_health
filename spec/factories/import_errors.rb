FactoryBot.define do
  factory :import_error do
    uploaded_file
    sequence(:row_number) { |n| n + 1 }
    field_name { 'phone' }
    error_message { 'must match format xxx-xxx-xxxx' }
  end
end
