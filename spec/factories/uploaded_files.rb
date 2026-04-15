FactoryBot.define do
  factory :uploaded_file do
    file_name { 'members.csv' }
    file_type { :members }
    status { :pending }
    uploaded_at { Time.current }

    trait :complete do
      status { :complete }
      total_rows { 100 }
    end

    trait :partial do
      status { :partial }
      total_rows { 100 }
      last_processed_row { 50 }
    end

    trait :failed do
      status { :failed }
      error_message { 'Invalid CSV format' }
    end
  end
end
