FactoryBot.define do
  factory :loan do
    user { create(:user) }
    mrp { "10000000" }
    dp { "2000000" }
    vehicle_year { 2024 }
    sequence(:police_number) { |n| "POL-#{n}" }
    sequence(:machine_number) { |n| "MCH-#{n}" }
    status { :pending }

    trait :approved do
      status { :approved }
    end

    trait :rejected do
      status { :rejected }
    end
  end
end
