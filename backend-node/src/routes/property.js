import { Router } from 'express';
import multer from 'multer';
import { protect } from '../middleware/auth.js';
import { create, list, get, remove } from '../controllers/property.js';

const router = Router();
const upload = multer({ dest: 'uploads/' });

router.post('/', protect, upload.single('image'), create);
router.get('/', list);
router.get('/:id', get);
router.delete('/:id', protect, remove);

export default router;