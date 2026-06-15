import axios from 'axios';
import Config from 'react-native-config';

export const api = axios.create({
  baseURL: Config.API_BASE_URL,
  timeout: Number(Config.API_TIMEOUT) || 10000,
  headers: {'Content-Type': 'application/json'},
});

api.interceptors.response.use(
  res => res,
  error => {
    // TODO: handle 401, token refresh, etc.
    return Promise.reject(error);
  },
);
