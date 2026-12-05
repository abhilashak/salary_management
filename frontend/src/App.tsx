import { FluentProvider, webLightTheme, Title1, Text } from '@fluentui/react-components';

function App() {
  return (
    <FluentProvider theme={webLightTheme}>
      <div style={{ padding: '20px', maxWidth: '1200px', margin: '0 auto' }}>
        <Title1>Salary Management Application</Title1>
        <Text>Employee and salary management for HR</Text>
        {/* Components will be added here */}
      </div>
    </FluentProvider>
  );
}

export default App;
