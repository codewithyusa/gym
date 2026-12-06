import { Prisma, WorkoutRecord } from '@prisma/client';
import { prisma } from '../../config/db';
import { RecordInput } from './workouts.schema';

const toDto = (r: WorkoutRecord) => ({
  id: r.clientId,
  name: r.name,
  date: r.date.toISOString(),
  durationSeconds: r.durationSeconds,
  exercises: r.exercises,
});

const upsert = (userId: string, r: RecordInput) => {
  const data = {
    name: r.name,
    date: r.date,
    durationSeconds: r.durationSeconds,
    exercises: r.exercises as Prisma.InputJsonValue,
  };
  return prisma.workoutRecord.upsert({
    where: { userId_clientId: { userId, clientId: r.id } },
    create: { userId, clientId: r.id, ...data },
    update: data,
  });
};

export const saveRecord = async (userId: string, r: RecordInput) =>
  toDto(await upsert(userId, r));

export const saveMany = async (userId: string, records: RecordInput[]) => {
  await prisma.$transaction(records.map((r) => upsert(userId, r)));
  return { synced: records.length };
};

export const listRecords = async (userId: string) => {
  const rows = await prisma.workoutRecord.findMany({
    where: { userId },
    orderBy: { date: 'desc' },
    take: 500,
  });
  return rows.map(toDto);
};