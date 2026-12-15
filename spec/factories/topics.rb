FactoryBot.define do
  factory :topic do
    sequence(:name) { |n| "話題#{n}" }
    category { :learning }
    event
  end
end
