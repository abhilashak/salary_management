const API_BASE_URL = 'http://localhost:3000/api/v1';

import type { SalaryInsights, InsightsFilters } from './types';

export const insightsAPI = {
  get: async (filters?: InsightsFilters): Promise<SalaryInsights> => {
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
