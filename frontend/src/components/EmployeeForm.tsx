import { useState, useEffect } from 'react';
import {
  Button,
  Input,
  Label,
  Title2,
  Spinner,
  MessageBar,
  MessageBarBody,
} from '@fluentui/react-components';
import type { Employee } from '../services';
import { employeeAPI } from '../services';

interface EmployeeFormProps {
  employee?: Employee | null;
  onSave: () => void;
  onCancel: () => void;
}

export function EmployeeForm({ employee, onSave, onCancel }: EmployeeFormProps) {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [formData, setFormData] = useState({
    emp_id: '',
    email: '',
    first_name: '',
    last_name: '',
    job_title: '',
    department: '',
    country: '',
    salary: '',
  });

  useEffect(() => {
    setError(null); // Clear errors when switching between add/edit
    if (employee) {
      setFormData({
        emp_id: employee.emp_id,
        email: employee.email,
        first_name: employee.first_name,
        last_name: employee.last_name,
        job_title: employee.job_title,
        department: employee.department,
        country: employee.country,
        salary: employee.salary.toString(),
      });
    }
  }, [employee]);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null); // Clear previous errors

    try {
      const data = {
        ...formData,
        salary: parseFloat(formData.salary),
      };

      if (employee) {
        await employeeAPI.update(employee.id, data);
      } else {
        await employeeAPI.create(data);
      }

      onSave();
    } catch (err) {
      const errorMessage = err instanceof Error ? err.message : 'Failed to save employee';
      setError(errorMessage);
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <Spinner label="Saving..." />;

  return (
    <div>
      <Title2>{employee ? 'Edit Employee' : 'Add New Employee'}</Title2>
      
      {error && (
        <MessageBar intent="error" style={{ marginTop: '16px', marginBottom: '16px' }}>
          <MessageBarBody>{error}</MessageBarBody>
        </MessageBar>
      )}
      
      <form onSubmit={handleSubmit} style={{ marginTop: '20px' }}>
        <div style={{ display: 'grid', gap: '16px', maxWidth: '500px' }}>
          <div>
            <Label required>Employee ID</Label>
            <Input
              value={formData.emp_id}
              onChange={(e) => setFormData({ ...formData, emp_id: e.target.value })}
              required
              disabled={!!employee}
            />
          </div>

          <div>
            <Label required>Email</Label>
            <Input
              type="email"
              value={formData.email}
              onChange={(e) => setFormData({ ...formData, email: e.target.value })}
              required
            />
          </div>

          <div>
            <Label required>First Name</Label>
            <Input
              value={formData.first_name}
              onChange={(e) => setFormData({ ...formData, first_name: e.target.value })}
              required
            />
          </div>

          <div>
            <Label required>Last Name</Label>
            <Input
              value={formData.last_name}
              onChange={(e) => setFormData({ ...formData, last_name: e.target.value })}
              required
            />
          </div>

          <div>
            <Label required>Job Title</Label>
            <Input
              value={formData.job_title}
              onChange={(e) => setFormData({ ...formData, job_title: e.target.value })}
              required
            />
          </div>

          <div>
            <Label required>Department</Label>
            <Input
              value={formData.department}
              onChange={(e) => setFormData({ ...formData, department: e.target.value })}
              required
            />
          </div>

          <div>
            <Label required>Country</Label>
            <Input
              value={formData.country}
              onChange={(e) => setFormData({ ...formData, country: e.target.value })}
              required
            />
          </div>

          <div>
            <Label required>Salary</Label>
            <Input
              type="number"
              step="0.01"
              value={formData.salary}
              onChange={(e) => setFormData({ ...formData, salary: e.target.value })}
              required
            />
          </div>

          <div style={{ display: 'flex', gap: '8px', marginTop: '8px' }}>
            <Button type="submit" appearance="primary">
              {employee ? 'Update' : 'Create'}
            </Button>
            <Button onClick={onCancel}>Cancel</Button>
          </div>
        </div>
      </form>
    </div>
  );
}
