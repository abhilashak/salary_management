require 'rails_helper'

RSpec.describe SalaryInsightsService do
  describe '#call' do
    context 'when no employees exist' do
      it 'returns empty insights' do
        service = SalaryInsightsService.new(Employee.none)
        result = service.call

        expect(result[:count]).to eq(0)
        expect(result[:min_salary]).to eq(0)
        expect(result[:max_salary]).to eq(0)
        expect(result[:avg_salary]).to eq(0)
        expect(result[:by_country]).to eq([])
        expect(result[:by_job_title]).to eq([])
        expect(result[:by_department]).to eq([])
        expect(result[:by_country_and_job_title]).to eq([])
      end
    end

    context 'when employees exist' do
      let!(:employee1) { create(:employee, country: 'USA', job_title: 'Engineer', department: 'Engineering', salary: 50000) }
      let!(:employee2) { create(:employee, country: 'USA', job_title: 'Engineer', department: 'Engineering', salary: 70000) }
      let!(:employee3) { create(:employee, country: 'India', job_title: 'Manager', department: 'Sales', salary: 60000) }

      it 'calculates overall insights correctly' do
        service = SalaryInsightsService.new(Employee.all)
        result = service.call

        expect(result[:count]).to eq(3)
        expect(result[:min_salary]).to eq(50000.0)
        expect(result[:max_salary]).to eq(70000.0)
        expect(result[:avg_salary]).to eq(60000.0)
      end

      it 'groups by country correctly' do
        service = SalaryInsightsService.new(Employee.all)
        result = service.call

        by_country = result[:by_country]
        expect(by_country).to be_an(Array)
        expect(by_country.length).to eq(2)

        usa_data = by_country.find { |item| item['country'] == 'USA' }
        expect(usa_data['count']).to eq(2)
        expect(usa_data['avg_salary']).to eq(60000.0)
      end

      it 'groups by job title correctly' do
        service = SalaryInsightsService.new(Employee.all)
        result = service.call

        by_job_title = result[:by_job_title]
        expect(by_job_title).to be_an(Array)
        expect(by_job_title.length).to eq(2)
      end

      it 'groups by department correctly' do
        service = SalaryInsightsService.new(Employee.all)
        result = service.call

        by_department = result[:by_department]
        expect(by_department).to be_an(Array)
        expect(by_department.length).to eq(2)
      end

      it 'groups by country and job title correctly' do
        service = SalaryInsightsService.new(Employee.all)
        result = service.call

        by_country_and_job = result[:by_country_and_job_title]
        expect(by_country_and_job).to be_an(Array)
        expect(by_country_and_job.length).to eq(2) # USA-Engineer and India-Manager

        usa_engineer = by_country_and_job.find { |item| item['country'] == 'USA' && item['job_title'] == 'Engineer' }
        expect(usa_engineer['count']).to eq(2)
        expect(usa_engineer['avg_salary']).to eq(60000.0)
      end
    end

    context 'with filtered scope' do
      let!(:usa_employee) { create(:employee, country: 'USA', salary: 80000) }
      let!(:india_employee) { create(:employee, country: 'India', salary: 40000) }

      it 'calculates insights for filtered employees only' do
        filtered = Employee.where(country: 'USA')
        service = SalaryInsightsService.new(filtered)
        result = service.call

        expect(result[:count]).to eq(1)
        expect(result[:avg_salary]).to eq(80000.0)
      end
    end
  end
end
