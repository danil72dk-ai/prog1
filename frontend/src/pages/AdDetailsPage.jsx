import { useEffect, useState } from 'react';
import { useParams } from 'react-router-dom';
import { useSelector } from 'react-redux';
import { api, withAuth } from '../services/api';
import AdCard from '../components/AdCard';

export default function AdDetailsPage() {
  const { id } = useParams();
  const token = useSelector((s) => s.auth.accessToken);
  const [payload, setPayload] = useState(null);

  useEffect(() => { api.get(`/ads/${id}`).then((res) => setPayload(res.data)); }, [id]);
  if (!payload) return <div className="container py-4">Загрузка...</div>;
  const { ad, similar } = payload;

  const addFav = async () => { if (token) await api.post(`/ads/${id}/favorite`, {}, withAuth(token)); };
  const startChat = async () => { if (token) await api.post('/chat/conversation', { adId: ad.id }, withAuth(token)); };

  return (
    <div className="container py-4">
      <h2>{ad.title}</h2>
      <div className="row">
        <div className="col-md-8">
          <div className="d-flex flex-wrap gap-2">
            {ad.images.map((img) => <img key={img.id} src={`http://localhost:5000${img.imageUrl}`} style={{ width: 220, borderRadius: 8 }} />)}
          </div>
          <p className="mt-3">{ad.description}</p>
        </div>
        <div className="col-md-4">
          <h3 className="text-warning">{Number(ad.price).toLocaleString()} ₽</h3>
          <p>{ad.city}</p>
          <p>Продавец: {ad.User.name}, {ad.User.phone}</p>
          <button className="btn btn-outline-primary w-100 mb-2" onClick={addFav}>В избранное</button>
          <button className="btn btn-primary w-100" onClick={startChat}>Написать продавцу</button>
        </div>
      </div>
      <h5 className="mt-4">Похожие объявления</h5>
      <div className="row g-3">{similar.map((a) => <div className="col-md-3" key={a.id}><AdCard ad={a} /></div>)}</div>
    </div>
  );
}
