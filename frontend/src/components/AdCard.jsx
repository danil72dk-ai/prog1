import { Link } from 'react-router-dom';

export default function AdCard({ ad }) {
  const thumb = ad.images?.[0]?.thumbnailUrl ? `${import.meta.env.VITE_API_STATIC || 'http://localhost:5000'}${ad.images[0].thumbnailUrl}` : 'https://placehold.co/420x320';
  return (
    <div className="card h-100 shadow-sm">
      <img src={thumb} className="card-img-top object-fit-cover" style={{ height: 180 }} />
      <div className="card-body">
        <Link to={`/ads/${ad.id}`} className="text-decoration-none"><h6>{ad.title}</h6></Link>
        <p className="text-warning fw-bold mb-1">{Number(ad.price).toLocaleString()} ₽</p>
        <small className="text-muted">{ad.city}</small>
      </div>
    </div>
  );
}
