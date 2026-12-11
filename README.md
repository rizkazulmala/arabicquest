# Arabia Quest — Learn. Explore. Master.

Arabia Quest adalah prototype platform pembelajaran Bahasa Arab berbasis petualangan akademik untuk jenjang kelas 7–12. Proyek menggunakan React, Vite, Supabase (opsional), dan React Three Fiber untuk peta 3D.

> **Status konten:** aplikasi memiliki tujuh dunia pada peta, tetapi materi yang benar-benar dapat dimainkan saat ini baru prototype kelas 7 untuk Qira'ah dan Istima' (masing-masing tiga misi). Kitabah, Kalam, Nahwu, Sharaf, Mufradat, serta materi kelas 8–12 masih berupa rancangan/placeholder. Semua materi prototype berstatus draf sampai diperiksa dan diterbitkan oleh guru. Jangan mengklaim materi sudah tervalidasi terhadap CP resmi sebelum dokumen kurikulum yang berlaku diperiksa.

## 1. Struktur proyek

```text
arabicquest/
├── src/
│   ├── App.jsx
│   ├── main.jsx
│   ├── style.css
│   ├── content.js
│   └── supabase.js
├── supabase/
│   ├── functions/
│   │   └── delete-account/
│   │       └── index.ts
│   └── migrations/
│       └── 001_initial.sql
├── .env.example
├── .gitignore
├── index.html
├── package.json
├── README.md
└── vercel.json
```

`content.js` menggabungkan metadata tujuh dunia, tema kelas, catatan kurikulum, dan materi prototype. `App.jsx` memuat antarmuka aplikasi dan peta 3D. `supabase.js` hanya membaca URL proyek dan anon/publishable key dari environment variable.

## 2. Fitur yang tersedia

### Siswa
- Dashboard dan navigasi: Beranda, Jelajah Dunia, Misi Saya, Koleksi Kosakata, Pencapaian, Progres Belajar, Review Zone, Profil, dan Privasi.
- Pemilih kelas 7–12. Pemilih kelas tidak berarti seluruh materi tiap kelas sudah tersedia.
- Peta 2D dan peta 3D untuk tujuh dunia pembelajaran.
- Prototype Qira'ah kelas 7: tiga misi dengan sepuluh soal per misi.
- Prototype Istima' kelas 7: tiga misi dengan sepuluh soal per misi; audio manusia perlu diunggah dan disetujui guru. TTS diberi label sebagai audio cadangan.
- XP, koin, bintang, progres, streak, placement check awal, kosakata tersimpan, dan Review Zone.
- Mode demo lokal tetap dapat dicoba tanpa menghubungkan Supabase.

### Teacher Center
- Membuat kelas dan kode gabung.
- Melihat anggota dan hasil siswa pada kelas yang dimiliki.
- Meninjau, mengedit, dan menerbitkan materi prototype.
- Mengunggah serta menyetujui audio Istima'.
- Menugaskan misi dan mengekspor rekap CSV.
- Role guru/admin tidak dapat dipilih sendiri saat pendaftaran; role harus diberikan oleh administrator proyek.

### Keamanan
- Google OAuth melalui Supabase.
- Row Level Security pada tabel utama.
- Siswa bergabung kelas melalui RPC `join_class_by_code`.
- Skor dan XP akun terhubung dihitung server-side melalui RPC `submit_mission_attempt`.
- Bucket audio privat; siswa hanya dapat membaca audio yang telah disetujui.
- Edge Function penghapusan akun tidak menyimpan service-role key di frontend.

## 3. Menjalankan di komputer

Gunakan Node.js 20 atau lebih baru.

```bash
npm install
npm run dev
```

Buka alamat lokal yang ditampilkan Vite (biasanya `http://localhost:5173`). Untuk menguji build produksi:

```bash
npm run build
npm run preview
```

## 4. Deploy ke GitHub dan Vercel

1. Ekstrak ZIP.
2. Buat repository GitHub.
3. Unggah folder `arabicquest` beserta seluruh isinya ke repository.
4. Di Vercel, import repository tersebut.
5. Jika folder `arabicquest` berada di dalam root repository, atur **Root Directory** menjadi `arabicquest`. Jika isi folder `arabicquest` diunggah langsung ke root repository, gunakan `./`.
6. Build command: `npm run build`.
7. Output directory: `dist`.
8. Deploy. Vercel akan memberikan URL `*.vercel.app` jika build berhasil.

## 5. Menghubungkan Supabase (opsional)

Aplikasi dapat dicoba dalam mode demo tanpa Supabase. Untuk login Google dan penyimpanan cloud:

1. Buat proyek di [Supabase](https://supabase.com).
2. Buka **Project Settings → API**. Salin Project URL dan anon/publishable key.
3. Salin `.env.example` menjadi `.env` untuk lokal, lalu isi:

```env
VITE_SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
```

4. Buka **SQL Editor** Supabase dan jalankan seluruh isi `supabase/migrations/001_initial.sql` satu kali pada proyek Supabase baru.
5. Jangan menjalankan SQL gabungan ini pada database yang sudah berisi tabel/policy dari migrasi lama tanpa meninjau dan menyesuaikan terlebih dahulu.
6. Untuk Vercel, tambahkan environment variables `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY` pada **Project Settings → Environment Variables**, kemudian redeploy.
7. Konfigurasikan Google OAuth pada Supabase **Authentication → Providers → Google** dan atur Site URL serta Redirect URLs sesuai domain Vercel dan localhost.

> Jangan pernah memasukkan `service_role` key ke variabel `VITE_*`, source code, GitHub, atau browser. Hanya anon/publishable key yang boleh digunakan di frontend.

### Memberikan role guru

Role guru hanya diberikan oleh admin melalui SQL Editor Supabase setelah memverifikasi email akun:

```sql
update public.profiles
set role = 'teacher'
where email = 'email-guru@example.com';
```

Jangan memberi role admin kepada akun yang tidak berwenang.

### Deploy Edge Function penghapusan akun

Dari lingkungan yang memiliki Supabase CLI:

```bash
supabase functions deploy delete-account
```

Atur secrets `SUPABASE_URL` dan `SUPABASE_SERVICE_ROLE_KEY` pada konfigurasi Edge Function Supabase. Service-role key hanya digunakan di sisi server.

## 6. Batasan sebelum rilis publik

1. Materi kelas 8–12 belum disusun dan diverifikasi.
2. Lima dunia selain Qira'ah dan Istima' belum memiliki rangkaian materi playable.
3. Rekaman audio manusia belum disertakan; guru harus menyediakan rekaman yang sah, jelas, dan sesuai materi.
4. Final Challenge lintas-maharah dan asesmen produktif Kalam/Kitabah belum dibangun sebagai paket penuh.
5. Dokumen CP resmi/modul ajar belum disediakan untuk validasi kurikulum.
6. Kebijakan privasi masih berupa draf dan perlu dilengkapi identitas pengelola, kontak privasi, masa retensi, serta tinjauan hukum.
7. Belum ada audit keamanan independen, uji beban, atau uji aksesibilitas formal.

Sebelum dipakai oleh pengguna sungguhan, lakukan uji build, uji login, uji role siswa/guru, uji RLS, uji penyimpanan, dan uji seluruh alur misi.
