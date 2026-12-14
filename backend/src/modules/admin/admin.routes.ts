import { Router } from 'express';
import { auth } from '../../middleware/auth';
import { requireRole } from '../../middleware/role';
import * as c from './admin.controller';

const router = Router();
router.use(auth, requireRole('ADMIN'));

router.get('/stats', c.stats);
router.get('/users', c.users);
router.patch('/users/:id/role', c.updateRole);

export default router;