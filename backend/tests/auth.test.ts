import { beforeEach, describe, expect, it, vi } from 'vitest';
import { createHash } from 'crypto';

const db = vi.hoisted(() => ({
  user: { findUnique: vi.fn(), create: vi.fn() },
  refreshToken: { create: vi.fn(), deleteMany: vi.fn() },
}));

vi.mock('../src/config/db', () => ({ prisma: db }));
vi.mock('../src/utils/hash', () => ({
  hashPassword: vi.fn(),
  comparePassword: vi.fn(),
  DUMMY_HASH: 'dummy-hash',
}));
vi.mock('../src/utils/jwt', () => ({
  signAccessToken: vi.fn(),
  signRefreshToken: vi.fn(),
  verifyRefreshToken: vi.fn(),
}));

import * as auth from '../src/modules/auth/auth.service';
import { comparePassword, hashPassword } from '../src/utils/hash';
import { signAccessToken, signRefreshToken, verifyRefreshToken } from '../src/utils/jwt';

const sha = (t: string) => createHash('sha256').update(t).digest('hex');

const userRow = {
  id: 'u1',
  name: 'Yusuf',
  email: 'y@test.com',
  role: 'MEMBER',
  passwordHash: 'secret-hash',
};

const publicUser = { id: 'u1', name: 'Yusuf', email: 'y@test.com', role: 'MEMBER' };

beforeEach(() => {
  vi.resetAllMocks();
  vi.mocked(signAccessToken).mockReturnValue('access-token');
  vi.mocked(signRefreshToken).mockReturnValue('refresh-token');
  db.refreshToken.create.mockResolvedValue({});
});

describe('register', () => {
  it('rejects an email that is already in use', async () => {
    db.user.findUnique.mockResolvedValue(userRow);
    await expect(auth.register('Yusuf', 'y@test.com', 'password123')).rejects.toThrow(
      'Email already in use',
    );
    expect(db.user.create).not.toHaveBeenCalled();
  });

  it('hashes the password, stores a hashed refresh token and hides the hash', async () => {
    db.user.findUnique.mockResolvedValue(null);
    vi.mocked(hashPassword).mockResolvedValue('secret-hash');
    db.user.create.mockResolvedValue(userRow);

    const result = await auth.register('Yusuf', 'y@test.com', 'password123');

    expect(db.user.create).toHaveBeenCalledWith({
      data: { name: 'Yusuf', email: 'y@test.com', passwordHash: 'secret-hash' },
    });
    expect(db.refreshToken.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ token: sha('refresh-token'), userId: 'u1' }),
    });
    expect(result.user).toEqual(publicUser);
    expect(result.user).not.toHaveProperty('passwordHash');
    expect(result.accessToken).toBe('access-token');
    expect(result.refreshToken).toBe('refresh-token');
  });
});

describe('login', () => {
  it('rejects an unknown email without skipping the password check', async () => {
    db.user.findUnique.mockResolvedValue(null);
    vi.mocked(comparePassword).mockResolvedValue(false);

    await expect(auth.login('x@test.com', 'pw')).rejects.toThrow(
      'Invalid email or password',
    );
    expect(comparePassword).toHaveBeenCalledWith('pw', 'dummy-hash');
  });

  it('rejects a wrong password', async () => {
    db.user.findUnique.mockResolvedValue(userRow);
    vi.mocked(comparePassword).mockResolvedValue(false);

    await expect(auth.login('y@test.com', 'wrong')).rejects.toThrow(
      'Invalid email or password',
    );
  });

  it('returns tokens and a public user on success', async () => {
    db.user.findUnique.mockResolvedValue(userRow);
    vi.mocked(comparePassword).mockResolvedValue(true);

    const result = await auth.login('y@test.com', 'password123');

    expect(result.user).toEqual(publicUser);
    expect(result.user).not.toHaveProperty('passwordHash');
    expect(result.accessToken).toBe('access-token');
    expect(result.refreshToken).toBe('refresh-token');
  });
});

describe('refresh', () => {
  it('rejects a token that fails verification', async () => {
    vi.mocked(verifyRefreshToken).mockImplementation(() => {
      throw new Error('bad token');
    });

    await expect(auth.refresh('bad')).rejects.toThrow('Invalid refresh token');
    expect(db.refreshToken.deleteMany).not.toHaveBeenCalled();
  });

  it('rejects a token that is not stored or has expired', async () => {
    vi.mocked(verifyRefreshToken).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.deleteMany.mockResolvedValue({ count: 0 });

    await expect(auth.refresh('old-token')).rejects.toThrow('Invalid refresh token');
    expect(db.user.findUnique).not.toHaveBeenCalled();
  });

  it('rejects when the user no longer exists', async () => {
    vi.mocked(verifyRefreshToken).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.deleteMany.mockResolvedValue({ count: 1 });
    db.user.findUnique.mockResolvedValue(null);

    await expect(auth.refresh('old-token')).rejects.toThrow('User not found');
  });

  it('rotates the token: deletes the old one and issues a new pair', async () => {
    vi.mocked(verifyRefreshToken).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.deleteMany.mockResolvedValue({ count: 1 });
    db.user.findUnique.mockResolvedValue(userRow);

    const result = await auth.refresh('old-token');

    expect(db.refreshToken.deleteMany).toHaveBeenCalledWith({
      where: { token: sha('old-token'), expiresAt: { gt: expect.any(Date) } },
    });
    expect(db.refreshToken.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ token: sha('refresh-token'), userId: 'u1' }),
    });
    expect(result.accessToken).toBe('access-token');
    expect(result.refreshToken).toBe('refresh-token');
  });

  it('rejects a second use of the same token', async () => {
    vi.mocked(verifyRefreshToken).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.deleteMany
      .mockResolvedValueOnce({ count: 1 })
      .mockResolvedValueOnce({ count: 0 });
    db.user.findUnique.mockResolvedValue(userRow);

    await auth.refresh('old-token');
    await expect(auth.refresh('old-token')).rejects.toThrow('Invalid refresh token');
  });
});

describe('logout', () => {
  it('deletes the hashed refresh token', async () => {
    db.refreshToken.deleteMany.mockResolvedValue({ count: 1 });

    await auth.logout('some-token');

    expect(db.refreshToken.deleteMany).toHaveBeenCalledWith({
      where: { token: sha('some-token') },
    });
  });
});

describe('me', () => {
  it('throws when the user is missing', async () => {
    db.user.findUnique.mockResolvedValue(null);
    await expect(auth.me('u1')).rejects.toThrow('User not found');
  });

  it('returns the public user', async () => {
    db.user.findUnique.mockResolvedValue(userRow);
    const result = await auth.me('u1');
    expect(result).toEqual(publicUser);
    expect(result).not.toHaveProperty('passwordHash');
  });
});