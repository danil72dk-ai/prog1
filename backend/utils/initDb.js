require('dotenv').config();
const sequelize = require('../config/db');
const { User } = require('../models');
const bcrypt = require('bcryptjs');

(async () => {
  try {
    await sequelize.sync({ alter: true });
    const email = process.env.ADMIN_EMAIL || 'admin@example.com';
    const exists = await User.findOne({ where: { email } });
    if (!exists) {
      const passwordHash = await bcrypt.hash(process.env.ADMIN_PASSWORD || 'admin12345', 10);
      await User.create({ name: 'Administrator', email, passwordHash, isAdmin: true });
      console.log('Admin created');
    }
    console.log('DB initialized');
    process.exit(0);
  } catch (e) {
    console.error(e);
    process.exit(1);
  }
})();
