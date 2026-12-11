# Arabia Quest — React + Vite + Supabase

## Jalankan
1. Install Node.js LTS.
2. Extract ZIP dan buka folder `arabiaquest_release`.
3. Jalankan `npm install`.
4. Salin `.env.example` menjadi `.env.local`, isi URL dan anon key Supabase.
5. Jalankan `npm run dev`; untuk produksi `npm run build`.

Tanpa konfigurasi Supabase, website berjalan dalam mode demo lokal. Login Google, cloud progress, join code, role, dan dashboard guru membutuhkan Supabase.

## Supabase
1. Buat project Supabase.
2. Jalankan `supabase/migrations/001_initial.sql` di SQL Editor.
3. Aktifkan Google provider di Authentication > Providers.
4. Konfigurasikan OAuth Client ID/Secret dari Google Cloud Console.
5. Atur Site URL dan Redirect URLs untuk localhost dan URL Vercel.
6. Login pertama dengan akun pemilik, lalu jadikan admin melalui SQL yang dijelaskan pada migration.
7. Jangan pernah memasukkan service_role key ke frontend.

## GitHub + Vercel
1. Buat repository GitHub dan upload seluruh isi folder ini.
2. Import repository di Vercel (preset Vite, build `npm run build`, output `dist`).
3. Tambahkan `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY` di Vercel Environment Variables.
4. Deploy, lalu masukkan domain Vercel di Supabase Auth URL Configuration.

## Batasan yang harus diketahui
Ini adalah fondasi aplikasi dan demo fungsional dengan satu pelajaran contoh Qira'ah kelas 7. Bukan klaim bahwa 3.150 soal, semua materi kelas 7–12, rekaman MP3 manusia, aset 3D final, dashboard analitik penuh, dan seluruh fitur produksi sudah selesai. Materi contoh berstatus draf dan harus diverifikasi terhadap dokumen CP resmi serta guru.
