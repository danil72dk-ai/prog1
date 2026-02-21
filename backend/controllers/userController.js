const bcrypt = require('bcryptjs');
const { validationResult } = require('express-validator');
const { Ad, AdImage } = require('../models');

exports.updateProfile = async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) return res.status(400).json({ errors: errors.array() });

  const { name, city, phone } = req.body;
  await req.user.update({ name, city, phone });
  res.json({ message: 'Profile updated' });
};

exports.changePassword = async (req, res) => {
  const { oldPassword, newPassword } = req.body;
  const ok = await bcrypt.compare(oldPassword, req.user.passwordHash);
  if (!ok) return res.status(400).json({ message: 'Old password is invalid' });
  req.user.passwordHash = await bcrypt.hash(newPassword, 10);
  await req.user.save();
  res.json({ message: 'Password changed' });
};

exports.myAds = async (req, res) => {
  const ads = await Ad.findAll({ where: { userId: req.user.id }, include: [{ model: AdImage, as: 'images' }], order: [['createdAt', 'DESC']] });
  res.json(ads);
};
