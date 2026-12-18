import { asyncHandler } from '../../utils/asyncHandler';
import { prisma } from '../../config/db';
import * as service from './sync.service';

const ALLOWED_KEYS = new Set([
  'class_bookings',
  'nutrition_log',
  'calorie_goal',
  'trainer_bookings',
  'membership_plan',
  'membership_start',
  'member_id',
]);

const MAX_VALUE_BYTES = 50_000;
const MEMBER_ID_RE = /^YG\d{6}$/;

export const list = asyncHandler(async (req, res) => {
  res.json(await service.listAll(req.user!.id));
});

export const save = asyncHandler(async (req, res) => {
  const key = String(req.params.key);
  if (!ALLOWED_KEYS.has(key)) {
    res.status(400).json({ message: 'Invalid key' });
    return;
  }

  const value = req.body?.value;
  if (value === undefined || value === null) {
    res.status(400).json({ message: 'value is required' });
    return;
  }
  if (JSON.stringify(value).length > MAX_VALUE_BYTES) {
    res.status(413).json({ message: 'Value too large' });
    return;
  }

  if (key === 'member_id') {
    if (typeof value !== 'string' || !MEMBER_ID_RE.test(value)) {
      res.status(400).json({ message: 'Invalid member ID' });
      return;
    }
    const taken = await prisma.userData.findFirst({
      where: { key: 'member_id', value: { equals: value }, NOT: { userId: req.user!.id } },
      select: { userId: true },
    });
    if (taken) {
      res.status(409).json({ message: 'Member ID already in use' });
      return;
    }
  }

  res.json(await service.saveOne(req.user!.id, key, value));
});

export const remove = asyncHandler(async (req, res) => {
  const key = String(req.params.key);
  if (!ALLOWED_KEYS.has(key)) {
    res.status(400).json({ message: 'Invalid key' });
    return;
  }
  res.json(await service.removeOne(req.user!.id, key));
});