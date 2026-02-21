import { useState } from 'react';
import { useSelector } from 'react-redux';
import { api, withAuth } from '../services/api';

export default function CreateAdPage() {
  const token = useSelector((s) => s.auth.accessToken);
  const [form, setForm] = useState({ title: '', description: '', price: '', category: 'Транспорт', city: '' });
  const [images, setImages] = useState([]);
  const [message, setMessage] = useState('');

  const submit = async (e) => {
    e.preventDefault();
    const fd = new FormData();
    Object.entries(form).forEach(([k, v]) => fd.append(k, v));
    [...images].forEach((f) => fd.append('images', f));
    const { data } = await api.post('/ads', fd, withAuth(token));
    setMessage(`Объявление #${data.id} отправлено на модерацию`);
  };

  if (!token) return <div className="container py-4">Войдите для создания объявления</div>;

  return (
    <div className="container py-4" style={{ maxWidth: 700 }}>
      <h3>Новое объявление</h3>
      {message && <div className="alert alert-success">{message}</div>}
      <form onSubmit={submit} className="d-grid gap-2">
        <input className="form-control" placeholder="Заголовок" onChange={(e) => setForm({ ...form, title: e.target.value })} required />
        <textarea className="form-control" placeholder="Описание" rows="4" onChange={(e) => setForm({ ...form, description: e.target.value })} required />
        <input type="number" className="form-control" placeholder="Цена" onChange={(e) => setForm({ ...form, price: e.target.value })} required />
        <select className="form-select" onChange={(e) => setForm({ ...form, category: e.target.value })}>
          <option>Транспорт</option><option>Недвижимость</option><option>Электроника</option><option>Услуги</option>
        </select>
        <input className="form-control" placeholder="Город" onChange={(e) => setForm({ ...form, city: e.target.value })} required />
        <input className="form-control" type="file" multiple accept="image/*" onChange={(e) => setImages(e.target.files)} />
        <button className="btn btn-primary">Опубликовать</button>
      </form>
    </div>
  );
}
