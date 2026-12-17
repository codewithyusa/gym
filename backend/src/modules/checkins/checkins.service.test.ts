import { describe, it, expect, vi, beforeEach } from 'vitest';

vi.mock('../../config/db', () => ({
  prisma: {
    userData: { findFirst: vi.fn(), findUnique: vi.fn() },
    checkIn: { create: vi.fn() },
  },
}));

import { prisma } from '../../config/db';
import { checkIn } from './checkins.service';

const db = prisma as any;

describe('checkIn service', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('throws when the member ID is unknown', async () => {
    db.userData.findFirst.mockResolvedValue(null);
    await expect(checkIn('YG000000')).rejects.toThrow('Unknown member ID');
    expect(db.checkIn.create).not.toHaveBeenCalled();
  });

  it('records a check-in and returns the member name and plan', async () => {
    db.userData.findFirst.mockResolvedValue({
      userId: 'u1',
      user: { name: 'Yusuf' },
    });
    db.userData.findUnique.mockResolvedValue({ value: 'monthly' });
    const createdAt = new Date();
    db.checkIn.create.mockResolvedValue({ id: 'c1', createdAt });

    const result = await checkIn('YG374848');

    expect(db.checkIn.create).toHaveBeenCalledWith({
      data: { memberId: 'YG374848', userId: 'u1' },
    });
    expect(result).toEqual({
      id: 'c1',
      memberId: 'YG374848',
      name: 'Yusuf',
      plan: 'monthly',
      createdAt,
    });
  });

  it('returns plan as null when the member has no plan', async () => {
    db.userData.findFirst.mockResolvedValue({
      userId: 'u1',
      user: { name: 'Yusuf' },
    });
    db.userData.findUnique.mockResolvedValue(null);
    db.checkIn.create.mockResolvedValue({ id: 'c2', createdAt: new Date() });

    const result = await checkIn('YG374848');
    expect(result.plan).toBeNull();
  });
});