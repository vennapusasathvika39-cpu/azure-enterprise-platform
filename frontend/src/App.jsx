import { HashRouter, Routes, Route, Link } from 'react-router-dom';

import Dashboard from './pages/Dashboard.jsx';
import Orders from './pages/Orders.jsx';

function App() {
  return (
    <HashRouter>
      <nav className="main-navigation">
        <Link to="/">Dashboard</Link>
        <Link to="/orders">Order Management</Link>
      </nav>

      <Routes>
        <Route path="/" element={<Dashboard />} />
        <Route path="/orders" element={<Orders />} />
      </Routes>
    </HashRouter>
  );
}

export default App;
