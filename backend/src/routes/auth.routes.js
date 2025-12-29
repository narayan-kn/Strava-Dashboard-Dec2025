import express from 'express';
import { authController } from '../controllers/auth.controller.js';
import { authenticate, optionalAuth } from '../middleware/auth.middleware.js';

const router = express.Router();

router.get('/strava', authController.getAuthUrl);
router.get('/callback', authController.handleCallback);
router.get('/status', optionalAuth, authController.getStatus);
router.post('/logout', authController.logout);
router.get('/me', authenticate, authController.getMe);

export default router;
