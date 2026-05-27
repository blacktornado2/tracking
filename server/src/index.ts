import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import authRoutes from './routes/auth';
import customerRoutes from './routes/customers';
import transactionRoutes from './routes/transactions';
import dashboardRoutes from './routes/dashboard';
import { jwtAuth } from './middleware/jwtAuth';

dotenv.config();

const app = express();
const PORT = process.env.PORT || 4000;

app.use(cors());
app.use(express.json());

app.get('/api/health', (_req, res) => {
  res.json({ status: 'ok' });
});

app.use('/api/auth', authRoutes);
app.use('/api/customers', jwtAuth, customerRoutes);
app.use('/api/transactions', jwtAuth, transactionRoutes);
app.use('/api/dashboard', jwtAuth, dashboardRoutes);

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
