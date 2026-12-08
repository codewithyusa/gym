import { Prisma } from '@prisma/client';
import { prisma } from '../../config/db';

export const listAll = async (userId: string) => {
  const rows = await prisma.userData.findMany({ where: { userId } });
  return rows.map((r) => ({
    key: r.key,
    value: r.value,
    updatedAt: r.updatedAt.toISOString(),
  }));
};

export const saveOne = async (userId: string, key: string, value: unknown) => {
  const v = value as Prisma.InputJsonValue;
  const row = await prisma.userData.upsert({
    where: { userId_key: { userId, key } },
    create: { userId, key, value: v },
    update: { value: v },
  });
  return { key: row.key, updatedAt: row.updatedAt.toISOString() };
};

export const removeOne = async (userId: string, key: string) => {
  const r = await prisma.userData.deleteMany({ where: { userId, key } });
  return { deleted: r.count > 0 };
};