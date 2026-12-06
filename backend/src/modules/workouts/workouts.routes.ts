import { Router } from 'express';
import { auth } from '../../middleware/auth';
import { validate } from '../../middleware/validate';
import * as controller from './workouts.controller';
import { bulkSchema, recordSchema } from './workouts.schema';

const router = Router();

router.use(auth);

router.get('/records', controller.list);
router.post('/records', validate(recordSchema), controller.save);
router.post('/records/bulk', validate(bulkSchema), controller.saveBulk);

export default router;