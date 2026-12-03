
import { useEffect, useState } from 'react';
import api from '../services/api';
import { ShoppingCart, RefreshCw, Plus } from 'lucide-react';
import './Orders.css';

function Orders() {
  // Store orders received from the backend
  const [orders, setOrders] = useState([]);

  // Store form values
  const [formData, setFormData] = useState({
    customer_name: '',
    product: '',
    quantity: 1,
  });

  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  // GET: Retrieve orders from Azure backend
  const fetchOrders = async () => {
    setLoading(true);
    setError('');

    try {
      const response = await api.get('/orders');
      setOrders(response.data);
    } catch (err) {
      setError(
        err.response?.data?.error ||
        'Unable to retrieve orders. Check your backend.'
      );
    } finally {
      setLoading(false);
    }
  };

  // Load orders when the page opens
  useEffect(() => {
    fetchOrders();
  }, []);

  // Update form values
  const handleChange = (event) => {
    const { name, value } = event.target;

    setFormData((previous) => ({
      ...previous,
      [name]: value,
    }));
  };

  // POST: Create a new order
  const handleSubmit = async (event) => {
    event.preventDefault();

    setMessage('');
    setError('');

    const customerName = formData.customer_name.trim();
    const productName = formData.product.trim();
    const quantity = Number(formData.quantity);

    // Validate customer and product names
    if (!customerName || !productName) {
      setError('Customer name and product name are required.');
      return;
    }

    // Validate quantity
    if (!Number.isInteger(quantity) || quantity <= 0) {
      setError('Quantity must be a positive whole number.');
      return;
    }

    setSubmitting(true);

    try {
      // Send order to Flask API
      await api.post('/orders', {
        customer_name: customerName,
        product: productName,
        quantity: quantity,
      });

      setMessage('Order created successfully!');

      // Clear the form
      setFormData({
        customer_name: '',
        product: '',
        quantity: 1,
      });

      // Retrieve the latest saved orders from the backend
      await fetchOrders();

    } catch (err) {
      setError(
        err.response?.data?.error ||
        'Unable to create order. Please try again.'
      );
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="orders-page">

      {/* Page Header */}
      <div className="orders-header">
        <div>
          <h1>Order Management</h1>
          <p>Create and manage customer orders.</p>
        </div>

        <button
          className="refresh-button"
          onClick={fetchOrders}
          disabled={loading || submitting}
        >
          <RefreshCw size={17} />
          Refresh
        </button>
      </div>

      {/* Create Order Form */}
      <section className="order-form-card">

        <h2>
          <Plus size={21} />
          Create New Order
        </h2>

        <form onSubmit={handleSubmit}>

          <div className="form-group">
            <label htmlFor="customer_name">Customer Name</label>

            <input
              id="customer_name"
              type="text"
              name="customer_name"
              placeholder="Enter customer name"
              value={formData.customer_name}
              onChange={handleChange}
              required
            />
          </div>

          <div className="form-group">
            <label htmlFor="product">Product Name</label>

            <input
              id="product"
              type="text"
              name="product"
              placeholder="Enter product name"
              value={formData.product}
              onChange={handleChange}
              required
            />
          </div>

          <div className="form-group">
            <label htmlFor="quantity">Quantity</label>

            <input
              id="quantity"
              type="number"
              name="quantity"
              min="1"
              step="1"
              value={formData.quantity}
              onChange={handleChange}
              required
            />
          </div>

          <button
            type="submit"
            className="submit-order-button"
            disabled={submitting}
          >
            <ShoppingCart size={18} />
            {submitting ? 'Creating...' : 'Create Order'}
          </button>

        </form>

        {message && (
          <p className="success-message">{message}</p>
        )}

        {error && (
          <p className="error-message">{error}</p>
        )}

      </section>

      {/* Orders Table */}
      <section className="orders-table-card">

        <div className="table-heading">
          <div>
            <h2>All Orders</h2>
            <p>Orders retrieved from your backend database.</p>
          </div>

          <span className="order-count">
            {orders.length} Orders
          </span>
        </div>

        {loading ? (
          <p className="loading-message">
            Loading orders...
          </p>
        ) : error && orders.length === 0 ? (
          <p className="error-message">{error}</p>
        ) : orders.length === 0 ? (
          <p className="empty-message">
            No orders found. Create your first order above.
          </p>
        ) : (

          <div className="orders-table-wrapper">
            <table>
              <thead>
                <tr>
                  <th>Order ID</th>
                  <th>Customer</th>
                  <th>Product</th>
                  <th>Quantity</th>
                  <th>Status</th>
                  <th>Created At</th>
                </tr>
              </thead>

              <tbody>
                {orders.map((order) => (
                  <tr key={order.order_id}>
                    <td>#{order.order_id}</td>
                    <td>{order.customer_name}</td>
                    <td>{order.product}</td>
                    <td>{order.quantity}</td>

                    <td>
                      <span
                        className={`order-status ${String(
                          order.status || ''
                        ).toLowerCase()}`}
                      >
                        {order.status}
                      </span>
                    </td>

                    <td>
                      {order.created_at
                        ? new Date(order.created_at).toLocaleString()
                        : 'N/A'}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

        )}

      </section>

    </div>
  );
}

export default Orders;
