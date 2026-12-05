class CreateEmployees < ActiveRecord::Migration[8.1]
  def change
    create_table :employees do |t|
      t.string :emp_id, null: false
      t.string :email, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :job_title, null: false
      t.string :department, null: false
      t.string :country, null: false
      t.decimal :salary, precision: 10, scale: 2, null: false

      t.timestamps
    end

    # Unique indexes
    add_index :employees, :emp_id, unique: true
    add_index :employees, :email, unique: true

    # Filter indexes for WHERE clauses
    add_index :employees, :country
    add_index :employees, :job_title
    add_index :employees, :department

    # Composite indexes for GROUP BY queries (salary insights)
    add_index :employees, [ :country, :job_title ]
    add_index :employees, [ :country, :department ]

    # Check constraint for positive salary
    add_check_constraint :employees, "salary > 0", name: "salary_positive"
  end
end
