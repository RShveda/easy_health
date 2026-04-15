FactoryBot.define do
  factory :member do
    sequence(:member_id) { |n| format('MBR%05d', n) }
    first_name { 'Jane' }
    last_name { 'Doe' }
    date_of_birth { Date.new(1990, 1, 15) }
    gender { 'F' }
    language { 'English' }
    phone { '555-123-4567' }
    address_1 { '123 Main St' }
    city { 'Springfield' }
    state { 'IL' }
    zip { '62701' }

    trait :male do
      first_name { 'John' }
      gender { 'M' }
    end

    trait :with_address_2 do
      address_2 { 'Apt 4B' }
    end

    trait :with_email do
      email { 'jane.doe@example.com' }
    end

    trait :with_conditions do
      after(:create) do |member|
        create_list(:condition, 2, member: member)
      end
    end

    trait :with_medications do
      after(:create) do |member|
        create_list(:medication, 2, member: member)
      end
    end
  end
end
