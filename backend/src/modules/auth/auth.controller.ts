import { asyncHandler } from '../../utils/asyncHandler';
import * as service from './auth.service';

export const register = asyncHandler(async (req, res) => {
  const { name, email, password } = req.body;
  res.status(201).json(await service.register(name, email, password));
});

export const login = asyncHandler(async (req, res) => {
  const { email, password } = req.body;
  res.json(await service.login(email, password));
});

export const refresh = asyncHandler(async (req, res) => {
  res.json(await service.refresh(req.body.refreshToken));
});

export const logout = asyncHandler(async (req, res) => {
  await service.logout(req.body.refreshToken);
  res.json({ message: 'Logged out' });
});

export const me = asyncHandler(async (req, res) => {
  res.json(await service.me(req.user!.id));
});