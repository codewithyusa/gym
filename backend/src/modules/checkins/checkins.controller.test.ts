import { describe, it, expect, vi, beforeEach } from 'vitest';

vi.mock('./checkins.service', () => ({
  checkIn: vi.fn(),
}));

import * as service from './checkins.service';
import { create } from './checkins.controller';

const mockRes = () => {
  const res: any = {};
  res.status = vi.fn().mockReturnValue(res);
  res.json = vi.fn().mockReturnValue(res);
  return res;
};

describe('checkins controller', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('uppercases the member ID and returns 201', async () => {
    (service.checkIn as any).mockResolvedValue({ name: 'Yusuf' });
    const res = mockRes();
    const next = vi.fn();

    await (create as any)({ body: { memberId: 'yg374848' } }, res, next);

    expect(service.checkIn).toHaveBeenCalledWith('YG374848');
    expect(res.status).toHaveBeenCalledWith(201);
    expect(res.json).toHaveBeenCalledWith({
      success: true,
      data: { name: 'Yusuf' },
    });
    expect(next).not.toHaveBeenCalled();
  });

  it.each(['', 'ABC123', 'YG12345', 'YG1234567', 'XX123456'])(
    'rejects invalid member ID "%s"',
    async (bad) => {
      const res = mockRes();
      const next = vi.fn();

      await (create as any)({ body: { memberId: bad } }, res, next);

      expect(service.checkIn).not.toHaveBeenCalled();
      expect(next).toHaveBeenCalledWith(
        expect.objectContaining({ message: 'Invalid member ID' }),
      );
    },
  );

  it('rejects a missing body', async () => {
    const res = mockRes();
    const next = vi.fn();

    await (create as any)({ body: undefined }, res, next);

    expect(next).toHaveBeenCalledWith(
      expect.objectContaining({ message: 'Invalid member ID' }),
    );
  });
});