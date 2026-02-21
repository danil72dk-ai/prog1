const express = require('express');
const { authRequired, adminOnly } = require('../middlewares/authMiddleware');
const ctrl = require('../controllers/adminController');

const router = express.Router();
router.use(authRequired, adminOnly);

router.get('/users', ctrl.users);
router.patch('/users/:userId/block', ctrl.toggleBlockUser);
router.get('/ads/pending', ctrl.pendingAds);
router.patch('/ads/:adId/moderate', ctrl.moderateAd);
router.get('/complaints', ctrl.complaints);

module.exports = router;
