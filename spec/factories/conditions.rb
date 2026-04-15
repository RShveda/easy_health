FactoryBot.define do
  factory :condition do
    member
    diagnosis { 'Type 2 Diabetes Mellitus' }
    code { 'E11.9' }
    active { true }

    trait :inactive do
      active { false }
    end
  end
end
