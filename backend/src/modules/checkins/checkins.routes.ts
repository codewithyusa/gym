import { Router } from 'express';
import { auth } from '../../middleware/auth';
import { requireRole } from '../../middleware/role';
import * as c from './checkins.controller';

const router = Router();
router.post('/', auth, requireRole('ADMIN'), c.create);

export default router;