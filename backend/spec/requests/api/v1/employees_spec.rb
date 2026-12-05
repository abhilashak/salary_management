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
        get "/api/v1/employees/99999"
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "POST /api/v1/employees" do
    let(:valid_attributes) do
      {
        employee: {
          emp_id: "EMP001234",
          email: "john.doe@company.com",
          first_name: "John",
          last_name: "Doe",
          job_title: "Software Engineer",
          department: "Engineering",
          country: "USA",
          salary: 85000.00
        }
      }
    end

    let(:invalid_attributes) do
      {
        employee: {
          emp_id: "",
          email: "invalid_email",
          first_name: "",
          salary: -1000
        }
      }
    end

    context "with valid parameters" do
      it "creates a new employee" do
        expect {
          post "/api/v1/employees", params: valid_attributes, as: :json
        }.to change(Employee, :count).by(1)
      end

      it "returns 201 created status" do
        post "/api/v1/employees", params: valid_attributes, as: :json
        expect(response).to have_http_status(:created)
      end

      it "returns the created employee" do
        post "/api/v1/employees", params: valid_attributes, as: :json
        json = JSON.parse(response.body)
        expect(json["email"]).to eq("john.doe@company.com")
        expect(json["first_name"]).to eq("John")
        expect(json["salary"]).to eq("85000.0")
      end
    end

    context "with invalid parameters" do
      it "does not create a new employee" do
        expect {
          post "/api/v1/employees", params: invalid_attributes, as: :json
        }.not_to change(Employee, :count)
      end

      it "returns 422 unprocessable entity status" do
        post "/api/v1/employees", params: invalid_attributes, as: :json
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns validation errors" do
        post "/api/v1/employees", params: invalid_attributes, as: :json
        json = JSON.parse(response.body)
        expect(json).to have_key("errors")
        expect(json["errors"]).to be_an(Array)
      end
    end
  end

  describe "PATCH /api/v1/employees/:id" do
    let(:employee) { create(:employee, first_name: "John", salary: 50000) }

    let(:valid_update_attributes) do
      {
        employee: {
          first_name: "Jane",
          salary: 75000
        }
      }
    end

    let(:invalid_update_attributes) do
      {
        employee: {
          email: "invalid_email",
          salary: -5000
        }
      }
    end

    context "with valid parameters" do
      it "updates the employee" do
        patch "/api/v1/employees/#{employee.id}", params: valid_update_attributes, as: :json
        employee.reload
        expect(employee.first_name).to eq("Jane")
        expect(employee.salary).to eq(75000)
      end

      it "returns 200 ok status" do
        patch "/api/v1/employees/#{employee.id}", params: valid_update_attributes, as: :json
        expect(response).to have_http_status(:ok)
      end

      it "returns the updated employee" do
        patch "/api/v1/employees/#{employee.id}", params: valid_update_attributes, as: :json
        json = JSON.parse(response.body)
        expect(json["first_name"]).to eq("Jane")
        expect(json["salary"]).to eq("75000.0")
      end
    end

    context "with invalid parameters" do
      it "does not update the employee" do
        original_email = employee.email
        patch "/api/v1/employees/#{employee.id}", params: invalid_update_attributes, as: :json
        employee.reload
        expect(employee.email).to eq(original_email)
      end

      it "returns 422 unprocessable entity status" do
        patch "/api/v1/employees/#{employee.id}", params: invalid_update_attributes, as: :json
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns validation errors" do
        patch "/api/v1/employees/#{employee.id}", params: invalid_update_attributes, as: :json
        json = JSON.parse(response.body)
        expect(json).to have_key("errors")
      end
    end
  end

  describe "DELETE /api/v1/employees/:id" do
    let!(:employee) { create(:employee) }

    it "deletes the employee" do
      expect {
        delete "/api/v1/employees/#{employee.id}"
      }.to change(Employee, :count).by(-1)
    end

    it "returns 204 no content status" do
      delete "/api/v1/employees/#{employee.id}"
      expect(response).to have_http_status(:no_content)
    end

    it "returns empty body" do
      delete "/api/v1/employees/#{employee.id}"
      expect(response.body).to be_empty
    end
  end
end
