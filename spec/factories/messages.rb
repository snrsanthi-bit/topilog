FactoryBot.define do
  factory :message do
    sequence(:speaker_name) { |n| "発言者#{n}" }
    content { "こんばんは" }
    posted_at { Time.zone.local(2026, 6, 23, 20, 0) }
    event
  end
end
