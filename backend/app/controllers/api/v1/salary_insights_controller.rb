class Api::V1::SalaryInsightsController < ApplicationController
  # GET /api/v1/salary_insights
  def index
    employees = Employee.all
    employees = apply_filters(employees)

    insights = SalaryInsightsService.new(employees).call

    render json: insights, status: :ok
  end

  private

  # re-arrange/modify the method if more filters appear in future
  def apply_filters(scope)
    scope = scope.where(country: params[:country])       if params[:country].present?
    scope = scope.where(job_title: params[:job_title])   if params[:job_title].present?
    scope = scope.where(department: params[:department]) if params[:department].present?

    scope = scope.where("salary >= ?", params[:min_salary]) if params[:min_salary].present?
    scope = scope.where("salary <= ?", params[:max_salary]) if params[:max_salary].present?

    scope
  end
end
