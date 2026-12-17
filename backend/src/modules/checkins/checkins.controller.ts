import { RequestHandler } from 'express';
import { ApiError } from '../../utils/apiError';
import * as service from './checkins.service';

export const create: RequestHandler = async (req, res, next) => {
  try {
    const memberId = String(req.body?.memberId ?? '').toUpperCase();
    if (!/^YG\d{6}$/.test(memberId)) throw new ApiError(400, 'Invalid member ID');
    res.status(201).json({ success: true, data: await service.checkIn(memberId) });
  } catch (e) {
    next(e);
  }
};