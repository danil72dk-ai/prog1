const express = require('express');
const { body } = require('express-validator');
const { authRequired } = require('../middlewares/authMiddleware');
const ctrl = require('../controllers/chatController');

const router = express.Router();
router.use(authRequired);

router.post('/conversation', ctrl.getOrCreateConversation);
router.get('/conversation', ctrl.myConversations);
router.get('/conversation/:id/messages', ctrl.getMessages);
router.post('/conversation/:id/messages', [body('text').isLength({ min: 1 })], ctrl.sendMessage);

module.exports = router;
