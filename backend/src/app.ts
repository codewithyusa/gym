import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';
import cookieParser from 'cookie-parser';
import { env } from './config/env';
import routes from './routes';
import { notFound } from './middleware/notFound';
import { errorHandler } from './middleware/errorHandler';
import { apiLimiter, authLimiter } from './middleware/rateLimit';
import { ApiError } from './utils/apiError';

const app = express();
const isProd = process.env.NODE_ENV === 'production';

app.set('trust proxy', 1); // needed behind Render's proxy
app.disable('x-powered-by');

const allowedOrigins = String(env.CLIENT_URL)
  .split(',')
  .map((o) => o.trim())
  .filter(Boolean);

app.use(helmet());
app.use(
  cors({
    origin: (origin, cb) => {
      // Mobile apps and curl send no Origin header
      if (!origin) return cb(null, true);
      if (!isProd && allowedOrigins.includes('*')) return cb(null, true);
      if (allowedOrigins.includes(origin)) return cb(null, true);
      return cb(new ApiError(403, 'Origin not allowed'));
    },
    credentials: true,
  }),
);
app.use(express.json({ limit: '1mb' }));
app.use(cookieParser());
app.use(morgan(isProd ? 'combined' : 'dev'));

app.get('/health', (_req, res) => res.json({ status: 'ok', app: 'YUSAGYM' }));

app.use('/api', apiLimiter);
app.use('/api/auth/login', authLimiter);
app.use('/api/auth/register', authLimiter);
app.use('/api/auth/refresh', authLimiter);
app.use('/api', routes);

app.use(notFound);
app.use(errorHandler);

export default app;