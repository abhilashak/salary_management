class SalaryInsightsService
  def initialize(employees_scope)
    @employees = employees_scope
  end

  def call
    return empty_insights if @employees.none?

    {
      count: @employees.count,
      min_salary: @employees.minimum(:salary).to_f,
      max_salary: @employees.maximum(:salary).to_f,
      avg_salary: @employees.average(:salary).to_f.round(2),
      by_country: group_by_field(@employees, :country),
      by_job_title: group_by_field(@employees, :job_title),
      by_department: group_by_field(@employees, :department)
    }
  end

  private

  def group_by_field(employees, field)
    employees.group(field)
             .select("#{field},
                      COUNT(*) as employee_count,
                      MIN(salary) as min_salary,
                      MAX(salary) as max_salary,
                      AVG(salary) as avg_salary")
             .order("avg_salary DESC")
             .map do |record|
      {
        field.to_s => record[field],
        "count" => record.employee_count,
        "min_salary" => record.min_salary.to_f,
        "max_salary" => record.max_salary.to_f,
        "avg_salary" => record.avg_salary.to_f.round(2)
      }
    end
  end

  def empty_insights
    {
      count: 0,
      min_salary: 0,
      max_salary: 0,
      avg_salary: 0,
      by_country: [],
      by_job_title: [],
      by_department: []
    }
  end
end
