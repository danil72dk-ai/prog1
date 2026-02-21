const { User, Ad, Complaint, AdImage } = require('../models');

exports.users = async (req, res) => {
  const users = await User.findAll({ attributes: { exclude: ['passwordHash', 'refreshToken'] }, order: [['createdAt', 'DESC']] });
  res.json(users);
};

exports.toggleBlockUser = async (req, res) => {
  const user = await User.findByPk(req.params.userId);
  if (!user) return res.status(404).json({ message: 'User not found' });
  user.isBlocked = !user.isBlocked;
  await user.save();
  res.json({ message: `User ${user.isBlocked ? 'blocked' : 'unblocked'}` });
};

exports.pendingAds = async (req, res) => {
  const ads = await Ad.findAll({ where: { status: 'pending' }, include: [{ model: AdImage, as: 'images' }, { model: User, attributes: ['id', 'name', 'email'] }] });
  res.json(ads);
};

exports.moderateAd = async (req, res) => {
  const ad = await Ad.findByPk(req.params.adId);
  if (!ad) return res.status(404).json({ message: 'Ad not found' });
  ad.status = req.body.action === 'approve' ? 'published' : 'rejected';
  await ad.save();
  res.json({ message: `Ad ${ad.status}` });
};

exports.complaints = async (req, res) => {
  const complaints = await Complaint.findAll({ include: [{ model: User, attributes: ['id', 'name'] }, { model: Ad, attributes: ['id', 'title'] }], order: [['createdAt', 'DESC']] });
  res.json(complaints);
};
