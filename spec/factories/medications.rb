FactoryBot.define do
  factory :medication do
    member
    medication { 'Metformin' }
    code { '0378-1805-01' }
    dosage { '500mg' }
    route { 'oral' }
    frequency { 'twice daily' }
  end
end
