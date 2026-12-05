class Employee < ApplicationRecord
  # Validations
  validates :emp_id, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, :last_name, :job_title, :department, :country, presence: true
  validates :salary, presence: true, numericality: { greater_than: 0 }

  # Helper methods
  def full_name
    "#{first_name} #{last_name}"
  end
end
