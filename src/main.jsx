import React from 'react';
import { createRoot } from 'react-dom/client';
import App from './App.jsx';
import './style.css';

const rootElement = document.getElementById('root');
if (!rootElement) throw new Error('Elemen root tidak ditemukan di index.html.');

createRoot(rootElement).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>,
);
