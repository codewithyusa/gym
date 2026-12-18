import { ErrorRequestHandler } from 'express';
import { ApiError } from '../utils/apiError';

export const errorHandler: ErrorRequestHandler = (err, _req, res, _next) => {
  let status = err instanceof ApiError ? err.status : 500;
  let message: string = err.message;

  if (err?.type === 'entity.parse.failed') {
    status = 400;
    message = 'Invalid JSON';
  } else if (err?.type === 'entity.too.large') {
    status = 413;
    message = 'Request too large';
  }

  if (status === 500) console.error(err);
  res.status(status).json({ message: status === 500 ? 'Server error' : message });
};