const express = require('express');
const { body } = require('express-validator');
const ctrl = require('../controllers/authController');
const { authRequired } = require('../middlewares/authMiddleware');

const router = express.Router();

router.post('/register', [
  body('name').isLength({ min: 2 }),
  body('email').isEmail(),
  body('password').isLength({ min: 6 }),
], ctrl.register);
router.post('/login', ctrl.login);
router.post('/refresh', ctrl.refresh);
router.post('/logout', authRequired, ctrl.logout);
router.get('/me', authRequired, ctrl.me);

module.exports = router;
