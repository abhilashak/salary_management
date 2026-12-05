import { useState } from 'react';
import {
  FluentProvider,
  webLightTheme,
  Title1,
  Button,
  makeStyles,
} from '@fluentui/react-components';
import { EmployeeList } from './components/EmployeeList';
import { EmployeeForm } from './components/EmployeeForm';
import { SalaryInsights } from './components/SalaryInsights';
import type { Employee } from './services';

const useStyles = makeStyles({
  container: {
    padding: '20px',
    maxWidth: '1400px',
    margin: '0 auto',
  },
  header: {
    marginBottom: '24px',
    paddingBottom: '16px',
    borderBottom: '1px solid #e0e0e0',
  },
  tabs: {
    display: 'flex',
    gap: '8px',
    marginBottom: '24px',
  },
});

type View = 'list' | 'form' | 'insights';

function App() {
  const styles = useStyles();
  const [view, setView] = useState<View>('list');
  const [editingEmployee, setEditingEmployee] = useState<Employee | null>(null);

  const handleEdit = (employee: Employee) => {
    setEditingEmployee(employee);
    setView('form');
  };

  const handleAdd = () => {
    setEditingEmployee(null);
    setView('form');
  };

  const handleSave = () => {
    setEditingEmployee(null);
    setView('list');
  };

  const handleCancel = () => {
    setEditingEmployee(null);
    setView('list');
  };

  return (
    <FluentProvider theme={webLightTheme}>
      <div className={styles.container}>
        <div className={styles.header}>
          <Title1>Salary Management Application</Title1>
        </div>

        <div className={styles.tabs}>
          <Button
            appearance={view === 'list' || view === 'form' ? 'primary' : 'secondary'}
            onClick={() => setView('list')}
          >
            Employees
          </Button>
          <Button
            appearance={view === 'insights' ? 'primary' : 'secondary'}
            onClick={() => setView('insights')}
          >
            Salary Insights
          </Button>
        </div>

        {view === 'list' && (
          <EmployeeList onEdit={handleEdit} onAdd={handleAdd} />
        )}

        {view === 'form' && (
          <EmployeeForm
            employee={editingEmployee}
            onSave={handleSave}
            onCancel={handleCancel}
          />
        )}

        {view === 'insights' && <SalaryInsights />}
      </div>
    </FluentProvider>
  );
}

export default App;
