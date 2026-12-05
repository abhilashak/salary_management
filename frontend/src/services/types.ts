export interface Employee {
  id: number;
  emp_id: string;
  email: string;
  first_name: string;
  last_name: string;
  job_title: string;
  department: string;
  country: string;
  salary: number;
  full_name: string;
  created_at: string;
  updated_at: string;
}

export interface SalaryInsights {
  count: number;
  min_salary: number;
  max_salary: number;
  avg_salary: number;
  by_country: Array<{ country: string; count: number; min_salary: number; max_salary: number; avg_salary: number }>;
  by_job_title: Array<{ job_title: string; count: number; min_salary: number; max_salary: number; avg_salary: number }>;
  by_department: Array<{ department: string; count: number; min_salary: number; max_salary: number; avg_salary: number }>;
  by_country_and_job_title: Array<{ country: string; job_title: string; count: number; avg_salary: number }>;
}

export interface InsightsFilters {
  country?: string;
  job_title?: string;
  department?: string;
  min_salary?: number;
  max_salary?: number;
}
