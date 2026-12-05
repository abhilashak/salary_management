const API_BASE_URL = 'http://localhost:3000/api/v1';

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
  by_country: Array<{ country: string; count: number; avg_salary: number }>;
  by_job_title: Array<{ job_title: string; count: number; avg_salary: number }>;
  by_department: Array<{ department: string; count: number; avg_salary: number }>;
}

// Employee API
export const employeeAPI = {
  getAll: async (limit = 25, offset = 0): Promise<Employee[]> => {
    const response = await fetch(`${API_BASE_URL}/employees?limit=${limit}&offset=${offset}`);
    if (!response.ok) throw new Error('Failed to fetch employees');
    return response.json();
  },

  getById: async (id: number): Promise<Employee> => {
    const response = await fetch(`${API_BASE_URL}/employees/${id}`);
    if (!response.ok) throw new Error('Failed to fetch employee');
    return response.json();
  },

  create: async (data: Omit<Employee, 'id' | 'full_name' | 'created_at' | 'updated_at'>): Promise<Employee> => {
    const response = await fetch(`${API_BASE_URL}/employees`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ employee: data }),
    });
    if (!response.ok) throw new Error('Failed to create employee');
    return response.json();
  },

  update: async (id: number, data: Partial<Employee>): Promise<Employee> => {
    const response = await fetch(`${API_BASE_URL}/employees/${id}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ employee: data }),
    });
    if (!response.ok) throw new Error('Failed to update employee');
    return response.json();
  },

  delete: async (id: number): Promise<void> => {
    const response = await fetch(`${API_BASE_URL}/employees/${id}`, {
      method: 'DELETE',
    });
    if (!response.ok) throw new Error('Failed to delete employee');
  },
};

// Salary Insights API
export const insightsAPI = {
  get: async (filters?: {
    country?: string;
    job_title?: string;
    department?: string;
    min_salary?: number;
    max_salary?: number;
  }): Promise<SalaryInsights> => {
    const params = new URLSearchParams();
    if (filters?.country) params.append('country', filters.country);
    if (filters?.job_title) params.append('job_title', filters.job_title);
    if (filters?.department) params.append('department', filters.department);
    if (filters?.min_salary) params.append('min_salary', filters.min_salary.toString());
    if (filters?.max_salary) params.append('max_salary', filters.max_salary.toString());

    const response = await fetch(`${API_BASE_URL}/salary_insights?${params}`);
    if (!response.ok) throw new Error('Failed to fetch insights');
    return response.json();
  },
};
