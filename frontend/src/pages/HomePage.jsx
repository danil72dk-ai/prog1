import { useEffect, useState } from 'react';
import { api } from '../services/api';
import AdCard from '../components/AdCard';

export default function HomePage() {
  const [ads, setAds] = useState([]);
  const [filters, setFilters] = useState({ q: '', category: '', city: '', minPrice: '', maxPrice: '', page: 1 });
  const [pages, setPages] = useState(1);

  const load = async () => {
    const { data } = await api.get('/ads', { params: filters });
    setAds(data.data);
    setPages(data.pagination.pages || 1);
  };

  useEffect(() => { load(); }, [filters.page]);

  return (
    <div className="container py-4">
      <div className="p-4 mb-4 bg-light rounded">
        <h2>Найдите всё, что нужно</h2>
        <div className="row g-2">
          <div className="col-md-4"><input className="form-control" placeholder="Поиск" onChange={(e) => setFilters({ ...filters, q: e.target.value })} /></div>
          <div className="col-md-2"><input className="form-control" placeholder="Категория" onChange={(e) => setFilters({ ...filters, category: e.target.value })} /></div>
          <div className="col-md-2"><input className="form-control" placeholder="Город" onChange={(e) => setFilters({ ...filters, city: e.target.value })} /></div>
          <div className="col-md-2"><input type="number" className="form-control" placeholder="Цена от" onChange={(e) => setFilters({ ...filters, minPrice: e.target.value })} /></div>
          <div className="col-md-2"><button className="btn btn-primary w-100" onClick={() => { setFilters({ ...filters, page: 1 }); load(); }}>Искать</button></div>
        </div>
      </div>

      <div className="row g-3">
        {ads.map((ad) => <div className="col-12 col-sm-6 col-lg-3" key={ad.id}><AdCard ad={ad} /></div>)}
      </div>
      <div className="mt-3 d-flex gap-2">
        <button className="btn btn-outline-secondary" disabled={filters.page <= 1} onClick={() => setFilters({ ...filters, page: filters.page - 1 })}>Назад</button>
        <span className="align-self-center">Страница {filters.page} / {pages}</span>
        <button className="btn btn-outline-secondary" disabled={filters.page >= pages} onClick={() => setFilters({ ...filters, page: filters.page + 1 })}>Вперед</button>
      </div>
    </div>
  );
}
