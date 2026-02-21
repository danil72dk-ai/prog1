const express = require('express');
const { body } = require('express-validator');
const { authRequired } = require('../middlewares/authMiddleware');
const upload = require('../middlewares/uploadMiddleware');
const ctrl = require('../controllers/adController');

const router = express.Router();

router.get('/', ctrl.listAds);
router.get('/favorites/list', authRequired, ctrl.favoriteAds);
router.get('/:id', ctrl.getAdById);

router.post('/', authRequired, upload.array('images', 5), [
  body('title').isLength({ min: 3 }),
  body('description').isLength({ min: 10 }),
  body('price').isFloat({ min: 0 }),
  body('category').notEmpty(),
  body('city').notEmpty(),
], ctrl.createAd);

router.post('/:adId/favorite', authRequired, ctrl.toggleFavorite);
router.post('/:adId/report', authRequired, [body('reason').isLength({ min: 5 })], ctrl.reportAd);

module.exports = router;
