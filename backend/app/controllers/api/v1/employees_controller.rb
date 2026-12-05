class Api::V1::EmployeesController < ApplicationController
  DEFAULT_LIMIT = 25
  MAX_LIMIT = 100

  # GET /api/v1/employees
  def index
    @employees = Employee.order(created_at: :desc)
                        .limit(limit)
                        .offset(offset)

    render json: EmployeeBlueprint.render(@employees), status: :ok
  end

  # GET /api/v1/employees/:id
  def show
    @employee = Employee.find(params[:id])
    render json: EmployeeBlueprint.render(@employee), status: :ok
  end

  private

  def limit
    value = params[:limit].to_i

    return DEFAULT_LIMIT if value <= 0

    [value, MAX_LIMIT].min
  end

  def offset
    value = params[:offset].to_i

    [value, 0].max
  end
end
