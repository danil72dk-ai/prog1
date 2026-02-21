const { Op } = require('sequelize');
const { validationResult } = require('express-validator');
const { Ad, AdImage, User, Favorite } = require('../models');
const { processImages } = require('../utils/imageUtils');

exports.createAd = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });
  const { title, description, price, category, city } = req.body;
  const ad = await Ad.create({ title, description, price, category, city, userId: req.user.id, status: 'pending' });

  const processed = await processImages(req.files || []);
  if (processed.length) {
    await AdImage.bulkCreate(processed.map((img) => ({ ...img, adId: ad.id })));
  }

  const created = await Ad.findByPk(ad.id, { include: [{ model: AdImage, as: 'images' }] });
  res.status(201).json(created);
};

exports.listAds = async (req, res) => {
  const page = Number(req.query.page || 1);
  const limit = Number(req.query.limit || 12);
  const offset = (page - 1) * limit;
  const { q, category, city, minPrice, maxPrice } = req.query;

  const where = { status: 'published' };
  if (q) where[Op.or] = [{ title: { [Op.iLike]: `%${q}%` } }, { description: { [Op.iLike]: `%${q}%` } }];
  if (category) where.category = category;
  if (city) where.city = city;
  if (minPrice || maxPrice) {
    where.price = {};
    if (minPrice) where.price[Op.gte] = minPrice;
    if (maxPrice) where.price[Op.lte] = maxPrice;
  }

  const { rows, count } = await Ad.findAndCountAll({
    where,
    include: [{ model: AdImage, as: 'images' }, { model: User, attributes: ['id', 'name', 'phone'] }],
    order: [['createdAt', 'DESC']],
    limit,
    offset,
  });

  res.json({ data: rows, pagination: { page, limit, total: count, pages: Math.ceil(count / limit) } });
};

exports.getAdById = async (req, res) => {
  const ad = await Ad.findByPk(req.params.id, {
    include: [{ model: AdImage, as: 'images' }, { model: User, attributes: ['id', 'name', 'phone', 'email', 'city'] }],
  });
  if (!ad || ad.status !== 'published') return res.status(404).json({ message: 'Ad not found' });

  const similar = await Ad.findAll({
    where: { id: { [Op.ne]: ad.id }, category: ad.category, status: 'published' },
    include: [{ model: AdImage, as: 'images' }],
    limit: 4,
  });

  res.json({ ad, similar });
};

exports.toggleFavorite = async (req, res) => {
  const { adId } = req.params;
  const found = await Favorite.findOne({ where: { userId: req.user.id, adId } });
  if (found) {
    await found.destroy();
    return res.json({ message: 'Removed from favorites' });
  }
  await Favorite.create({ userId: req.user.id, adId });
  return res.json({ message: 'Added to favorites' });
};

exports.favoriteAds = async (req, res) => {
  const ads = await Ad.findAll({
    include: [
      { model: AdImage, as: 'images' },
      { model: User, attributes: ['id', 'name'] },
      { association: 'likedByUsers', where: { id: req.user.id }, attributes: [] },
    ],
  });
  res.json(ads);
};

exports.reportAd = async (req, res) => {
  const { Complaint } = require('../models');
  const { reason } = req.body;
  await Complaint.create({ reason, userId: req.user.id, adId: req.params.adId });
  res.json({ message: 'Complaint submitted' });
};
