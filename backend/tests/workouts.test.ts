import { describe, it, expect, vi, beforeEach } from 'vitest';

vi.mock('../src/config/db', () => ({
  prisma: {
    workoutRecord: { upsert: vi.fn(), findMany: vi.fn() },
    $transaction: vi.fn(),
  },
}));

import { prisma } from '../src/config/db';
import * as workouts from '../src/modules/workouts/workouts.service';

const db = prisma as any;

const input = {
  id: 'client-1',
  name: 'Push day',
  date: new Date('2026-12-17T08:00:00.000Z'),
  durationSeconds: 3600,
  exercises: [{ name: 'Bench Press', sets: [{ reps: 10, weightKg: 60 }] }],
};

const row = {
  clientId: 'client-1',
  name: 'Push day',
  date: new Date('2026-12-17T08:00:00.000Z'),
  durationSeconds: 3600,
  exercises: input.exercises,
};

beforeEach(() => {
  vi.resetAllMocks();
});

describe('saveRecord', () => {
  it('upserts by user and client ID and returns a DTO', async () => {
    db.workoutRecord.upsert.mockResolvedValue(row);

    const result = await workouts.saveRecord('u1', input as any);

    expect(db.workoutRecord.upsert).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { userId_clientId: { userId: 'u1', clientId: 'client-1' } },
      }),
    );
    expect(result).toEqual({
      id: 'client-1',
      name: 'Push day',
      date: '2026-12-17T08:00:00.000Z',
      durationSeconds: 3600,
      exercises: input.exercises,
    });
  });
});

describe('saveMany', () => {
  it('runs all upserts in one transaction and reports the count', async () => {
    db.workoutRecord.upsert.mockReturnValue('upsert-promise');
    db.$transaction.mockResolvedValue([]);

    const result = await workouts.saveMany('u1', [
      input as any,
      { ...input, id: 'client-2' } as any,
    ]);

    expect(db.workoutRecord.upsert).toHaveBeenCalledTimes(2);
    expect(db.$transaction).toHaveBeenCalledWith(['upsert-promise', 'upsert-promise']);
    expect(result).toEqual({ synced: 2 });
  });
});

describe('listRecords', () => {
  it('returns the newest 500 records of the user as DTOs', async () => {
    db.workoutRecord.findMany.mockResolvedValue([row]);

    const result = await workouts.listRecords('u1');

    expect(db.workoutRecord.findMany).toHaveBeenCalledWith({
      where: { userId: 'u1' },
      orderBy: { date: 'desc' },
      take: 500,
    });
    expect(result).toHaveLength(1);
    expect(result[0].id).toBe('client-1');
    expect(result[0].date).toBe('2026-12-17T08:00:00.000Z');
  });

  it('returns an empty list when the user has no workouts', async () => {
    db.workoutRecord.findMany.mockResolvedValue([]);
    expect(await workouts.listRecords('u1')).toEqual([]);
  });
});