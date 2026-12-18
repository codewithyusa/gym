import { RequestHandler } from 'express';
import { Role } from '@prisma/client';
import { ApiError } from '../../utils/apiError';
import { assertId } from '../../utils/ids';
import * as service from './admin.service';

const pageParams = (query: Record<string, unknown>) => ({
  page: Math.max(1, Number(query.page) || 1),
  limit: Math.min(50, Math.max(1, Number(query.limit) || 20)),
});

export const stats: RequestHandler = async (_req, res, next) => {
  try {
    res.json({ success: true, data: await service.getStats() });
  } catch (e) {
    next(e);
  }
};

export const users: RequestHandler = async (req, res, next) => {
  try {
    const search = String(req.query.search ?? '').trim().slice(0, 100);
    const { page, limit } = pageParams(req.query);
    res.json({ success: true, data: await service.listUsers(search, page, limit) });
  } catch (e) {
    next(e);
  }
};

export const updateRole: RequestHandler = async (req, res, next) => {
  try {
    const id = assertId(req.params.id);
    const role = req.body?.role as Role;
    if (!['MEMBER', 'TRAINER', 'ADMIN'].includes(role)) {
      throw new ApiError(400, 'Invalid role');
    }
    if (id === req.user!.id) {
      throw new ApiError(400, 'You cannot change your own role');
    }
    res.json({ success: true, data: await service.setRole(id, role) });
  } catch (e) {
    next(e);
  }
};

export const posts: RequestHandler = async (req, res, next) => {
  try {
    const { page, limit } = pageParams(req.query);
    res.json({ success: true, data: await service.listPosts(page, limit) });
  } catch (e) {
    next(e);
  }
};

export const removePost: RequestHandler = async (req, res, next) => {
  try {
    await service.deletePost(assertId(req.params.id));
    res.json({ success: true });
  } catch (e) {
    next(e);
  }
};

export const checkins: RequestHandler = async (req, res, next) => {
  try {
    const { page, limit } = pageParams(req.query);
    res.json({ success: true, data: await service.listCheckIns(page, limit) });
  } catch (e) {
    next(e);
  }
};