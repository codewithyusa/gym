import { describe, it, expect, vi, beforeEach } from 'vitest';

vi.mock('../src/config/db', () => ({
  prisma: {
    user: { findUnique: vi.fn(), create: vi.fn() },
    refreshToken: {
      create: vi.fn(),
      findUnique: vi.fn(),
      delete: vi.fn(),
      deleteMany: vi.fn(),
    },
  },
}));
vi.mock('../src/utils/hash', () => ({
  hashPassword: vi.fn(),
  comparePassword: vi.fn(),
}));
vi.mock('../src/utils/jwt', () => ({
  signAccessToken: vi.fn(),
  signRefreshToken: vi.fn(),
  verifyRefreshToken: vi.fn(),
}));

import { prisma } from '../src/config/db';
import { comparePassword, hashPassword } from '../src/utils/hash';
import {
  signAccessToken,
  signRefreshToken,
  verifyRefreshToken,
} from '../src/utils/jwt';
import * as auth from '../src/modules/auth/auth.service';

const db = prisma as any;
const user = {
  id: 'u1',
  name: 'Yusuf',
  email: 'y@test.com',
  role: 'MEMBER',
  passwordHash: 'secret-hash',
};

beforeEach(() => {
  vi.resetAllMocks();
  (signAccessToken as any).mockReturnValue('access-token');
  (signRefreshToken as any).mockReturnValue('refresh-token');
});

describe('register', () => {
  it('rejects an email that is already in use', async () => {
    db.user.findUnique.mockResolvedValue(user);
    await expect(auth.register('Yusuf', 'y@test.com', 'pw123456')).rejects.toThrow(
      'Email already in use',
    );
    expect(db.user.create).not.toHaveBeenCalled();
  });

  it('hashes the password, stores a refresh token and hides the hash', async () => {
    db.user.findUnique.mockResolvedValue(null);
    (hashPassword as any).mockResolvedValue('secret-hash');
    db.user.create.mockResolvedValue(user);

    const result = await auth.register('Yusuf', 'y@test.com', 'pw123456');

    expect(db.user.create).toHaveBeenCalledWith({
      data: { name: 'Yusuf', email: 'y@test.com', passwordHash: 'secret-hash' },
    });
    expect(db.refreshToken.create).toHaveBeenCalledWith({
      data: expect.objectContaining({ token: 'refresh-token', userId: 'u1' }),
    });
    expect(result.accessToken).toBe('access-token');
    expect(result.refreshToken).toBe('refresh-token');
    expect(result.user).toEqual({
      id: 'u1',
      name: 'Yusuf',
      email: 'y@test.com',
      role: 'MEMBER',
    });
    expect(result.user).not.toHaveProperty('passwordHash');
  });
});

describe('login', () => {
  it('rejects an unknown email', async () => {
    db.user.findUnique.mockResolvedValue(null);
    await expect(auth.login('x@test.com', 'pw')).rejects.toThrow(
      'Invalid email or password',
    );
  });

  it('rejects a wrong password', async () => {
    db.user.findUnique.mockResolvedValue(user);
    (comparePassword as any).mockResolvedValue(false);
    await expect(auth.login('y@test.com', 'wrong')).rejects.toThrow(
      'Invalid email or password',
    );
    expect(signAccessToken).not.toHaveBeenCalled();
  });

  it('returns tokens and a public user on success', async () => {
    db.user.findUnique.mockResolvedValue(user);
    (comparePassword as any).mockResolvedValue(true);

    const result = await auth.login('y@test.com', 'pw123456');

    expect(result.accessToken).toBe('access-token');
    expect(result.user).not.toHaveProperty('passwordHash');
    expect(signAccessToken).toHaveBeenCalledWith({ sub: 'u1', role: 'MEMBER' });
  });
});

describe('refresh', () => {
  it('rejects a token that fails verification', async () => {
    (verifyRefreshToken as any).mockImplementation(() => {
      throw new Error('bad token');
    });
    await expect(auth.refresh('junk')).rejects.toThrow('Invalid refresh token');
  });

  it('rejects a token that is not stored', async () => {
    (verifyRefreshToken as any).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.findUnique.mockResolvedValue(null);
    await expect(auth.refresh('t')).rejects.toThrow('Refresh token expired');
  });

  it('rejects a stored token that has expired', async () => {
    (verifyRefreshToken as any).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.findUnique.mockResolvedValue({
      token: 't',
      expiresAt: new Date(Date.now() - 1000),
    });
    await expect(auth.refresh('t')).rejects.toThrow('Refresh token expired');
  });

  it('rejects when the user no longer exists', async () => {
    (verifyRefreshToken as any).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.findUnique.mockResolvedValue({
      token: 't',
      expiresAt: new Date(Date.now() + 100000),
    });
    db.user.findUnique.mockResolvedValue(null);
    await expect(auth.refresh('t')).rejects.toThrow('User not found');
  });

  it('rotates the token: deletes the old one and issues a new pair', async () => {
    (verifyRefreshToken as any).mockReturnValue({ sub: 'u1', role: 'MEMBER' });
    db.refreshToken.findUnique.mockResolvedValue({
      token: 'old',
      expiresAt: new Date(Date.now() + 100000),
    });
    db.user.findUnique.mockResolvedValue(user);

    const result = await auth.refresh('old');

    expect(db.refreshToken.delete).toHaveBeenCalledWith({ where: { token: 'old' } });
    expect(result).toEqual({
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
    });
  });
});

describe('logout', () => {
  it('deletes the refresh token', async () => {
    await auth.logout('some-token');
    expect(db.refreshToken.deleteMany).toHaveBeenCalledWith({
      where: { token: 'some-token' },
    });
  });
});

describe('me', () => {
  it('throws when the user is missing', async () => {
    db.user.findUnique.mockResolvedValue(null);
    await expect(auth.me('nope')).rejects.toThrow('User not found');
  });

  it('returns the public user', async () => {
    db.user.findUnique.mockResolvedValue(user);
    const result = await auth.me('u1');
    expect(result).toEqual({
      id: 'u1',
      name: 'Yusuf',
      email: 'y@test.com',
      role: 'MEMBER',
    });
  });
});