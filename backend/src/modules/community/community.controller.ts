import { asyncHandler } from '../../utils/asyncHandler';
import { assertId } from '../../utils/ids';
import { cleanText } from '../../utils/sanitize';
import * as service from './community.service';

export const list = asyncHandler(async (req, res) => {
  res.json(await service.list(req.user!.id));
});

export const create = asyncHandler(async (req, res) => {
  const raw = typeof req.body?.content === 'string' ? req.body.content : '';
  const content = cleanText(raw.slice(0, 2000));
  if (content.length < 1 || content.length > 500) {
    res.status(400).json({ message: 'Post must be 1-500 characters' });
    return;
  }
  res.status(201).json(await service.create(req.user!.id, content));
});

export const like = asyncHandler(async (req, res) => {
  const out = await service.toggleLike(req.user!.id, assertId(req.params.id));
  if (!out) {
    res.status(404).json({ message: 'Post not found' });
    return;
  }
  res.json(out);
});

export const remove = asyncHandler(async (req, res) => {
  res.json(await service.remove(req.user!.id, assertId(req.params.id)));
});