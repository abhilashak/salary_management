class EmployeeBlueprint < Blueprinter::Base
  identifier :id

  fields :emp_id, :email, :first_name, :last_name, :job_title, :department, :country, :salary

  field :full_name do |employee|
    employee.full_name
  end

  field :created_at do |employee|
    employee.created_at&.iso8601
  end

  field :updated_at do |employee|
    employee.updated_at&.iso8601
  end
end
