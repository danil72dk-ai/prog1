import { useEffect, useState } from 'react';
import { useSelector } from 'react-redux';
import { api, withAuth } from '../services/api';

export default function AdminPage() {
  const token = useSelector((s) => s.auth.accessToken);
  const [users, setUsers] = useState([]);
  const [ads, setAds] = useState([]);
  const [complaints, setComplaints] = useState([]);

  const load = async () => {
    const [u, a, c] = await Promise.all([
      api.get('/admin/users', withAuth(token)),
      api.get('/admin/ads/pending', withAuth(token)),
      api.get('/admin/complaints', withAuth(token)),
    ]);
    setUsers(u.data); setAds(a.data); setComplaints(c.data);
  };

  useEffect(() => { if (token) load(); }, [token]);

  return <div className="container py-4"><h3>Админ панель</h3>
    <h5>Пользователи</h5>{users.map((u) => <div key={u.id}>{u.email} ({u.isBlocked ? 'blocked' : 'active'})</div>)}
    <h5 className="mt-3">Модерация объявлений</h5>{ads.map((a) => <div key={a.id} className="d-flex gap-2 align-items-center"><span>{a.title}</span><button className="btn btn-sm btn-success" onClick={() => api.patch(`/admin/ads/${a.id}/moderate`, { action: 'approve' }, withAuth(token)).then(load)}>Approve</button><button className="btn btn-sm btn-danger" onClick={() => api.patch(`/admin/ads/${a.id}/moderate`, { action: 'reject' }, withAuth(token)).then(load)}>Reject</button></div>)}
    <h5 className="mt-3">Жалобы</h5>{complaints.map((c) => <div key={c.id}>{c.reason} (ad #{c.adId})</div>)}
  </div>;
}
