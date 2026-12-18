import { createHash } from 'crypto';
import { prisma } from '../../config/db';
import { ApiError } from '../../utils/apiError';
import { comparePassword, hashPassword, DUMMY_HASH } from '../../utils/hash';
import { signAccessToken, signRefreshToken, verifyRefreshToken } from '../../utils/jwt';

type UserRow = { id: string; name: string; email: string; role: string };

const hashToken = (t: string) => createHash('sha256').update(t).digest('hex');

const publicUser = (u: UserRow) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  role: u.role,
});

const issueTokens = async (user: { id: string; role: string }) => {
  const payload = { sub: user.id, role: user.role };
  const accessToken = signAccessToken(payload);
  const refreshToken = signRefreshToken(payload);
  await prisma.refreshToken.create({
    data: {
      token: hashToken(refreshToken),
      userId: user.id,
      expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
    },
  });
  return { accessToken, refreshToken };
};

export const register = async (name: string, email: string, password: string) => {
  const exists = await prisma.user.findUnique({ where: { email } });
  if (exists) throw new ApiError(409, 'Email already in use');

  const user = await prisma.user.create({
    data: { name, email, passwordHash: await hashPassword(password) },
  });
  return { user: publicUser(user), ...(await issueTokens(user)) };
};

export const login = async (email: string, password: string) => {
  const user = await prisma.user.findUnique({ where: { email } });
  const ok = await comparePassword(password, user?.passwordHash ?? DUMMY_HASH);
  if (!user || !ok) throw new ApiError(401, 'Invalid email or password');
  return { user: publicUser(user), ...(await issueTokens(user)) };
};

export const refresh = async (token: string) => {
  let payload;
  try {
    payload = verifyRefreshToken(token);
  } catch {
    throw new ApiError(401, 'Invalid refresh token');
  }

  const { count } = await prisma.refreshToken.deleteMany({
    where: { token: hashToken(token), expiresAt: { gt: new Date() } },
  });
  if (count !== 1) throw new ApiError(401, 'Invalid refresh token');

  const user = await prisma.user.findUnique({ where: { id: payload.sub } });
  if (!user) throw new ApiError(401, 'User not found');
  return issueTokens(user);
};

export const logout = async (token: string) => {
  await prisma.refreshToken.deleteMany({ where: { token: hashToken(token) } });
};

export const me = async (id: string) => {
  const user = await prisma.user.findUnique({ where: { id } });
  if (!user) throw new ApiError(404, 'User not found');
  return publicUser(user);
};