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

  # POST /api/v1/employees
  def create
    @employee = Employee.new(employee_params)

    if @employee.save
      render json: EmployeeBlueprint.render(@employee), status: :created
    else
      render json: { errors: @employee.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/v1/employees/:id
  def update
    @employee = Employee.find(params[:id])

    if @employee.update(employee_params)
      render json: EmployeeBlueprint.render(@employee), status: :ok
    else
      render json: { errors: @employee.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/employees/:id
  def destroy
    @employee = Employee.find(params[:id])
    @employee.destroy

    head :no_content
  end

  private

  def employee_params
    params.require(:employee).permit(
      :emp_id,
      :email,
      :first_name,
      :last_name,
      :job_title,
      :department,
      :country,
      :salary
    )
  end

  def limit
    value = params[:limit].to_i

    return DEFAULT_LIMIT if value <= 0

    [ value, MAX_LIMIT ].min
  end

  def offset
    value = params[:offset].to_i

    [ value, 0 ].max
  end
end
