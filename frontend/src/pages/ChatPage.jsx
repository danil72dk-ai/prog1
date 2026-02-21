import { useEffect, useState } from 'react';
import { io } from 'socket.io-client';
import { useSelector } from 'react-redux';
import { api, withAuth } from '../services/api';

export default function ChatPage() {
  const token = useSelector((s) => s.auth.accessToken);
  const [conversations, setConversations] = useState([]);
  const [active, setActive] = useState(null);
  const [messages, setMessages] = useState([]);
  const [text, setText] = useState('');

  useEffect(() => { if (token) api.get('/chat/conversation', withAuth(token)).then((res) => setConversations(res.data)); }, [token]);
  useEffect(() => {
    if (!token || !active) return;
    api.get(`/chat/conversation/${active}/messages`, withAuth(token)).then((res) => setMessages(res.data));
    const socket = io('http://localhost:5000', { auth: { token } });
    socket.emit('join_conversation', active);
    socket.on('new_message', (msg) => setMessages((prev) => [...prev, msg]));
    return () => socket.disconnect();
  }, [token, active]);

  const send = async () => {
    await api.post(`/chat/conversation/${active}/messages`, { text }, withAuth(token));
    setText('');
  };

  return (
    <div className="container py-4">
      <h3>Сообщения</h3>
      <div className="row">
        <div className="col-md-4">{conversations.map((c) => <button key={c.id} className="list-group-item list-group-item-action d-block w-100" onClick={() => setActive(c.id)}>{c.Ad.title}</button>)}</div>
        <div className="col-md-8">
          <div className="border p-2" style={{ minHeight: 300 }}>{messages.map((m) => <div key={m.id}>{m.text}</div>)}</div>
          {active && <div className="d-flex gap-2 mt-2"><input className="form-control" value={text} onChange={(e) => setText(e.target.value)} /><button className="btn btn-primary" onClick={send}>Отправить</button></div>}
        </div>
      </div>
    </div>
  );
}
