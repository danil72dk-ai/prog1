import { useState } from 'react';
import { useDispatch } from 'react-redux';
import { useLocation, useNavigate, useParams, Link } from 'react-router-dom';
import { api } from '../services/api';
import { setAuth } from '../slices/authSlice';

export default function AuthPage() {
  const { mode } = useParams();
  const location = useLocation();
  const isLogin = mode === 'login' || location.pathname === '/login';
  const [form, setForm] = useState({ name: '', email: '', password: '' });
  const [error, setError] = useState('');
  const dispatch = useDispatch();
  const nav = useNavigate();

  const submit = async (e) => {
    e.preventDefault();
    try {
      const { data } = await api.post(`/auth/${isLogin ? 'login' : 'register'}`, form);
      dispatch(setAuth(data));
      nav('/');
    } catch (e) {
      setError(e.response?.data?.message || 'Ошибка авторизации');
    }
  };

  return (
    <div className="container py-5" style={{ maxWidth: 500 }}>
      <h3>{isLogin ? 'Вход' : 'Регистрация'}</h3>
      {error && <div className="alert alert-danger">{error}</div>}
      <form onSubmit={submit} className="d-flex flex-column gap-2">
        {!isLogin && <input className="form-control" placeholder="Имя" onChange={(e) => setForm({ ...form, name: e.target.value })} required />}
        <input className="form-control" type="email" placeholder="Email" onChange={(e) => setForm({ ...form, email: e.target.value })} required />
        <input className="form-control" type="password" placeholder="Пароль" onChange={(e) => setForm({ ...form, password: e.target.value })} required />
        <button className="btn btn-primary">{isLogin ? 'Войти' : 'Создать аккаунт'}</button>
      </form>
      <div className="mt-2">{isLogin ? <Link to="/register">Нет аккаунта?</Link> : <Link to="/login">Уже есть аккаунт?</Link>}</div>
    </div>
  );
}
