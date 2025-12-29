import express from 'express';
import { userController } from '../controllers/user.controller.js';
import { authenticate } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticate);

router.get('/search', userController.search);
router.get('/connections', userController.getConnections);
router.get('/connections/pending', userController.getPendingRequests);
router.post('/connections/request', userController.sendConnectionRequest);
router.put('/connections/:id/accept', userController.acceptConnection);
router.delete('/connections/:id', userController.removeConnection);
router.get('/:id', userController.getProfile);
router.get('/:id/activities', userController.getActivities);
router.get('/:id/stats', userController.getStats);

export default router;
