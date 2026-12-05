const API_BASE_URL = 'http://localhost:3000/api/v1';

import type { Employee } from './types';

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
    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.errors ? errorData.errors.join(', ') : 'Failed to create employee');
    }
    return response.json();
  },

  update: async (id: number, data: Partial<Employee>): Promise<Employee> => {
    const response = await fetch(`${API_BASE_URL}/employees/${id}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ employee: data }),
    });
    if (!response.ok) {
      const errorData = await response.json();
      throw new Error(errorData.errors ? errorData.errors.join(', ') : 'Failed to update employee');
    }
    return response.json();
  },

  delete: async (id: number): Promise<void> => {
    const response = await fetch(`${API_BASE_URL}/employees/${id}`, {
      method: 'DELETE',
    });
    if (!response.ok) throw new Error('Failed to delete employee');
  },
};
