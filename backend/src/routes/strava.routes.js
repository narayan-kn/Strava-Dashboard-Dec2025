import express from 'express';
import { stravaController } from '../controllers/strava.controller.js';
import { authenticate } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticate);

router.get('/athlete', stravaController.getAthlete);
router.get('/activities', stravaController.getActivities);
router.get('/activities/db', stravaController.getActivitiesFromDB);
router.get('/activities/cities', stravaController.getCities);
router.get('/activity/:id', stravaController.getActivity);
router.get('/stats', stravaController.getStats);
router.post('/sync', stravaController.syncActivities);

export default router;
