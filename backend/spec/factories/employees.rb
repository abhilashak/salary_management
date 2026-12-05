FactoryBot.define do
  factory :employee do
    sequence(:emp_id) { |n| "EMP#{n.to_s.rjust(6, '0')}" }
    sequence(:email) { |n| "employee#{n}@company.com" }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    job_title { Faker::Job.title }
    department { %w[Engineering Sales Marketing HR Finance Operations].sample }
    country { %w[USA India UK Germany France Japan China Brazil].sample }
    salary { Faker::Number.decimal(l_digits: 5, r_digits: 2) }
  end
end
