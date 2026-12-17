import { Role } from '@prisma/client';
import { prisma } from '../../config/db';

export const getStats = async () => {
  const weekAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
  const [members, trainers, admins, workouts, posts, newUsers] =
    await Promise.all([
      prisma.user.count({ where: { role: 'MEMBER' } }),
      prisma.user.count({ where: { role: 'TRAINER' } }),
      prisma.user.count({ where: { role: 'ADMIN' } }),
      prisma.workoutRecord.count(),
      prisma.post.count(),
      prisma.user.count({ where: { createdAt: { gte: weekAgo } } }),
    ]);
  return { members, trainers, admins, workouts, posts, newUsersThisWeek: newUsers };
};

export const listUsers = async (search: string, page: number, limit: number) => {
  const where = search
    ? {
        OR: [
          { name: { contains: search, mode: 'insensitive' as const } },
          { email: { contains: search, mode: 'insensitive' as const } },
        ],
      }
    : {};
  const [items, total] = await Promise.all([
    prisma.user.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      skip: (page - 1) * limit,
      take: limit,
      select: { id: true, name: true, email: true, role: true, createdAt: true },
    }),
    prisma.user.count({ where }),
  ]);
  return { items, total, page, limit };
};

export const setRole = (id: string, role: Role) =>
  prisma.user.update({
    where: { id },
    data: { role },
    select: { id: true, name: true, email: true, role: true },
  });

export const listPosts = async (page: number, limit: number) => {
  const [items, total] = await Promise.all([
    prisma.post.findMany({
      orderBy: { createdAt: 'desc' },
      skip: (page - 1) * limit,
      take: limit,
      select: {
        id: true,
        content: true,
        createdAt: true,
        user: { select: { name: true, email: true } },
        _count: { select: { likes: true } },
      },
    }),
    prisma.post.count(),
  ]);
  return { items, total, page, limit };
};

export const deletePost = (id: string) => prisma.post.delete({ where: { id } });

export const listCheckIns = async (page: number, limit: number) => {
  const [items, total] = await Promise.all([
    prisma.checkIn.findMany({
      orderBy: { createdAt: 'desc' },
      skip: (page - 1) * limit,
      take: limit,
      select: {
        id: true,
        memberId: true,
        createdAt: true,
        user: { select: { name: true, email: true } },
      },
    }),
    prisma.checkIn.count(),
  ]);
  return { items, total, page, limit };
};