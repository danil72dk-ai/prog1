const { DataTypes } = require('sequelize');
const sequelize = require('../config/db');

const AdImage = sequelize.define('AdImage', {
  id: { type: DataTypes.INTEGER, autoIncrement: true, primaryKey: true },
  imageUrl: { type: DataTypes.STRING, allowNull: false },
  thumbnailUrl: { type: DataTypes.STRING, allowNull: false },
}, { tableName: 'ad_images' });

module.exports = AdImage;
