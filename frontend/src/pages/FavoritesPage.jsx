import { useEffect, useState } from 'react';
import { useSelector } from 'react-redux';
import { api, withAuth } from '../services/api';
import AdCard from '../components/AdCard';

export default function FavoritesPage() {
  const token = useSelector((s) => s.auth.accessToken);
  const [ads, setAds] = useState([]);
  useEffect(() => {
    if (token) api.get('/ads/favorites/list', withAuth(token)).then((res) => setAds(res.data));
  }, [token]);
  return <div className="container py-4"><h3>Избранное</h3><div className="row g-3">{ads.map((ad) => <div className="col-md-3" key={ad.id}><AdCard ad={ad} /></div>)}</div></div>;
}
