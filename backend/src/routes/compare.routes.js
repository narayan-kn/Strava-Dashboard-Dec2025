import express from 'express';
import { compareController } from '../controllers/compare.controller.js';
import { authenticate } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticate);

router.post('/users', compareController.compareUsers);
router.get('/leaderboard', compareController.getLeaderboard);

export default router;
