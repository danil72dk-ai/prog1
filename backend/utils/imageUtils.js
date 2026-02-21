const sharp = require('sharp');
const fs = require('fs');
const path = require('path');

const uploadDir = path.join(__dirname, '..', 'uploads');
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

exports.processImages = async (files = []) => {
  const results = [];
  for (const file of files) {
    const base = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
    const imgName = `${base}.webp`;
    const thumbName = `${base}-thumb.webp`;
    const imagePath = path.join(uploadDir, imgName);
    const thumbPath = path.join(uploadDir, thumbName);

    await sharp(file.buffer).resize(1280, 960, { fit: 'inside' }).webp({ quality: 82 }).toFile(imagePath);
    await sharp(file.buffer).resize(420, 320, { fit: 'cover' }).webp({ quality: 75 }).toFile(thumbPath);

    results.push({ imageUrl: `/uploads/${imgName}`, thumbnailUrl: `/uploads/${thumbName}` });
  }
  return results;
};
