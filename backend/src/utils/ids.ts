import { ApiError } from './apiError';

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export const assertId = (id: unknown): string => {
  if (typeof id !== 'string' || !UUID.test(id)) throw new ApiError(400, 'Invalid id');
  return id;
};