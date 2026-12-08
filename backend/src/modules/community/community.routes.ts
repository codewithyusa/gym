import { Router } from 'express';
import { auth } from '../../middleware/auth';
import * as controller from './community.controller';

const router = Router();

router.use(auth);

router.get('/posts', controller.list);
router.post('/posts', controller.create);
router.post('/posts/:id/like', controller.like);
router.delete('/posts/:id', controller.remove);

export default router;