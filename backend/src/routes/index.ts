import { Router } from 'express';
import authRoutes from '../modules/auth/auth.routes';
import workoutsRoutes from '../modules/workouts/workouts.routes';
import syncRoutes from '../modules/sync/sync.routes';

const router = Router();

router.use('/auth', authRoutes);
router.use('/workouts', workoutsRoutes);
router.use('/sync', syncRoutes);

export default router;