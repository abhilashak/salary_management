import { useEffect, useState } from 'react';
import {
  Card,
  Title2,
  Title3,
  Text,
  Spinner,
  Table,
  TableHeader,
  TableRow,
  TableHeaderCell,
  TableBody,
  TableCell,
} from '@fluentui/react-components';
import { insightsAPI } from '../services';
import type { SalaryInsights as SalaryInsightsType } from '../services';

export function SalaryInsights() {
  const [insights, setInsights] = useState<SalaryInsightsType | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const loadInsights = async () => {
      try {
        const data = await insightsAPI.get();
        setInsights(data);
      } catch (err) {
        console.error('Failed to load insights', err);
      } finally {
        setLoading(false);
      }
    };

    loadInsights();
  }, []);

  if (loading) return <Spinner label="Loading insights..." />;
  if (!insights) return <div>No data available</div>;

  return (
    <div>
      <Title2 style={{ marginBottom: '24px' }}>Salary Insights</Title2>

      {/* Overall Stats */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: '16px', marginBottom: '32px' }}>
        <Card>
          <Title3>Total Employees</Title3>
          <Text size={500} weight="semibold">{insights.count.toLocaleString()}</Text>
        </Card>
        <Card>
          <Title3>Min Salary</Title3>
          <Text size={500} weight="semibold">${insights.min_salary.toLocaleString()}</Text>
        </Card>
        <Card>
          <Title3>Max Salary</Title3>
          <Text size={500} weight="semibold">${insights.max_salary.toLocaleString()}</Text>
        </Card>
        <Card>
          <Title3>Avg Salary</Title3>
          <Text size={500} weight="semibold">${insights.avg_salary.toLocaleString()}</Text>
        </Card>
      </div>

      {/* By Country */}
      <div style={{ marginBottom: '32px' }}>
        <Title3 style={{ marginBottom: '12px' }}>Salary by Country</Title3>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHeaderCell>Country</TableHeaderCell>
              <TableHeaderCell>Employees</TableHeaderCell>
              <TableHeaderCell>Avg Salary</TableHeaderCell>
            </TableRow>
          </TableHeader>
          <TableBody>
            {insights.by_country.map((item, idx) => (
              <TableRow key={idx}>
                <TableCell>{item.country}</TableCell>
                <TableCell>{item.count}</TableCell>
                <TableCell>${item.avg_salary.toLocaleString()}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>

      {/* By Department */}
      <div style={{ marginBottom: '32px' }}>
        <Title3 style={{ marginBottom: '12px' }}>Salary by Department</Title3>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHeaderCell>Department</TableHeaderCell>
              <TableHeaderCell>Employees</TableHeaderCell>
              <TableHeaderCell>Avg Salary</TableHeaderCell>
            </TableRow>
          </TableHeader>
          <TableBody>
            {insights.by_department.map((item, idx) => (
              <TableRow key={idx}>
                <TableCell>{item.department}</TableCell>
                <TableCell>{item.count}</TableCell>
                <TableCell>${item.avg_salary.toLocaleString()}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>

      {/* By Job Title */}
      <div>
        <Title3 style={{ marginBottom: '12px' }}>Salary by Job Title (Top 10)</Title3>
        <Table>
          <TableHeader>
            <TableRow>
              <TableHeaderCell>Job Title</TableHeaderCell>
              <TableHeaderCell>Employees</TableHeaderCell>
              <TableHeaderCell>Avg Salary</TableHeaderCell>
            </TableRow>
          </TableHeader>
          <TableBody>
            {insights.by_job_title.slice(0, 10).map((item, idx) => (
              <TableRow key={idx}>
                <TableCell>{item.job_title}</TableCell>
                <TableCell>{item.count}</TableCell>
                <TableCell>${item.avg_salary.toLocaleString()}</TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
    </div>
  );
}
