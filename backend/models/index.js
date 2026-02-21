const User = require('./User');
const Ad = require('./Ad');
const AdImage = require('./AdImage');
const Favorite = require('./Favorite');
const Conversation = require('./Conversation');
const Message = require('./Message');
const Complaint = require('./Complaint');

User.hasMany(Ad, { foreignKey: 'userId' });
Ad.belongsTo(User, { foreignKey: 'userId' });

Ad.hasMany(AdImage, { foreignKey: 'adId', as: 'images' });
AdImage.belongsTo(Ad, { foreignKey: 'adId' });

User.belongsToMany(Ad, { through: Favorite, as: 'favoriteAds', foreignKey: 'userId' });
Ad.belongsToMany(User, { through: Favorite, as: 'likedByUsers', foreignKey: 'adId' });

Conversation.belongsTo(Ad, { foreignKey: 'adId' });
Conversation.belongsTo(User, { as: 'buyer', foreignKey: 'buyerId' });
Conversation.belongsTo(User, { as: 'seller', foreignKey: 'sellerId' });

Conversation.hasMany(Message, { foreignKey: 'conversationId', as: 'messages' });
Message.belongsTo(Conversation, { foreignKey: 'conversationId' });
Message.belongsTo(User, { as: 'sender', foreignKey: 'senderId' });

Complaint.belongsTo(User, { foreignKey: 'userId' });
Complaint.belongsTo(Ad, { foreignKey: 'adId' });

module.exports = { User, Ad, AdImage, Favorite, Conversation, Message, Complaint };
