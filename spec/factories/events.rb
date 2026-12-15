FactoryBot.define do
  factory :event do
    sequence(:title) { |n| "もくもく会 第#{n}回" }
    user
  end
end
