import { useEffect, useState } from 'react';
import { useSelector } from 'react-redux';
import { api, withAuth } from '../services/api';
import AdCard from '../components/AdCard';

export default function ProfilePage() {
  const { user, accessToken } = useSelector((s) => s.auth);
  const [ads, setAds] = useState([]);
  useEffect(() => {
    if (accessToken) api.get('/users/my-ads', withAuth(accessToken)).then((res) => setAds(res.data));
  }, [accessToken]);

  if (!user) return <div className="container py-4">Нужно войти</div>;
  return (
    <div className="container py-4">
      <h3>Профиль</h3>
      <p>{user.name} · {user.email}</p>
      <h5>Мои объявления</h5>
      <div className="row g-3">{ads.map((ad) => <div className="col-md-3" key={ad.id}><AdCard ad={ad} /></div>)}</div>
    </div>
  );
}
