require 'rails_helper'

RSpec.describe "Api::V1::Employees", type: :request do
  describe "GET /api/v1/employees" do
    context "when employees exist" do
      let!(:employees) { create_list(:employee, 3) }

      it "returns a list of employees" do
        get "/api/v1/employees"

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json.size).to eq(3)
      end

      it "returns employees with correct attributes" do
        get "/api/v1/employees"

        json = JSON.parse(response.body)
        employee = json.first

        expect(employee).to have_key("id")
        expect(employee).to have_key("emp_id")
        expect(employee).to have_key("email")
        expect(employee).to have_key("first_name")
        expect(employee).to have_key("last_name")
        expect(employee).to have_key("job_title")
        expect(employee).to have_key("department")
        expect(employee).to have_key("country")
        expect(employee).to have_key("salary")
        expect(employee).to have_key("full_name")
      end
    end

    context "when no employees exist" do
      it "returns an empty array" do
        get "/api/v1/employees"

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json).to eq([])
      end
    end

    context "with pagination" do
      let!(:employees) { create_list(:employee, 30) }

      it "limits results to 25 by default" do
        get "/api/v1/employees"

        json = JSON.parse(response.body)
        expect(json.size).to eq(25)
      end

      it "respects custom limit parameter" do
        get "/api/v1/employees?limit=10"

        json = JSON.parse(response.body)
        expect(json.size).to eq(10)
      end

      it "respects offset parameter" do
        get "/api/v1/employees?offset=25"

        json = JSON.parse(response.body)
        expect(json.size).to eq(5)
      end
    end
  end

  describe "GET /api/v1/employees/:id" do
    let(:employee) { create(:employee) }

    context "when employee exists" do
      it "returns the employee" do
        get "/api/v1/employees/#{employee.id}"

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["id"]).to eq(employee.id)
        expect(json["email"]).to eq(employee.email)
      end
    end

    context "when employee does not exist" do
      it "returns 404" do
        expect {
          get "/api/v1/employees/99999"
        }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
