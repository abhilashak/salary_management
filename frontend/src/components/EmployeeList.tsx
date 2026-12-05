import { useEffect, useState } from 'react';
import {
  Table,
  TableHeader,
  TableRow,
  TableHeaderCell,
  TableBody,
  TableCell,
  Button,
  Spinner,
  Title2,
} from '@fluentui/react-components';
import { Add20Regular, Edit20Regular, Delete20Regular } from '@fluentui/react-icons';
import type { Employee } from '../services';
import { employeeAPI } from '../services';

interface EmployeeListProps {
  onEdit: (employee: Employee) => void;
  onAdd: () => void;
}

export function EmployeeList({ onEdit, onAdd }: EmployeeListProps) {
  const [employees, setEmployees] = useState<Employee[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const loadEmployees = async () => {
    try {
      setLoading(true);
      const data = await employeeAPI.getAll(50, 0);
      setEmployees(data);
      setError(null);
    } catch (err) {
      setError('Failed to load employees');
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async (id: number) => {
    if (!confirm('Delete this employee?')) return;
    
    try {
      await employeeAPI.delete(id);
      await loadEmployees();
    } catch (err) {
      alert('Failed to delete employee');
      console.error(err);
    }
  };

  useEffect(() => {
    loadEmployees();
  }, []);

  if (loading) return <Spinner label="Loading employees..." />;
  if (error) return <div style={{ color: 'red' }}>{error}</div>;

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '20px' }}>
        <Title2>Employees ({employees.length})</Title2>
        <Button appearance="primary" icon={<Add20Regular />} onClick={onAdd}>
          Add Employee
        </Button>
      </div>

      <div style={{ overflowX: 'auto' }}>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHeaderCell style={{ minWidth: '100px' }}>Employee ID</TableHeaderCell>
              <TableHeaderCell style={{ minWidth: '150px' }}>Name</TableHeaderCell>
              <TableHeaderCell style={{ minWidth: '200px' }}>Email</TableHeaderCell>
              <TableHeaderCell style={{ minWidth: '180px' }}>Job Title</TableHeaderCell>
              <TableHeaderCell style={{ minWidth: '120px' }}>Department</TableHeaderCell>
              <TableHeaderCell style={{ minWidth: '100px' }}>Country</TableHeaderCell>
              <TableHeaderCell style={{ minWidth: '100px' }}>Salary</TableHeaderCell>
              <TableHeaderCell style={{ minWidth: '140px' }}>Actions</TableHeaderCell>
            </TableRow>
          </TableHeader>
          <TableBody>
            {employees.map((emp) => (
              <TableRow key={emp.id}>
                <TableCell>{emp.emp_id}</TableCell>
                <TableCell>{emp.full_name}</TableCell>
                <TableCell style={{ wordBreak: 'break-word' }}>{emp.email}</TableCell>
                <TableCell>{emp.job_title}</TableCell>
                <TableCell>{emp.department}</TableCell>
                <TableCell>{emp.country}</TableCell>
                <TableCell>${emp.salary.toLocaleString()}</TableCell>
                <TableCell>
                  <div style={{ display: 'flex', gap: '8px', flexWrap: 'nowrap' }}>
                    <Button
                      size="small"
                      icon={<Edit20Regular />}
                      onClick={() => onEdit(emp)}
                    >
                      Edit
                    </Button>
                    <Button
                      size="small"
                      appearance="subtle"
                      icon={<Delete20Regular />}
                      onClick={() => handleDelete(emp.id)}
                    />
                  </div>
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
