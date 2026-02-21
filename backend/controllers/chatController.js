const { Conversation, Message, Ad, User } = require('../models');

exports.getOrCreateConversation = async (req, res) => {
  const ad = await Ad.findByPk(req.body.adId);
  if (!ad) return res.status(404).json({ message: 'Ad not found' });
  if (ad.userId === req.user.id) return res.status(400).json({ message: 'Cannot chat with yourself' });

  let convo = await Conversation.findOne({ where: { adId: ad.id, buyerId: req.user.id, sellerId: ad.userId } });
  if (!convo) convo = await Conversation.create({ adId: ad.id, buyerId: req.user.id, sellerId: ad.userId });
  res.json(convo);
};

exports.myConversations = async (req, res) => {
  const { Op } = require('sequelize');
  const conversations = await Conversation.findAll({
    where: { [Op.or]: [{ buyerId: req.user.id }, { sellerId: req.user.id }] },
    include: [
      { model: Ad, attributes: ['id', 'title'] },
      { model: User, as: 'buyer', attributes: ['id', 'name'] },
      { model: User, as: 'seller', attributes: ['id', 'name'] },
      { model: Message, as: 'messages', limit: 1, order: [['createdAt', 'DESC']] },
    ],
    order: [['updatedAt', 'DESC']],
  });
  res.json(conversations);
};

exports.getMessages = async (req, res) => {
  const convo = await Conversation.findByPk(req.params.id);
  if (!convo || (convo.buyerId !== req.user.id && convo.sellerId !== req.user.id)) {
    return res.status(403).json({ message: 'Access denied' });
  }
  const messages = await Message.findAll({ where: { conversationId: convo.id }, include: [{ model: User, as: 'sender', attributes: ['id', 'name'] }] });
  res.json(messages);
};

exports.sendMessage = async (req, res) => {
  const convo = await Conversation.findByPk(req.params.id);
  if (!convo || (convo.buyerId !== req.user.id && convo.sellerId !== req.user.id)) {
    return res.status(403).json({ message: 'Access denied' });
  }
  const msg = await Message.create({ conversationId: convo.id, senderId: req.user.id, text: req.body.text });
  res.status(201).json(msg);
};
