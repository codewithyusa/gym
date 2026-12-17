import { describe, it, expect, vi, beforeEach } from 'vitest';

vi.mock('../../config/db', () => ({
  prisma: {
    userData: { findMany: vi.fn(), deleteMany: vi.fn() },
  },
}));

import { prisma } from '../../config/db';
import { list, cancel } from './admin.memberships';

const db = prisma as any;

const mockRes = () => {
  const res: any = {};
  res.json = vi.fn().mockReturnValue(res);
  return res;
};

describe('admin memberships', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('groups rows per user and returns only users with a plan', async () => {
    db.userData.findMany.mockResolvedValue([
      {
        userId: 'u1',
        key: 'membership_plan',
        value: 'monthly',
        user: { id: 'u1', name: 'Yusuf', email: 'y@test.com' },
      },
      {
        userId: 'u1',
        key: 'membership_start',
        value: '2026-12-17T00:00:00.000Z',
        user: { id: 'u1', name: 'Yusuf', email: 'y@test.com' },
      },
      {
        userId: 'u1',
        key: 'member_id',
        value: 'YG374848',
        user: { id: 'u1', name: 'Yusuf', email: 'y@test.com' },
      },
      {
        userId: 'u2',
        key: 'member_id',
        value: 'YG111111',
        user: { id: 'u2', name: 'NoPlan', email: 'n@test.com' },
      },
    ]);
    const res = mockRes();

    await (list as any)({}, res, vi.fn());

    const items = res.json.mock.calls[0][0].data.items;
    expect(items).toHaveLength(1);
    expect(items[0]).toMatchObject({
      userId: 'u1',
      name: 'Yusuf',
      plan: 'monthly',
      memberId: 'YG374848',
    });
  });

  it('cancels a membership by deleting plan and start rows', async () => {
    db.userData.deleteMany.mockResolvedValue({ count: 2 });
    const res = mockRes();
    const next = vi.fn();

    await (cancel as any)({ params: { id: 'u1' } }, res, next);

    expect(db.userData.deleteMany).toHaveBeenCalledWith({
      where: {
        userId: 'u1',
        key: { in: ['membership_plan', 'membership_start'] },
      },
    });
    expect(res.json).toHaveBeenCalledWith({ success: true });
    expect(next).not.toHaveBeenCalled();
  });

  it('returns a 404 error when there is no active membership', async () => {
    db.userData.deleteMany.mockResolvedValue({ count: 0 });
    const next = vi.fn();

    await (cancel as any)({ params: { id: 'u9' } }, mockRes(), next);

    expect(next).toHaveBeenCalledWith(
      expect.objectContaining({ message: 'No active membership' }),
    );
  });
});