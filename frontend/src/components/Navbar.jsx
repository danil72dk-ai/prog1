import { Link, useNavigate } from 'react-router-dom';
import { useDispatch, useSelector } from 'react-redux';
import { clearAuth } from '../slices/authSlice';

export default function Navbar() {
  const { user } = useSelector((s) => s.auth);
  const dispatch = useDispatch();
  const nav = useNavigate();

  return (
    <nav className="navbar navbar-expand-lg navbar-dark bg-primary">
      <div className="container">
        <Link className="navbar-brand fw-bold" to="/">ClassifyHub</Link>
        <div className="navbar-nav ms-auto gap-2">
          <Link className="nav-link" to="/create-ad">Подать объявление</Link>
          {user && <Link className="nav-link" to="/favorites">Избранное</Link>}
          {user && <Link className="nav-link" to="/chat">Чаты</Link>}
          {user?.isAdmin && <Link className="nav-link" to="/admin">Админ</Link>}
          {user ? (
            <>
              <Link className="nav-link" to="/profile">{user.name}</Link>
              <button className="btn btn-sm btn-warning" onClick={() => { dispatch(clearAuth()); nav('/'); }}>Выход</button>
            </>
          ) : (
            <>
              <Link className="nav-link" to="/login">Вход</Link>
              <Link className="btn btn-sm btn-warning" to="/register">Регистрация</Link>
            </>
          )}
        </div>
      </div>
    </nav>
  );
}
