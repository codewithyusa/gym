import { Router } from 'express';
import authRoutes from '../modules/auth/auth.routes';
import workoutsRoutes from '../modules/workouts/workouts.routes';

const router = Router();

router.use('/auth', authRoutes);
router.use('/workouts', workoutsRoutes);

export default router;