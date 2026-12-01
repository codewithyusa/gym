import { RequestHandler } from 'express';
import { ZodType } from 'zod';
import { ApiError } from '../utils/apiError';

export const validate =
  (schema: ZodType): RequestHandler =>
  (req, _res, next) => {
    const result = schema.safeParse(req.body);
    if (!result.success) {
      return next(new ApiError(400, result.error.issues.map((i) => i.message).join(', ')));
    }
    req.body = result.data;
    next();
  };