require 'rails_helper'

RSpec.describe Employee, type: :model do
  describe 'validations' do
    subject { build(:employee) }

    it { should validate_presence_of(:emp_id) }
    it { should validate_presence_of(:email) }
    it { should validate_presence_of(:first_name) }
    it { should validate_presence_of(:last_name) }
    it { should validate_presence_of(:job_title) }
    it { should validate_presence_of(:department) }
    it { should validate_presence_of(:country) }
    it { should validate_presence_of(:salary) }

    it { should validate_uniqueness_of(:emp_id) }
    it { should validate_uniqueness_of(:email) }

    it { should validate_numericality_of(:salary).is_greater_than(0) }

    it { should allow_value('test@example.com').for(:email) }
    it { should_not allow_value('invalid_email').for(:email) }
  end

  describe '#full_name' do
    it 'returns the full name' do
      employee = build(:employee, first_name: 'John', last_name: 'Doe')
      expect(employee.full_name).to eq('John Doe')
    end
  end
end
