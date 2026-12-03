
import { useEffect, useState } from 'react';

import {
  ShoppingCart,
  Activity,
  CheckCircle,
  Clock,
  Package,
  Radio,
  ArrowUpRight
} from 'lucide-react';

import {
  ResponsiveContainer,
  LineChart,
  Line,
  XAxis,
  YAxis,
  Tooltip,
  CartesianGrid
} from 'recharts';

import api from '../services/api';
import './Dashboard.css';

function Dashboard() {
  const [orders, setOrders] = useState([]);
  const [telemetry, setTelemetry] = useState([]);

  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    const fetchDashboardData = async () => {
      setLoading(true);
      setError('');

      try {
        const [ordersResult, telemetryResult] = await Promise.allSettled([
          api.get('/orders'),
          api.get('/telemetry')
        ]);

        if (ordersResult.status === 'fulfilled') {
          setOrders(Array.isArray(ordersResult.value.data)
            ? ordersResult.value.data
            : []);
        } else {
          console.error('Orders API error:', ordersResult.reason);
          setError('Unable to retrieve orders.');
        }

        if (telemetryResult.status === 'fulfilled') {
          setTelemetry(Array.isArray(telemetryResult.value.data)
            ? telemetryResult.value.data
            : []);
        } else {
          console.error('Telemetry API error:', telemetryResult.reason);
        }

      } catch (err) {
        console.error('Dashboard error:', err);
        setError('Unable to load dashboard data.');
      } finally {
        setLoading(false);
      }
    };

    fetchDashboardData();
  }, []);

  // Calculate order statistics
  const completedOrders = orders.filter(
    order => order.status?.toLowerCase() === 'completed'
  ).length;

  const pendingOrders = orders.filter(
    order => order.status?.toLowerCase() === 'pending'
  ).length;

  // Prepare telemetry chart data
  const telemetryData = [...telemetry]
    .filter(record => record.sensor_value !== null &&
      record.sensor_value !== undefined)
    .sort((a, b) =>
      new Date(a.timestamp) - new Date(b.timestamp)
    )
    .slice(-12)
    .map(record => ({
      time: record.timestamp
        ? new Date(record.timestamp).toLocaleTimeString([], {
            hour: '2-digit',
            minute: '2-digit'
          })
        : 'Unknown',
      value: Number(record.sensor_value)
    }));

  // Show latest orders first
  const recentOrders = [...orders].slice(0, 5);

  const formatDate = (date) => {
    if (!date) return 'N/A';

    return new Date(date).toLocaleDateString();
  };

  return (
    <div className="dashboard">

      <header className="dashboard-header">
        <div>
          <h1>Order & Telemetry Platform</h1>
          <p>Monitor orders and submitted telemetry data.</p>
        </div>

        <span className="environment-badge">UAT ENVIRONMENT</span>
      </header>

      {loading && <p>Loading dashboard data...</p>}

      {error && (
        <p style={{ color: 'red' }}>{error}</p>
      )}

      <section className="stats-grid">

        <div className="stat-card">
          <div className="stat-icon blue">
            <ShoppingCart />
          </div>
          <p>Total Orders</p>
          <h2>{orders.length}</h2>
          <span>Live database records</span>
        </div>

        <div className="stat-card">
          <div className="stat-icon green">
            <CheckCircle />
          </div>
          <p>Completed Orders</p>
          <h2>{completedOrders}</h2>
          <span>Completed orders</span>
        </div>

        <div className="stat-card">
          <div className="stat-icon orange">
            <Clock />
          </div>
          <p>Pending Orders</p>
          <h2>{pendingOrders}</h2>
          <span>Pending orders</span>
        </div>

        <div className="stat-card">
          <div className="stat-icon purple">
            <Activity />
          </div>
          <p>Telemetry Records</p>
          <h2>{telemetry.length}</h2>
          <span>Stored telemetry records</span>
        </div>

      </section>

      <section className="dashboard-content">

        <div className="panel chart-panel">
          <div className="panel-heading">
            <div>
              <h3>Telemetry Activity</h3>
              <p>Submitted telemetry values stored in Azure</p>
            </div>
            <Radio size={22} />
          </div>

          {telemetryData.length > 0 ? (
            <ResponsiveContainer width="100%" height={260}>
              <LineChart data={telemetryData}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="time" />
                <YAxis />
                <Tooltip />
                <Line
                  type="monotone"
                  dataKey="value"
                  stroke="#2563eb"
                  strokeWidth={3}
                  dot={{ r: 4 }}
                />
              </LineChart>
            </ResponsiveContainer>
          ) : (
            <p>No telemetry readings available yet.</p>
          )}
        </div>

        <div className="panel activity-panel">
          <h3>Platform Overview</h3>

          <div className="activity-item">
            <Package />
            <div>
              <strong>Order Processing</strong>
              <p>Manage customer orders</p>
            </div>
            <ArrowUpRight />
          </div>

          <div className="activity-item">
            <Activity />
            <div>
              <strong>Telemetry Processing</strong>
              <p>Process simulated device telemetry</p>
            </div>
            <ArrowUpRight />
          </div>
        </div>

      </section>

      <section className="panel orders-panel">
        <h3>Recent Orders</h3>
        <p>Latest orders retrieved from Azure PostgreSQL.</p>

        <div className="table-wrapper">
          <table>
            <thead>
              <tr>
                <th>Order ID</th>
                <th>Customer</th>
                <th>Product</th>
                <th>Status</th>
                <th>Date</th>
              </tr>
            </thead>

            <tbody>
              {recentOrders.length > 0 ? (
                recentOrders.map((order) => (
                  <tr key={order.order_id}>
                    <td>{order.order_id}</td>
                    <td>{order.customer_name}</td>
                    <td>{order.product}</td>
                    <td>
                      <span className={`status ${
                        (order.status || 'unknown').toLowerCase()
                      }`}>
                        {order.status || 'Unknown'}
                      </span>
                    </td>
                    <td>{formatDate(order.created_at)}</td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="5">
                    No orders available.
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>

      </section>

    </div>
  );
}

export default Dashboard;
