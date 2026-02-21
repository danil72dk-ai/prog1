import { createSlice } from '@reduxjs/toolkit';

const initial = {
  user: JSON.parse(localStorage.getItem('user') || 'null'),
  accessToken: localStorage.getItem('accessToken'),
  refreshToken: localStorage.getItem('refreshToken'),
};

const slice = createSlice({
  name: 'auth',
  initialState: initial,
  reducers: {
    setAuth(state, action) {
      Object.assign(state, action.payload);
      localStorage.setItem('user', JSON.stringify(action.payload.user));
      localStorage.setItem('accessToken', action.payload.accessToken);
      localStorage.setItem('refreshToken', action.payload.refreshToken);
    },
    clearAuth(state) {
      state.user = null;
      state.accessToken = null;
      state.refreshToken = null;
      localStorage.clear();
    },
  },
});

export const { setAuth, clearAuth } = slice.actions;
export default slice.reducer;
