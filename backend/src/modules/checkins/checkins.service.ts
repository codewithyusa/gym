import { prisma } from '../../config/db';
import { ApiError } from '../../utils/apiError';

export const checkIn = async (memberId: string) => {
  const row = await prisma.userData.findFirst({
    where: { key: 'member_id', value: { equals: memberId } },
    include: { user: { select: { name: true } } },
  });
  if (!row) throw new ApiError(404, 'Unknown member ID');

  const plan = await prisma.userData.findUnique({
    where: { userId_key: { userId: row.userId, key: 'membership_plan' } },
  });

  const rec = await prisma.checkIn.create({
    data: { memberId, userId: row.userId },
  });

  return {
    id: rec.id,
    memberId,
    name: row.user.name,
    plan: plan?.value ?? null,
    createdAt: rec.createdAt,
  };
};