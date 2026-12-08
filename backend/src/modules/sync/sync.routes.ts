import { Router } from 'express';
import { auth } from '../../middleware/auth';
import * as controller from './sync.controller';

const router = Router();

router.use(auth);

router.get('/', controller.list);
router.put('/:key', controller.save);
router.delete('/:key', controller.remove);

export default router;