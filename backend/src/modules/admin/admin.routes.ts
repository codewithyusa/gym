import { Router } from 'express';
import { auth } from '../../middleware/auth';
import { requireRole } from '../../middleware/role';
import * as c from './admin.controller';
import * as m from './admin.memberships';

const router = Router();
router.use(auth, requireRole('ADMIN'));

router.get('/stats', c.stats);
router.get('/users', c.users);
router.patch('/users/:id/role', c.updateRole);
router.get('/posts', c.posts);
router.delete('/posts/:id', c.removePost);
router.get('/checkins', c.checkins);
router.get('/memberships', m.list);
router.delete('/memberships/:id', m.cancel);

export default router;