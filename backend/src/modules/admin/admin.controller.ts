import { RequestHandler } from 'express';
import { Role } from '@prisma/client';
import { ApiError } from '../../utils/apiError';
import * as service from './admin.service';

export const stats: RequestHandler = async (_req, res, next) => {
  try {
    res.json({ success: true, data: await service.getStats() });
  } catch (e) {
    next(e);
  }
};

export const users: RequestHandler = async (req, res, next) => {
  try {
    const search = String(req.query.search ?? '').trim();
    const page = Math.max(1, Number(req.query.page) || 1);
    const limit = Math.min(50, Math.max(1, Number(req.query.limit) || 20));
    res.json({ success: true, data: await service.listUsers(search, page, limit) });
  } catch (e) {
    next(e);
  }
};

export const updateRole: RequestHandler = async (req, res, next) => {
  try {
    const role = req.body?.role as Role;
    if (!['MEMBER', 'TRAINER', 'ADMIN'].includes(role)) {
      throw new ApiError(400, 'Invalid role');
    }
    if (req.params.id === req.user!.id) {
      throw new ApiError(400, 'You cannot change your own role');
    }
    res.json({ success: true, data: await service.setRole(req.params.id, role) });
  } catch (e) {
    next(e);
  }
};