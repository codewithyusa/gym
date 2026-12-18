import { beforeEach, describe, expect, it, vi } from 'vitest';

const db = vi.hoisted(() => ({
  userData: { findMany: vi.fn(), deleteMany: vi.fn() },
}));

vi.mock('../../config/db', () => ({ prisma: db }));

import { cancel, list } from './admin.memberships';

const ID = '11111111-1111-4111-8111-111111111111';
const OTHER_ID = '22222222-2222-4222-8222-222222222222';

const mockRes = () => {
  const res: any = {};
  res.json = vi.fn().mockReturnValue(res);
  res.status = vi.fn().mockReturnValue(res);
  return res;
};

beforeEach(() => {
  vi.resetAllMocks();
});

describe('admin memberships', () => {
  it('groups rows per user and returns only users with a plan', async () => {
    db.userData.findMany.mockResolvedValue([
      {
        userId: ID,
        key: 'membership_plan',
        value: 'monthly',
        user: { id: ID, name: 'Yusuf', email: 'y@test.com' },
      },
      {
        userId: ID,
        key: 'membership_start',
        value: '2026-12-01',
        user: { id: ID, name: 'Yusuf', email: 'y@test.com' },
      },
      {
        userId: ID,
        key: 'member_id',
        value: 'YG123456',
        user: { id: ID, name: 'Yusuf', email: 'y@test.com' },
      },
      {
        userId: OTHER_ID,
        key: 'member_id',
        value: 'YG654321',
        user: { id: OTHER_ID, name: 'Sara', email: 's@test.com' },
      },
    ]);
    const res = mockRes();
    const next = vi.fn();

    await (list as any)({}, res, next);

    expect(next).not.toHaveBeenCalled();
    expect(res.json).toHaveBeenCalledWith({
      success: true,
      data: {
        items: [
          {
            userId: ID,
            name: 'Yusuf',
            email: 'y@test.com',
            plan: 'monthly',
            start: '2026-12-01',
            memberId: 'YG123456',
          },
        ],
      },
    });
  });

  it('cancels a membership by deleting plan and start rows', async () => {
    db.userData.deleteMany.mockResolvedValue({ count: 2 });
    const res = mockRes();
    const next = vi.fn();

    await (cancel as any)({ params: { id: ID } }, res, next);

    expect(db.userData.deleteMany).toHaveBeenCalledWith({
      where: { userId: ID, key: { in: ['membership_plan', 'membership_start'] } },
    });
    expect(res.json).toHaveBeenCalledWith({ success: true });
    expect(next).not.toHaveBeenCalled();
  });

  it('returns a 404 error when there is no active membership', async () => {
    db.userData.deleteMany.mockResolvedValue({ count: 0 });
    const next = vi.fn();

    await (cancel as any)({ params: { id: OTHER_ID } }, mockRes(), next);

    expect(next).toHaveBeenCalledWith(
      expect.objectContaining({ message: 'No active membership', status: 404 }),
    );
  });

  it('returns a 400 error for an invalid id', async () => {
    const next = vi.fn();

    await (cancel as any)({ params: { id: 'not-a-uuid' } }, mockRes(), next);

    expect(db.userData.deleteMany).not.toHaveBeenCalled();
    expect(next).toHaveBeenCalledWith(
      expect.objectContaining({ message: 'Invalid id', status: 400 }),
    );
  });
});