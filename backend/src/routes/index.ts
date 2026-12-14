import { Router } from 'express';
import authRoutes from '../modules/auth/auth.routes';
import workoutsRoutes from '../modules/workouts/workouts.routes';
import syncRoutes from '../modules/sync/sync.routes';
import communityRoutes from '../modules/community/community.routes';
import adminRoutes from '../modules/admin/admin.routes';

const router = Router();

router.use('/auth', authRoutes);
router.use('/workouts', workoutsRoutes);
router.use('/sync', syncRoutes);
router.use('/community', communityRoutes);
router.use('/admin', adminRoutes);

export default router;