import { z } from 'zod';

const setSchema = z.object({
  reps: z.number().int().min(0).max(1000),
  weightKg: z.number().min(0).max(2000),
  done: z.boolean(),
});

const exerciseSchema = z.object({
  name: z.string().trim().min(1).max(100),
  sets: z.array(setSchema).max(100),
});

export const recordSchema = z.object({
  id: z.string().trim().min(1).max(100),
  name: z.string().trim().min(1).max(100),
  date: z.coerce.date(),
  durationSeconds: z.number().int().min(0).max(24 * 60 * 60),
  exercises: z.array(exerciseSchema).max(100),
});

export const bulkSchema = z.object({
  records: z.array(recordSchema).max(500),
});

export type RecordInput = z.infer<typeof recordSchema>;