import axios from 'axios';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL ||
    'https://order-api-uat-20261127xyz.azurewebsites.net/api',
});

export default api;
