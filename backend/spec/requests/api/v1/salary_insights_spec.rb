require 'rails_helper'

RSpec.describe "Api::V1::SalaryInsights", type: :request do
  describe "GET /api/v1/salary_insights" do
    context "when no employees exist" do
      it "returns empty insights" do
        get "/api/v1/salary_insights"

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["count"]).to eq(0)
        expect(json["min_salary"]).to eq(0)
        expect(json["max_salary"]).to eq(0)
        expect(json["avg_salary"]).to eq(0)
      end
    end

    context "when employees exist" do
      let!(:employee1) { create(:employee, country: "USA", job_title: "Engineer", department: "Engineering", salary: 50000) }
      let!(:employee2) { create(:employee, country: "USA", job_title: "Engineer", department: "Engineering", salary: 70000) }
      let!(:employee3) { create(:employee, country: "India", job_title: "Manager", department: "Sales", salary: 60000) }

      it "returns overall salary insights" do
        get "/api/v1/salary_insights"

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)

        expect(json["count"]).to eq(3)
        expect(json["min_salary"]).to eq(50000.0)
        expect(json["max_salary"]).to eq(70000.0)
        expect(json["avg_salary"]).to eq(60000.0)
      end

      it "includes breakdown by country" do
        get "/api/v1/salary_insights"

        json = JSON.parse(response.body)
        by_country = json["by_country"]

        expect(by_country).to be_an(Array)
        expect(by_country.length).to eq(2)

        usa_data = by_country.find { |item| item["country"] == "USA" }
        expect(usa_data["count"]).to eq(2)
        expect(usa_data["avg_salary"]).to eq(60000.0)
      end

      it "includes breakdown by job title" do
        get "/api/v1/salary_insights"

        json = JSON.parse(response.body)
        by_job_title = json["by_job_title"]

        expect(by_job_title).to be_an(Array)
        expect(by_job_title.length).to eq(2)
      end

      it "includes breakdown by department" do
        get "/api/v1/salary_insights"

        json = JSON.parse(response.body)
        by_department = json["by_department"]

        expect(by_department).to be_an(Array)
        expect(by_department.length).to eq(2)
      end
    end

    context "with country filter" do
      let!(:usa_employee) { create(:employee, country: "USA", salary: 80000) }
      let!(:india_employee) { create(:employee, country: "India", salary: 40000) }

      it "filters by country" do
        get "/api/v1/salary_insights?country=USA"

        json = JSON.parse(response.body)
        expect(json["count"]).to eq(1)
        expect(json["avg_salary"]).to eq(80000.0)
      end
    end

    context "with job title filter" do
      let!(:engineer) { create(:employee, job_title: "Engineer", salary: 70000) }
      let!(:manager) { create(:employee, job_title: "Manager", salary: 90000) }

      it "filters by job title" do
        get "/api/v1/salary_insights?job_title=Engineer"

        json = JSON.parse(response.body)
        expect(json["count"]).to eq(1)
        expect(json["avg_salary"]).to eq(70000.0)
      end
    end

    context "with department filter" do
      let!(:eng_employee) { create(:employee, department: "Engineering", salary: 75000) }
      let!(:sales_employee) { create(:employee, department: "Sales", salary: 65000) }

      it "filters by department" do
        get "/api/v1/salary_insights?department=Engineering"

        json = JSON.parse(response.body)
        expect(json["count"]).to eq(1)
        expect(json["avg_salary"]).to eq(75000.0)
      end
    end

    context "with salary range filters" do
      let!(:low_salary) { create(:employee, salary: 40000) }
      let!(:mid_salary) { create(:employee, salary: 60000) }
      let!(:high_salary) { create(:employee, salary: 90000) }

      it "filters by minimum salary" do
        get "/api/v1/salary_insights?min_salary=50000"

        json = JSON.parse(response.body)
        expect(json["count"]).to eq(2)
        expect(json["min_salary"]).to eq(60000.0)
      end

      it "filters by maximum salary" do
        get "/api/v1/salary_insights?max_salary=70000"

        json = JSON.parse(response.body)
        expect(json["count"]).to eq(2)
        expect(json["max_salary"]).to eq(60000.0)
      end

      it "filters by salary range" do
        get "/api/v1/salary_insights?min_salary=50000&max_salary=80000"

        json = JSON.parse(response.body)
        expect(json["count"]).to eq(1)
        expect(json["avg_salary"]).to eq(60000.0)
      end
    end

    context "with combined filters" do
      let!(:matching) { create(:employee, country: "USA", department: "Engineering", salary: 75000) }
      let!(:non_matching1) { create(:employee, country: "India", department: "Engineering", salary: 75000) }
      let!(:non_matching2) { create(:employee, country: "USA", department: "Sales", salary: 75000) }

      it "applies multiple filters correctly" do
        get "/api/v1/salary_insights?country=USA&department=Engineering"

        json = JSON.parse(response.body)
        expect(json["count"]).to eq(1)
        expect(json["avg_salary"]).to eq(75000.0)
      end
    end
  end
end
