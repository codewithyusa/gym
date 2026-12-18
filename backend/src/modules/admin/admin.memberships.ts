import { RequestHandler } from 'express';
import { prisma } from '../../config/db';
import { ApiError } from '../../utils/apiError';
import { assertId } from '../../utils/ids';

type MembershipRow = {
  userId: string;
  name: string;
  email: string;
  plan: unknown;
  start: unknown;
  memberId: unknown;
};

export const list: RequestHandler = async (_req, res, next) => {
  try {
    const rows = await prisma.userData.findMany({
      where: { key: { in: ['membership_plan', 'membership_start', 'member_id'] } },
      include: { user: { select: { id: true, name: true, email: true } } },
    });
    const map = new Map<string, MembershipRow>();
    for (const r of rows) {
      const m = map.get(r.userId) ?? {
        userId: r.userId,
        name: r.user.name,
        email: r.user.email,
        plan: null,
        start: null,
        memberId: null,
      };
      if (r.key === 'membership_plan') m.plan = r.value;
      if (r.key === 'membership_start') m.start = r.value;
      if (r.key === 'member_id') m.memberId = r.value;
      map.set(r.userId, m);
    }
    const items = [...map.values()].filter((m) => m.plan);
    res.json({ success: true, data: { items } });
  } catch (e) {
    next(e);
  }
};

export const cancel: RequestHandler = async (req, res, next) => {
  try {
    const result = await prisma.userData.deleteMany({
      where: {
        userId: assertId(req.params.id),
        key: { in: ['membership_plan', 'membership_start'] },
      },
    });
    if (result.count === 0) throw new ApiError(404, 'No active membership');
    res.json({ success: true });
  } catch (e) {
    next(e);
  }
};