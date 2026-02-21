const express = require('express');
const { body } = require('express-validator');
const { authRequired } = require('../middlewares/authMiddleware');
const ctrl = require('../controllers/userController');

const router = express.Router();
router.use(authRequired);

router.put('/profile', [body('name').isLength({ min: 2 })], ctrl.updateProfile);
router.put('/password', [body('newPassword').isLength({ min: 6 })], ctrl.changePassword);
router.get('/my-ads', ctrl.myAds);

module.exports = router;
