class Api::V1::SalaryInsightsController < ApplicationController
  # GET /api/v1/salary_insights
  def index
    employees = Employee.all
    employees = apply_filters(employees)

    insights = calculate_insights(employees)

    render json: insights, status: :ok
  end

  private

  def apply_filters(scope)
    scope = scope.where(country: params[:country]) if params[:country].present?
    scope = scope.where(job_title: params[:job_title]) if params[:job_title].present?
    scope = scope.where(department: params[:department]) if params[:department].present?
    scope = scope.where("salary >= ?", params[:min_salary]) if params[:min_salary].present?
    scope = scope.where("salary <= ?", params[:max_salary]) if params[:max_salary].present?
    scope
  end

  def calculate_insights(employees)
    return empty_insights if employees.none?

    {
      count: employees.count,
      min_salary: employees.minimum(:salary),
      max_salary: employees.maximum(:salary),
      avg_salary: employees.average(:salary).to_f.round(2),
      by_country: group_by_field(employees, :country),
      by_job_title: group_by_field(employees, :job_title),
      by_department: group_by_field(employees, :department)
    }
  end

  def group_by_field(employees, field)
    employees.group(field)
             .select("#{field},
                      COUNT(*) as count,
                      MIN(salary) as min_salary,
                      MAX(salary) as max_salary,
                      AVG(salary) as avg_salary")
             .order("avg_salary DESC")
             .map do |record|
      {
        field.to_s => record.send(field),
        count: record.count,
        min_salary: record.min_salary.to_f,
        max_salary: record.max_salary.to_f,
        avg_salary: record.avg_salary.to_f.round(2)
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
