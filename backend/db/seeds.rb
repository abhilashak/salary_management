# Seed script for generating 10,000 employees
# This script is idempotent - it can be run multiple times safely
# Performance target: < 5 seconds for 10,000 records

puts "🌱 Starting seed process..."
start_time = Time.current

# Load name data files
first_names = File.readlines(Rails.root.join("db/data/first_names.txt")).map(&:strip)
last_names = File.readlines(Rails.root.join("db/data/last_names.txt")).map(&:strip)

puts "📝 Loaded #{first_names.size} first names and #{last_names.size} last names"

# Configuration
EMPLOYEE_COUNT = 10_000
COUNTRIES = %w[USA India UK Germany France Japan China Brazil].freeze
DEPARTMENTS = %w[Engineering Sales Marketing HR Finance Operations].freeze
JOB_TITLES = [
  "Software Engineer", "Senior Software Engineer", "Staff Engineer",
  "Engineering Manager", "Director of Engineering",
  "Sales Representative", "Sales Manager", "VP of Sales",
  "Marketing Specialist", "Marketing Manager", "VP of Marketing",
  "HR Specialist", "HR Manager", "VP of HR",
  "Financial Analyst", "Accountant", "Finance Manager", "VP of Finance",
  "Operations Specialist", "Operations Manager", "VP of Operations",
  "Product Manager", "Senior Product Manager", "VP of Product",
  "Data Analyst", "Data Scientist", "Senior Data Scientist"
].freeze

# Step 1: Clear existing data (idempotency)
puts "🗑️  Clearing existing employees..."
Employee.delete_all
puts "✅ Cleared #{Employee.count} employees"

# Step 2: Generate and insert in batches
puts "🏗️  Generating and inserting #{EMPLOYEE_COUNT} employees in batches..."
insert_start = Time.current

BATCH_SIZE = 1000
total_inserted = 0

ActiveRecord::Base.transaction do
  (EMPLOYEE_COUNT / BATCH_SIZE).times do |batch_num|
    batch_data = []

    BATCH_SIZE.times do |i|
      record_num = (batch_num * BATCH_SIZE) + i + 1
      batch_data << {
        emp_id: "EMP#{record_num.to_s.rjust(6, '0')}",
        email: "employee#{record_num}@company.com",
        first_name: first_names.sample,
        last_name: last_names.sample,
        job_title: JOB_TITLES.sample,
        department: DEPARTMENTS.sample,
        country: COUNTRIES.sample,
        salary: rand(40_000.0..150_000.0).round(2),
        created_at: Time.current,
        updated_at: Time.current
      }
    end

    Employee.insert_all(batch_data)
    total_inserted += batch_data.size
    puts "  ✅ Inserted batch #{batch_num + 1}/#{EMPLOYEE_COUNT / BATCH_SIZE} (#{total_inserted} total)"
  end
end

insert_time = Time.current - insert_start
puts "✅ Inserted #{Employee.count} employees in #{insert_time.round(2)}s"

# Summary
total_time = Time.current - start_time
puts "\n📊 Seed Summary:"
puts "  Total employees: #{Employee.count}"
puts "  Countries: #{Employee.distinct.count(:country)}"
puts "  Departments: #{Employee.distinct.count(:department)}"
puts "  Job titles: #{Employee.distinct.count(:job_title)}"
puts "  Salary range: $#{Employee.minimum(:salary).to_i} - $#{Employee.maximum(:salary).to_i}"
puts "  Total time: #{total_time.round(2)}s"
puts "\n✨ Seed completed successfully!"
