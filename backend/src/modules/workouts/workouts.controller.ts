import { asyncHandler } from '../../utils/asyncHandler';
import * as service from './workouts.service';

export const save = asyncHandler(async (req, res) => {
  res.status(201).json(await service.saveRecord(req.user!.id, req.body));
});

export const saveBulk = asyncHandler(async (req, res) => {
  res.json(await service.saveMany(req.user!.id, req.body.records));
});

export const list = asyncHandler(async (req, res) => {
  res.json(await service.listRecords(req.user!.id));
});