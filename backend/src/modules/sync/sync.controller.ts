import { asyncHandler } from '../../utils/asyncHandler';
import * as service from './sync.service';

const KEY_RE = /^[a-z0-9_]{1,64}$/;

export const list = asyncHandler(async (req, res) => {
  res.json(await service.listAll(req.user!.id));
});

export const save = asyncHandler(async (req, res) => {
  const key = String(req.params.key);
  if (!KEY_RE.test(key)) {
    res.status(400).json({ message: 'Invalid key' });
    return;
  }
  const value = req.body?.value;
  if (value === undefined || value === null) {
    res.status(400).json({ message: 'value is required' });
    return;
  }
  res.json(await service.saveOne(req.user!.id, key, value));
});

export const remove = asyncHandler(async (req, res) => {
  const key = String(req.params.key);
  if (!KEY_RE.test(key)) {
    res.status(400).json({ message: 'Invalid key' });
    return;
  }
  res.json(await service.removeOne(req.user!.id, key));
});