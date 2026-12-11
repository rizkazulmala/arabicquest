-- Arabia Quest: consolidated initial database setup.
-- Jalankan SATU KALI pada proyek Supabase BARU melalui SQL Editor.
-- Isi file ini menggabungkan schema, RLS, fungsi, data prototype, dan avatar.
-- Sebelum rilis publik, audit kembali kebijakan akses dengan akun siswa/guru terpisah.


-- ============================================================
-- Section 1 — schema, base RLS policies and profile trigger
-- ============================================================
-- Arabia Quest initial schema. Apply in Supabase SQL Editor.
-- IMPORTANT: validate policies with separate student and teacher test accounts before public launch.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  nickname text not null default 'Petualang',
  role text not null default 'student' check (role in ('student','teacher','admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  join_code text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.class_members (
  class_id uuid not null references public.classes(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (class_id, student_id)
);

create table if not exists public.missions (
  id text primary key,
  world_id text not null,
  grade smallint not null check (grade between 7 and 12),
  semester smallint not null check (semester in (1,2)),
  mission_number smallint not null check (mission_number between 1 and 6),
  title text not null,
  content jsonb not null default '{}'::jsonb,
  publication_status text not null default 'draft' check (publication_status in ('draft','in_review','published','rejected')),
  reviewed_by uuid references public.profiles(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.mission_attempts (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  mission_id text not null references public.missions(id),
  score numeric(5,2) not null check (score between 0 and 100),
  xp_earned integer not null default 0,
  answers jsonb not null default '{}'::jsonb,
  completed_at timestamptz not null default now()
);

create table if not exists public.student_progress (
  student_id uuid not null references public.profiles(id) on delete cascade,
  world_id text not null,
  grade smallint not null check (grade between 7 and 12),
  xp integer not null default 0,
  coins integer not null default 0,
  stars integer not null default 0,
  unlocked_mission smallint not null default 1,
  updated_at timestamptz not null default now(),
  primary key (student_id, world_id, grade)
);

create table if not exists public.review_items (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  mission_id text references public.missions(id) on delete set null,
  item_key text not null,
  item_content jsonb not null default '{}'::jsonb,
  review_count integer not null default 0,
  last_seen_at timestamptz not null default now(),
  unique (student_id, item_key)
);

create table if not exists public.vocabulary (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  arabic text not null,
  meaning text not null,
  source_mission_id text references public.missions(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (student_id, arabic)
);

create table if not exists public.teacher_assignments (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  mission_id text not null references public.missions(id),
  due_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.audio_assets (
  id uuid primary key default gen_random_uuid(),
  mission_id text not null references public.missions(id) on delete cascade,
  storage_path text not null,
  transcript text,
  audio_kind text not null default 'human' check (audio_kind in ('human','tts_fallback')),
  uploaded_by uuid not null references public.profiles(id),
  approved boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.class_members enable row level security;
alter table public.missions enable row level security;
alter table public.mission_attempts enable row level security;
alter table public.student_progress enable row level security;
alter table public.review_items enable row level security;
alter table public.vocabulary enable row level security;
alter table public.teacher_assignments enable row level security;
alter table public.audio_assets enable row level security;

-- Profiles: user sees/updates own profile; role cannot be changed by user.
create policy "profile read own" on public.profiles for select using (auth.uid() = id);
create policy "profile insert own as student" on public.profiles for insert
  with check (auth.uid() = id and role = 'student');
create policy "profile update own" on public.profiles for update
  using (auth.uid() = id) with check (auth.uid() = id);

-- Prevent users from changing their own role through the client.
create or replace function public.prevent_self_role_change()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() = old.id and new.role <> old.role then
    raise exception 'Role changes must be performed by an administrator';
  end if;
  return new;
end;
$$;

drop trigger if exists prevent_profile_role_change on public.profiles;
create trigger prevent_profile_role_change before update on public.profiles
for each row execute procedure public.prevent_self_role_change();

-- Classes: teachers only manage their own classes.
create policy "teacher reads own classes" on public.classes for select
  using (teacher_id = auth.uid());
create policy "teacher creates own classes" on public.classes for insert
  with check (teacher_id = auth.uid() and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')));
create policy "teacher updates own classes" on public.classes for update
  using (teacher_id = auth.uid()) with check (teacher_id = auth.uid());

-- Students can see their own membership; teachers can see membership for their classes.
create policy "member student or class teacher reads" on public.class_members for select
  using (student_id = auth.uid() or exists (
    select 1 from public.classes c where c.id = class_id and c.teacher_id = auth.uid()
  ));
create policy "student joins class" on public.class_members for insert
  with check (student_id = auth.uid() and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'student'));

-- Published content is readable to signed-in users. Content editing reserved to teacher/admin.
create policy "read published missions" on public.missions for select
  using (publication_status = 'published' or exists (
    select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')
  ));
create policy "teacher creates missions" on public.missions for insert
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')));
create policy "teacher updates missions" on public.missions for update
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')));

create policy "student reads own attempts" on public.mission_attempts for select using (student_id = auth.uid());
create policy "student inserts own attempts" on public.mission_attempts for insert with check (student_id = auth.uid());
create policy "student reads own progress" on public.student_progress for select using (student_id = auth.uid());
create policy "student updates own progress" on public.student_progress for all using (student_id = auth.uid()) with check (student_id = auth.uid());
create policy "student manages own review" on public.review_items for all using (student_id = auth.uid()) with check (student_id = auth.uid());
create policy "student manages own vocabulary" on public.vocabulary for all using (student_id = auth.uid()) with check (student_id = auth.uid());

create policy "teacher manages assignments for own classes" on public.teacher_assignments for all
  using (teacher_id = auth.uid() and exists (select 1 from public.classes c where c.id = class_id and c.teacher_id = auth.uid()))
  with check (teacher_id = auth.uid() and exists (select 1 from public.classes c where c.id = class_id and c.teacher_id = auth.uid()));

create policy "read approved audio" on public.audio_assets for select using (
  approved = true or uploaded_by = auth.uid()
);
create policy "teacher uploads audio" on public.audio_assets for insert with check (
  uploaded_by = auth.uid() and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin'))
);

-- Trigger: every newly authenticated account gets a student profile.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, nickname, role)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'full_name','Petualang'), 'student')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

-- NOTE: role elevation must be performed only by a trusted administrator through
-- Supabase SQL/dashboard or a protected server-side admin workflow. Never expose service_role.


-- ============================================================
-- Section 2 — secure class joining, teacher reporting and audio storage
-- ============================================================
-- Additional secure workflows for class joining and teacher-scoped reporting.

-- Students join using a code without gaining direct read access to all class records.
drop policy if exists "student joins class" on public.class_members;
create or replace function public.join_class_by_code(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_class public.classes%rowtype;
  v_role text;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  select role into v_role from public.profiles where id = auth.uid();
  if v_role <> 'student' then raise exception 'Only student accounts can join a class'; end if;
  select * into v_class from public.classes where upper(join_code) = upper(trim(p_code)) limit 1;
  if v_class.id is null then raise exception 'Class code not found'; end if;
  insert into public.class_members(class_id, student_id)
  values (v_class.id, auth.uid()) on conflict do nothing;
  return jsonb_build_object('class_id',v_class.id,'class_name',v_class.name);
end;
$$;
revoke all on function public.join_class_by_code(text) from public;
grant execute on function public.join_class_by_code(text) to authenticated;

-- Teacher can read profiles of students in their own classes only.
create policy "teacher reads own class student profiles" on public.profiles for select
using (exists (
  select 1 from public.class_members cm
  join public.classes c on c.id = cm.class_id
  where cm.student_id = profiles.id and c.teacher_id = auth.uid()
));

-- Teacher can inspect attempts made by students in classes they own.
create policy "teacher reads attempts in own classes" on public.mission_attempts for select
using (exists (
  select 1 from public.class_members cm
  join public.classes c on c.id = cm.class_id
  where cm.student_id = mission_attempts.student_id and c.teacher_id = auth.uid()
));

-- Teacher can inspect progress only for students in their own classes.
create policy "teacher reads progress in own classes" on public.student_progress for select
using (exists (
  select 1 from public.class_members cm
  join public.classes c on c.id = cm.class_id
  where cm.student_id = student_progress.student_id and c.teacher_id = auth.uid()
));

-- Teacher can see memberships in their own classes; student can see own membership.
-- Existing policy from migration 001 already enforces this.

-- Storage bucket for teacher-provided human audio. Private bucket; signed URLs are preferred.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('lesson-audio','lesson-audio',false,20971520,array['audio/mpeg','audio/mp3','audio/wav','audio/ogg','audio/mp4'])
on conflict (id) do nothing;

create policy "teachers upload lesson audio" on storage.objects for insert to authenticated
with check (
  bucket_id = 'lesson-audio'
  and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin'))
);
create policy "teachers update lesson audio" on storage.objects for update to authenticated
using (bucket_id = 'lesson-audio' and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')))
with check (bucket_id = 'lesson-audio' and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')));
create policy "approved audio readable by authenticated" on storage.objects for select to authenticated
using (bucket_id = 'lesson-audio' and exists (
  select 1 from public.audio_assets a
  where a.storage_path = name and a.approved = true
));

create policy "teachers review audio assets" on public.audio_assets for update
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')));
create policy "teachers read uploaded audio assets" on public.audio_assets for select
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role in ('teacher','admin')));


-- ============================================================
-- Section 3 — seed six grade-7 prototype missions
-- ============================================================
insert into public.missions (id, world_id, grade, semester, mission_number, title, content, publication_status)
values ('qiraah-g7-m1', 'qiraah', 7, 1, 1, 'Perpustakaan Sekolah', $aq${"id":"qiraah-g7-m1","world":"qiraah","grade":7,"semester":1,"number":1,"title":"Perpustakaan Sekolah","subtitle":"Membaca untuk menemukan informasi","status":"draft_unverified","duration":8,"story":{"title":"Perpustakaan Sekolah","ar":"الْمَكْتَبَةُ الْمَدْرَسِيَّةُ","text":"فِي مَدْرَسَتِي مَكْتَبَةٌ كَبِيرَةٌ. فِيهَا كُتُبٌ كَثِيرَةٌ. أَذْهَبُ إِلَيْهَا بَعْدَ الدَّرْسِ لِأَقْرَأَ وَأَتَعَلَّمَ.","translation":"Di sekolahku ada perpustakaan besar. Di dalamnya terdapat banyak buku. Aku pergi ke sana setelah pelajaran untuk membaca dan belajar.","vocab":[["الْمَكْتَبَةُ","perpustakaan"],["كَبِيرَةٌ","besar"],["كُتُبٌ","buku-buku"],["بَعْدَ","setelah"]]},"questions":[{"id":"q1","arabic":"أَيْنَ الْمَكْتَبَةُ؟","prompt":"Di mana perpustakaan itu?","options":[{"id":"0","arabic":"فِي الْمَدْرَسَةِ","label":"Di sekolah"},{"id":"1","arabic":"فِي السُّوقِ","label":"Di pasar"},{"id":"2","arabic":"فِي الْبَيْتِ","label":"Di rumah"}],"answer":"0","explanation":"Teks menyebutkan فِي مَدْرَسَتِي, artinya di sekolahku.","skill":"Pemahaman informasi"},{"id":"q2","arabic":"مَاذَا فِي الْمَكْتَبَةِ؟","prompt":"Apa yang ada di perpustakaan?","options":[{"id":"0","arabic":"طُلَّابٌ فَقَطْ","label":"Hanya siswa"},{"id":"1","arabic":"كُتُبٌ كَثِيرَةٌ","label":"Banyak buku"},{"id":"2","arabic":"مَلَاعِبُ","label":"Lapangan"}],"answer":"1","explanation":"Frasa كُتُبٌ كَثِيرَةٌ berarti banyak buku.","skill":"Pemahaman informasi"},{"id":"q3","arabic":"مَتَى يَذْهَبُ الْكَاتِبُ إِلَى الْمَكْتَبَةِ؟","prompt":"Kapan tokoh pergi ke perpustakaan?","options":[{"id":"0","arabic":"قَبْلَ الدَّرْسِ","label":"Sebelum pelajaran"},{"id":"1","arabic":"بَعْدَ الدَّرْسِ","label":"Setelah pelajaran"},{"id":"2","arabic":"لَيْلًا","label":"Malam hari"}],"answer":"1","explanation":"Teks menyebut بَعْدَ الدَّرْسِ, setelah pelajaran.","skill":"Pemahaman informasi"},{"id":"q4","arabic":"لِمَاذَا يَذْهَبُ إِلَى الْمَكْتَبَةِ؟","prompt":"Mengapa ia pergi ke perpustakaan?","options":[{"id":"0","arabic":"لِيَأْكُلَ","label":"Untuk makan"},{"id":"1","arabic":"لِيَلْعَبَ","label":"Untuk bermain"},{"id":"2","arabic":"لِيَقْرَأَ وَيَتَعَلَّمَ","label":"Untuk membaca dan belajar"}],"answer":"2","explanation":"Tujuan disebutkan pada لِأَقْرَأَ وَأَتَعَلَّمَ.","skill":"Pemahaman informasi"},{"id":"q5","arabic":"مَا مُفْرَدُ كُتُبٌ؟","prompt":"Apa bentuk tunggal dari كُتُبٌ?","options":[{"id":"0","arabic":"كِتَابٌ","label":"Buku"},{"id":"1","arabic":"كَاتِبٌ","label":"Penulis"},{"id":"2","arabic":"مَكْتَبٌ","label":"Meja/kantor"}],"answer":"0","explanation":"كُتُبٌ adalah bentuk jamak dari كِتَابٌ.","skill":"Kosakata dan struktur"},{"id":"q6","arabic":"مَا مَعْنَى كَبِيرَةٌ؟","prompt":"Apa arti كَبِيرَةٌ?","options":[{"id":"0","label":"kecil","arabic":""},{"id":"1","label":"besar","arabic":""},{"id":"2","label":"dekat","arabic":""}],"answer":"1","explanation":"كَبِيرَةٌ berarti besar; bentuk feminin dari كَبِيرٌ.","skill":"Kosakata dan struktur"},{"id":"q7","arabic":"مَا الْفِكْرَةُ الرَّئِيسَةُ؟","prompt":"Apa gagasan utama teks?","options":[{"id":"0","arabic":"وَصْفُ الْمَكْتَبَةِ وَفَائِدَتِهَا","label":"Deskripsi perpustakaan dan manfaatnya"},{"id":"1","arabic":"رِحْلَةٌ إِلَى السُّوقِ","label":"Perjalanan ke pasar"},{"id":"2","arabic":"لَعِبُ كُرَةِ الْقَدَمِ","label":"Bermain sepak bola"}],"answer":"0","explanation":"Teks menggambarkan perpustakaan dan kegiatan membaca serta belajar.","skill":"Interpretasi dan penalaran"},{"id":"q8","arabic":"أَيُّ عُنْوَانٍ أَنْسَبُ؟","prompt":"Judul mana yang paling sesuai?","options":[{"id":"0","arabic":"الرِّيَاضَةُ","label":"Olahraga"},{"id":"1","arabic":"الْمَكْتَبَةُ الْمَدْرَسِيَّةُ","label":"Perpustakaan sekolah"},{"id":"2","arabic":"الطَّعَامُ","label":"Makanan"}],"answer":"1","explanation":"Isi bacaan berpusat pada perpustakaan sekolah.","skill":"Interpretasi dan penalaran"},{"id":"q9","arabic":"مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟","prompt":"Apa yang dapat disimpulkan?","options":[{"id":"0","arabic":"الْمَكْتَبَةُ مَكَانٌ لِلتَّعَلُّمِ","label":"Perpustakaan tempat belajar"},{"id":"1","arabic":"الْمَكْتَبَةُ مَكَانٌ لِلنَّوْمِ","label":"Tempat tidur"},{"id":"2","arabic":"الْمَكْتَبَةُ مَغْلَقَةٌ دَائِمًا","label":"Selalu tutup"}],"answer":"0","explanation":"Kegiatan membaca dan belajar menunjukkan fungsi perpustakaan sebagai tempat belajar.","skill":"Interpretasi dan penalaran"},{"id":"q10","arabic":"مَا ضِدُّ كَبِيرَةٌ؟","prompt":"Apa lawan kata كَبِيرَةٌ?","options":[{"id":"0","arabic":"طَوِيلَةٌ","label":"panjang"},{"id":"1","arabic":"صَغِيرَةٌ","label":"kecil"},{"id":"2","arabic":"جَدِيدَةٌ","label":"baru"}],"answer":"1","explanation":"صَغِيرَةٌ berarti kecil, lawan dari كَبِيرَةٌ.","skill":"Interpretasi dan penalaran"}]}$aq$::jsonb, 'draft')
on conflict (id) do nothing;

insert into public.missions (id, world_id, grade, semester, mission_number, title, content, publication_status)
values ('qiraah-g7-m2', 'qiraah', 7, 1, 2, 'Jadwal Kegiatan', $aq${"id":"qiraah-g7-m2","world":"qiraah","grade":7,"semester":1,"number":2,"title":"Jadwal Kegiatan","subtitle":"Menyusun urutan dan memahami hubungan","status":"draft_unverified","duration":8,"story":{"title":"Jadwal Kegiatan","ar":"الْأَنْشِطَةُ الْيَوْمِيَّةُ","text":"يَبْدَأُ الدَّرْسُ فِي السَّاعَةِ السَّابِعَةِ. بَعْدَ الدِّرَاسَةِ يَلْعَبُ الطُّلَّابُ فِي الْمَلْعَبِ، ثُمَّ يَعُودُونَ إِلَى الْبَيْتِ.","translation":"Pelajaran dimulai pukul tujuh. Setelah belajar, para siswa bermain di lapangan, kemudian pulang ke rumah.","vocab":[["يَبْدَأُ","dimulai"],["السَّاعَةُ","jam"],["الطُّلَّابُ","para siswa"],["الْمَلْعَبُ","lapangan"]]},"questions":[{"id":"q1","arabic":"مَتَى يَبْدَأُ الدَّرْسُ؟","prompt":"Kapan pelajaran dimulai?","options":[{"id":"0","arabic":"فِي السَّاعَةِ السَّابِعَةِ","label":"Pukul tujuh"},{"id":"1","arabic":"فِي السَّاعَةِ التَّاسِعَةِ","label":"Pukul sembilan"},{"id":"2","arabic":"لَيْلًا","label":"Malam hari"}],"answer":"0","explanation":"Kalimat pertama menyebut السَّاعَةِ السَّابِعَةِ.","skill":"Pemahaman informasi"},{"id":"q2","arabic":"أَيْنَ يَلْعَبُ الطُّلَّابُ؟","prompt":"Di mana siswa bermain?","options":[{"id":"0","arabic":"فِي الْمَكْتَبَةِ","label":"Di perpustakaan"},{"id":"1","arabic":"فِي الْمَلْعَبِ","label":"Di lapangan"},{"id":"2","arabic":"فِي الْفَصْلِ","label":"Di kelas"}],"answer":"1","explanation":"الْمَلْعَبِ berarti lapangan/tempat bermain.","skill":"Pemahaman informasi"},{"id":"q3","arabic":"مَاذَا يَفْعَلُونَ بَعْدَ اللَّعِبِ؟","prompt":"Apa yang mereka lakukan setelah bermain?","options":[{"id":"0","arabic":"يَعُودُونَ إِلَى الْبَيْتِ","label":"Pulang ke rumah"},{"id":"1","arabic":"يَنَامُونَ","label":"Tidur"},{"id":"2","arabic":"يَذْهَبُونَ إِلَى السُّوقِ","label":"Pergi ke pasar"}],"answer":"0","explanation":"ثُمَّ يَعُودُونَ إِلَى الْبَيْتِ berarti kemudian pulang ke rumah.","skill":"Pemahaman informasi"},{"id":"q4","arabic":"مَا مَعْنَى يَبْدَأُ؟","prompt":"Apa arti يَبْدَأُ?","options":[{"id":"0","label":"berakhir","arabic":""},{"id":"1","label":"dimulai","arabic":""},{"id":"2","label":"beristirahat","arabic":""}],"answer":"1","explanation":"يَبْدَأُ berarti memulai/dimulai.","skill":"Pemahaman informasi"},{"id":"q5","arabic":"مَا جَمْعُ طَالِبٌ؟","prompt":"Apa bentuk jamak طَالِبٌ?","options":[{"id":"0","arabic":"طُلَّابٌ","label":"siswa-siswa"},{"id":"1","arabic":"طَالِبَةٌ","label":"siswi"},{"id":"2","arabic":"مَطْلَبٌ","label":"permintaan"}],"answer":"0","explanation":"طُلَّابٌ adalah bentuk jamak dari طَالِبٌ.","skill":"Kosakata dan struktur"},{"id":"q6","arabic":"مَا الْفِكْرَةُ الرَّئِيسَةُ؟","prompt":"Apa gagasan utama bacaan?","options":[{"id":"0","arabic":"جَدْوَلُ يَوْمِ الطُّلَّابِ","label":"Jadwal kegiatan siswa"},{"id":"1","arabic":"وَصْفُ الْمَكْتَبَةِ","label":"Deskripsi perpustakaan"},{"id":"2","arabic":"رِحْلَةٌ طَوِيلَةٌ","label":"Perjalanan jauh"}],"answer":"0","explanation":"Bacaan menjelaskan urutan kegiatan siswa dalam sehari.","skill":"Kosakata dan struktur"},{"id":"q7","arabic":"مَاذَا تَدُلُّ كَلِمَةُ ثُمَّ؟","prompt":"Apa fungsi kata ثُمَّ?","options":[{"id":"0","arabic":"الزَّمَانُ وَالتَّرْتِيبُ","label":"Urutan waktu"},{"id":"1","arabic":"الْمَكَانُ","label":"Tempat"},{"id":"2","arabic":"النَّفْيُ","label":"Penyangkalan"}],"answer":"0","explanation":"ثُمَّ menghubungkan dua peristiwa secara berurutan.","skill":"Interpretasi dan penalaran"},{"id":"q8","arabic":"هَلْ يَلْعَبُ الطُّلَّابُ قَبْلَ الدِّرَاسَةِ؟","prompt":"Apakah siswa bermain sebelum belajar?","options":[{"id":"0","arabic":"نَعَمْ","label":"Ya"},{"id":"1","arabic":"لَا","label":"Tidak"},{"id":"2","arabic":"لَا نَعْلَمُ","label":"Tidak diketahui"}],"answer":"1","explanation":"Teks menyatakan bermain setelah kegiatan belajar.","skill":"Interpretasi dan penalaran"},{"id":"q9","arabic":"مَا التَّرْتِيبُ الصَّحِيحُ؟","prompt":"Urutan yang benar?","options":[{"id":"0","arabic":"دَرْسٌ ← لَعِبٌ ← عَوْدَةٌ","label":"Belajar–bermain–pulang"},{"id":"1","arabic":"لَعِبٌ ← دَرْسٌ ← نَوْمٌ","label":"Bermain–belajar–tidur"},{"id":"2","arabic":"عَوْدَةٌ ← دَرْسٌ ← لَعِبٌ","label":"Pulang–belajar–bermain"}],"answer":"0","explanation":"Urutan ini mengikuti informasi teks.","skill":"Interpretasi dan penalaran"},{"id":"q10","arabic":"مَا الْعُنْوَانُ الْأَنْسَبُ؟","prompt":"Judul yang paling sesuai?","options":[{"id":"0","arabic":"الْأَنْشِطَةُ الْيَوْمِيَّةُ","label":"Kegiatan sehari-hari"},{"id":"1","arabic":"الطَّعَامُ الصِّحِّيُّ","label":"Makanan sehat"},{"id":"2","arabic":"الْمَدْرَسَةُ الْجَدِيدَةُ","label":"Sekolah baru"}],"answer":"0","explanation":"Isi teks adalah urutan kegiatan siswa.","skill":"Interpretasi dan penalaran"}]}$aq$::jsonb, 'draft')
on conflict (id) do nothing;

insert into public.missions (id, world_id, grade, semester, mission_number, title, content, publication_status)
values ('qiraah-g7-m3', 'qiraah', 7, 1, 3, 'Menjaga Lingkungan', $aq${"id":"qiraah-g7-m3","world":"qiraah","grade":7,"semester":1,"number":3,"title":"Menjaga Lingkungan","subtitle":"Menilai informasi dan menyimpulkan","status":"draft_unverified","duration":8,"story":{"title":"Menjaga Lingkungan","ar":"الْمُحَافَظَةُ عَلَى الْبِيئَةِ","text":"يَجِبُ عَلَيْنَا أَنْ نُحَافِظَ عَلَى نَظَافَةِ الْمَدْرَسَةِ. نَضَعُ النُّفَايَاتِ فِي السَّلَّةِ وَنَزْرَعُ الْأَشْجَارَ لِنَجْعَلَ الْبِيئَةَ جَمِيلَةً.","translation":"Kita harus menjaga kebersihan sekolah. Kita meletakkan sampah di tempat sampah dan menanam pohon agar lingkungan menjadi indah.","vocab":[["نُحَافِظُ","kita menjaga"],["النَّظَافَةُ","kebersihan"],["النُّفَايَاتُ","sampah"],["الْأَشْجَارُ","pepohonan"]]},"questions":[{"id":"q1","arabic":"مَاذَا يَجِبُ عَلَيْنَا أَنْ نُحَافِظَ؟","prompt":"Apa yang harus kita jaga?","options":[{"id":"0","arabic":"نَظَافَةَ الْمَدْرَسَةِ","label":"Kebersihan sekolah"},{"id":"1","arabic":"الْأَلْعَابَ","label":"Permainan"},{"id":"2","arabic":"الطَّعَامَ","label":"Makanan"}],"answer":"0","explanation":"Teks menyebut نَظَافَةِ الْمَدْرَسَةِ.","skill":"Pemahaman informasi"},{"id":"q2","arabic":"أَيْنَ نَضَعُ النُّفَايَاتِ؟","prompt":"Di mana kita meletakkan sampah?","options":[{"id":"0","arabic":"فِي الْفَصْلِ","label":"Di kelas"},{"id":"1","arabic":"فِي السَّلَّةِ","label":"Di tempat sampah"},{"id":"2","arabic":"فِي الْحَقِيبَةِ","label":"Di tas"}],"answer":"1","explanation":"السَّلَّةُ berarti keranjang/tempat sampah.","skill":"Pemahaman informasi"},{"id":"q3","arabic":"مَاذَا نَزْرَعُ؟","prompt":"Apa yang kita tanam?","options":[{"id":"0","arabic":"الْأَشْجَارَ","label":"Pepohonan"},{"id":"1","arabic":"الْكُتُبَ","label":"Buku"},{"id":"2","arabic":"الْأَقْلَامَ","label":"Pulpen"}],"answer":"0","explanation":"الْأَشْجَارَ berarti pepohonan.","skill":"Pemahaman informasi"},{"id":"q4","arabic":"مَا مَعْنَى الْبِيئَةُ؟","prompt":"Apa arti الْبِيئَةُ?","options":[{"id":"0","label":"lingkungan","arabic":""},{"id":"1","label":"perpustakaan","arabic":""},{"id":"2","label":"perjalanan","arabic":""}],"answer":"0","explanation":"الْبِيئَةُ berarti lingkungan.","skill":"Pemahaman informasi"},{"id":"q5","arabic":"مَا هَدَفُ زِرَاعَةِ الْأَشْجَارِ؟","prompt":"Apa tujuan menanam pohon?","options":[{"id":"0","arabic":"جَعْلُ الْبِيئَةِ جَمِيلَةً","label":"Membuat lingkungan indah"},{"id":"1","arabic":"زِيَادَةُ النُّفَايَاتِ","label":"Menambah sampah"},{"id":"2","arabic":"إِغْلَاقُ الْمَدْرَسَةِ","label":"Menutup sekolah"}],"answer":"0","explanation":"Frasa لِنَجْعَلَ الْبِيئَةَ جَمِيلَةً menyatakan tujuan.","skill":"Kosakata dan struktur"},{"id":"q6","arabic":"مَا نَوْعُ النَّصِّ؟","prompt":"Apa jenis teks ini?","options":[{"id":"0","arabic":"نَصٌّ إِرْشَادِيٌّ","label":"Teks imbauan/petunjuk"},{"id":"1","arabic":"حِوَارٌ تَارِيخِيٌّ","label":"Dialog sejarah"},{"id":"2","arabic":"قِصَّةٌ خَيَالِيَّةٌ","label":"Cerita fiksi"}],"answer":"0","explanation":"Teks berisi ajakan dan tindakan menjaga lingkungan.","skill":"Kosakata dan struktur"},{"id":"q7","arabic":"مَا الْفِكْرَةُ الرَّئِيسَةُ؟","prompt":"Apa gagasan utama?","options":[{"id":"0","arabic":"الْمُحَافَظَةُ عَلَى الْبِيئَةِ","label":"Menjaga lingkungan"},{"id":"1","arabic":"أَهَمِّيَّةُ الرِّيَاضَةِ","label":"Pentingnya olahraga"},{"id":"2","arabic":"وَصْفُ الْمَكْتَبَةِ","label":"Deskripsi perpustakaan"}],"answer":"0","explanation":"Seluruh kalimat mendukung tema menjaga lingkungan.","skill":"Interpretasi dan penalaran"},{"id":"q8","arabic":"مَا مَعْنَى يَجِبُ؟","prompt":"Apa arti يَجِبُ?","options":[{"id":"0","label":"boleh","arabic":""},{"id":"1","label":"harus","arabic":""},{"id":"2","label":"mungkin","arabic":""}],"answer":"1","explanation":"يَجِبُ عَلَيْنَا berarti kita harus.","skill":"Interpretasi dan penalaran"},{"id":"q9","arabic":"مَاذَا يُمْكِنُ أَنْ نَسْتَنْتِجَ؟","prompt":"Apa kesimpulan yang tepat?","options":[{"id":"0","arabic":"النَّظَافَةُ مَسْؤُولِيَّةٌ مُشْتَرَكَةٌ","label":"Kebersihan adalah tanggung jawab bersama"},{"id":"1","arabic":"النُّفَايَاتُ مُفِيدَةٌ دَائِمًا","label":"Sampah selalu bermanfaat"},{"id":"2","arabic":"زِرَاعَةُ الْأَشْجَارِ غَيْرُ مُهِمَّةٍ","label":"Menanam pohon tidak penting"}],"answer":"0","explanation":"Ajakan menggunakan kata عَلَيْنَا menunjukkan tanggung jawab bersama.","skill":"Interpretasi dan penalaran"},{"id":"q10","arabic":"أَيُّ عَمَلٍ يُوَافِقُ النَّصَّ؟","prompt":"Tindakan mana yang sesuai teks?","options":[{"id":"0","arabic":"رَمْيُ الْقُمَامَةِ فِي الطَّرِيقِ","label":"Membuang sampah di jalan"},{"id":"1","arabic":"زِرَاعَةُ شَجَرَةٍ","label":"Menanam pohon"},{"id":"2","arabic":"تَرْكُ الْمَكَانِ وَسِخًا","label":"Membiarkan tempat kotor"}],"answer":"1","explanation":"Menanam pohon disebut langsung dalam teks sebagai tindakan positif.","skill":"Interpretasi dan penalaran"}]}$aq$::jsonb, 'draft')
on conflict (id) do nothing;

insert into public.missions (id, world_id, grade, semester, mission_number, title, content, publication_status)
values ('istima-g7-m1', 'istima', 7, 1, 1, 'Di Ruang Kelas', $aq${"id":"istima-g7-m1","world":"istima","grade":7,"semester":1,"number":1,"title":"Di Ruang Kelas","subtitle":"Dengarkan audio dan temukan informasi penting","status":"draft_unverified","duration":6,"story":{"title":"Di Ruang Kelas","arabic":"فِي الْفَصْلِ","transcript":"السَّلَامُ عَلَيْكُمْ. صَبَاحُ الْخَيْرِ. الْيَوْمَ نَدْرُسُ اللُّغَةَ الْعَرَبِيَّةَ فِي الْفَصْلِ.","translation":"Assalamu’alaikum. Selamat pagi. Hari ini kita belajar Bahasa Arab di kelas.","questions":[["أَيْنَ يَدْرُسُ الطُّلَّابُ؟","Di mana siswa belajar?",["فِي الْفَصْلِ","Di kelas","فِي الْمَكْتَبَةِ","Di perpustakaan","فِي الْمَلْعَبِ","Di lapangan"],0,"Audio menyebut فِي الْفَصْلِ, di dalam kelas."],["مَاذَا يَدْرُسُونَ؟","Apa yang mereka pelajari?",["اللُّغَةَ الْعَرَبِيَّةَ","Bahasa Arab","الرِّيَاضِيَّاتِ","Matematika","التَّارِيخَ","Sejarah"],0,"Audio menyebut اللُّغَةَ الْعَرَبِيَّةَ."]]},"questions":[{"id":"i1","arabic":"أَيْنَ يَدْرُسُ الطُّلَّابُ؟","prompt":"Di mana siswa belajar?","options":[{"id":"0","arabic":"فِي الْفَصْلِ","label":"Di kelas"},{"id":"1","arabic":"فِي الْمَكْتَبَةِ","label":"Di perpustakaan"},{"id":"2","arabic":"فِي الْمَلْعَبِ","label":"Di lapangan"}],"answer":"0","explanation":"Audio menyebut فِي الْفَصْلِ, di dalam kelas.","skill":"Pemahaman simakan"},{"id":"i2","arabic":"مَاذَا يَدْرُسُونَ؟","prompt":"Apa yang mereka pelajari?","options":[{"id":"0","arabic":"اللُّغَةَ الْعَرَبِيَّةَ","label":"Bahasa Arab"},{"id":"1","arabic":"الرِّيَاضِيَّاتِ","label":"Matematika"},{"id":"2","arabic":"التَّارِيخَ","label":"Sejarah"}],"answer":"0","explanation":"Audio menyebut اللُّغَةَ الْعَرَبِيَّةَ.","skill":"Pemahaman simakan"},{"id":"i3","arabic":"مَا التَّحِيَّةُ الَّتِي سُمِعَتْ أَوَّلًا؟","prompt":"Sapaan apa yang terdengar pertama?","options":[{"id":"0","arabic":"السَّلَامُ عَلَيْكُمْ","label":"Assalamu’alaikum"},{"id":"1","arabic":"إِلَى اللِّقَاءِ","label":"Sampai jumpa"},{"id":"2","arabic":"شُكْرًا","label":"Terima kasih"}],"answer":"0","explanation":"Ungkapan pembuka audio adalah السَّلَامُ عَلَيْكُمْ.","skill":"Inferensi simakan"},{"id":"i4","arabic":"مَا مَعْنَى صَبَاحُ الْخَيْرِ؟","prompt":"Apa arti صَبَاحُ الْخَيْرِ?","options":[{"id":"0","label":"Selamat pagi","arabic":""},{"id":"1","label":"Selamat malam","arabic":""},{"id":"2","label":"Selamat tinggal","arabic":""}],"answer":"0","explanation":"صَبَاحُ الْخَيْرِ merupakan ungkapan selamat pagi.","skill":"Kosakata kontekstual"},{"id":"i5","arabic":"مَا الْمَوْضُوعُ الرَّئِيسُ؟","prompt":"Apa topik utama audio?","options":[{"id":"0","arabic":"الدِّرَاسَةُ فِي الْفَصْلِ","label":"Belajar di kelas"},{"id":"1","arabic":"السَّفَرُ","label":"Perjalanan"},{"id":"2","arabic":"التَّسَوُّقُ","label":"Berbelanja"}],"answer":"0","explanation":"Audio membicarakan kegiatan belajar Bahasa Arab di kelas.","skill":"Inferensi simakan"},{"id":"i6","arabic":"مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟","prompt":"Apa yang dapat disimpulkan?","options":[{"id":"0","arabic":"الْمُتَحَدِّثُ يُحَيِّي الْحَاضِرِينَ","label":"Pembicara menyapa orang yang hadir"},{"id":"1","arabic":"الْمُتَحَدِّثُ يَطْلُبُ الطَّعَامَ","label":"Pembicara memesan makanan"},{"id":"2","arabic":"الْمُتَحَدِّثُ يُوَدِّعُ الْأَصْدِقَاءَ","label":"Pembicara berpamitan"}],"answer":"0","explanation":"Sapaan di awal dan ungkapan selamat pagi menunjukkan pembicara sedang menyapa.","skill":"Kosakata kontekstual"},{"id":"i7","arabic":"أَيُّ كَلِمَةٍ تَدُلُّ عَلَى مَكَانِ التَّعَلُّمِ؟","prompt":"Kata mana menunjukkan tempat belajar?","options":[{"id":"0","arabic":"الْفَصْلِ","label":"Kelas"},{"id":"1","arabic":"صَبَاحُ","label":"Pagi"},{"id":"2","arabic":"الْيَوْمَ","label":"Hari ini"}],"answer":"0","explanation":"الْفَصْلِ berarti kelas.","skill":"Inferensi simakan"},{"id":"i8","arabic":"كَمْ مَعْلُومَةً أَسَاسِيَّةً ذُكِرَتْ؟","prompt":"Informasi utama apa yang disampaikan?","options":[{"id":"0","label":"Sapaan, waktu, dan pelajaran","arabic":""},{"id":"1","label":"Harga dan jumlah barang","arabic":""},{"id":"2","label":"Arah dan transportasi","arabic":""}],"answer":"0","explanation":"Audio memuat sapaan, waktu pagi, dan pelajaran Bahasa Arab.","skill":"Kosakata kontekstual"},{"id":"i9","arabic":"مَا الْعِبَارَةُ الَّتِي تَدُلُّ عَلَى الْيَوْمِ؟","prompt":"Ungkapan mana berarti hari ini?","options":[{"id":"0","arabic":"الْيَوْمَ","label":"Hari ini"},{"id":"1","arabic":"غَدًا","label":"Besok"},{"id":"2","arabic":"أَمْسِ","label":"Kemarin"}],"answer":"0","explanation":"الْيَوْمَ berarti hari ini.","skill":"Inferensi simakan"},{"id":"i10","arabic":"مَا الْمَقْصُودُ بِاللُّغَةِ الْعَرَبِيَّةِ؟","prompt":"Apa yang dimaksud اللُّغَةُ الْعَرَبِيَّةُ?","options":[{"id":"0","label":"Bahasa Arab","arabic":""},{"id":"1","label":"Bahasa Inggris","arabic":""},{"id":"2","label":"Bahasa Indonesia","arabic":""}],"answer":"0","explanation":"اللُّغَةُ الْعَرَبِيَّةُ berarti Bahasa Arab.","skill":"Kosakata kontekstual"}]}$aq$::jsonb, 'draft')
on conflict (id) do nothing;

insert into public.missions (id, world_id, grade, semester, mission_number, title, content, publication_status)
values ('istima-g7-m2', 'istima', 7, 1, 2, 'Membuat Janji', $aq${"id":"istima-g7-m2","world":"istima","grade":7,"semester":1,"number":2,"title":"Membuat Janji","subtitle":"Dengarkan audio dan temukan informasi penting","status":"draft_unverified","duration":6,"story":{"title":"Membuat Janji","arabic":"مَوْعِدٌ بَعْدَ الدَّرْسِ","transcript":"هَلْ تَذْهَبُ إِلَى الْمَكْتَبَةِ بَعْدَ الدَّرْسِ؟ نَعَمْ، أَلْتَقِي بِكَ هُنَاكَ فِي السَّاعَةِ الثَّالِثَةِ.","translation":"Apakah kamu pergi ke perpustakaan setelah pelajaran? Ya, aku bertemu denganmu di sana pukul tiga.","questions":[["أَيْنَ يَلْتَقِي الصَّدِيقَانِ؟","Di mana kedua teman bertemu?",["فِي الْمَكْتَبَةِ","Di perpustakaan","فِي الْمَطْعَمِ","Di restoran","فِي الْبَيْتِ","Di rumah"],0,"Percakapan menyebut أَلْتَقِي بِكَ هُنَاكَ setelah pertanyaan tentang perpustakaan."],["مَتَى الْمَوْعِدُ؟","Kapan janji bertemu?",["فِي السَّاعَةِ الثَّالِثَةِ","Pukul tiga","فِي السَّاعَةِ الْخَامِسَةِ","Pukul lima","فِي الصَّبَاحِ","Pagi hari"],0,"Audio menyebut فِي السَّاعَةِ الثَّالِثَةِ."]]},"questions":[{"id":"i1","arabic":"أَيْنَ يَلْتَقِي الصَّدِيقَانِ؟","prompt":"Di mana kedua teman bertemu?","options":[{"id":"0","arabic":"فِي الْمَكْتَبَةِ","label":"Di perpustakaan"},{"id":"1","arabic":"فِي الْمَطْعَمِ","label":"Di restoran"},{"id":"2","arabic":"فِي الْبَيْتِ","label":"Di rumah"}],"answer":"0","explanation":"Percakapan menyebut أَلْتَقِي بِكَ هُنَاكَ setelah pertanyaan tentang perpustakaan.","skill":"Pemahaman simakan"},{"id":"i2","arabic":"مَتَى الْمَوْعِدُ؟","prompt":"Kapan janji bertemu?","options":[{"id":"0","arabic":"فِي السَّاعَةِ الثَّالِثَةِ","label":"Pukul tiga"},{"id":"1","arabic":"فِي السَّاعَةِ الْخَامِسَةِ","label":"Pukul lima"},{"id":"2","arabic":"فِي الصَّبَاحِ","label":"Pagi hari"}],"answer":"0","explanation":"Audio menyebut فِي السَّاعَةِ الثَّالِثَةِ.","skill":"Pemahaman simakan"},{"id":"i3","arabic":"مَا السُّؤَالُ الَّذِي طُرِحَ؟","prompt":"Apa pertanyaan yang diajukan?","options":[{"id":"0","label":"Apakah kamu pergi ke perpustakaan setelah pelajaran?","arabic":""},{"id":"1","label":"Apakah kamu sudah makan?","arabic":""},{"id":"2","label":"Apakah kamu pergi besok?","arabic":""}],"answer":"0","explanation":"Audio dimulai dengan pertanyaan tentang pergi ke perpustakaan setelah pelajaran.","skill":"Inferensi simakan"},{"id":"i4","arabic":"مَا مَعْنَى أَلْتَقِي بِكَ؟","prompt":"Apa arti أَلْتَقِي بِكَ?","options":[{"id":"0","label":"Aku bertemu denganmu","arabic":""},{"id":"1","label":"Aku menulis untukmu","arabic":""},{"id":"2","label":"Aku menunggu bus","arabic":""}],"answer":"0","explanation":"أَلْتَقِي بِكَ berarti aku bertemu denganmu.","skill":"Kosakata kontekstual"},{"id":"i5","arabic":"مَا الْمَوْضُوعُ الرَّئِيسُ؟","prompt":"Apa topik utama percakapan?","options":[{"id":"0","label":"Membuat janji bertemu","arabic":""},{"id":"1","label":"Memesan makanan","arabic":""},{"id":"2","label":"Membeli buku","arabic":""}],"answer":"0","explanation":"Percakapan membahas rencana bertemu di perpustakaan.","skill":"Inferensi simakan"},{"id":"i6","arabic":"مَا الْمَعْلُومَةُ الَّتِي تَحْتَاجُ إِلَى تَذَكُّرِهَا؟","prompt":"Informasi apa yang perlu diingat?","options":[{"id":"0","label":"Tempat dan waktu pertemuan","arabic":""},{"id":"1","label":"Warna pakaian","arabic":""},{"id":"2","label":"Harga buku","arabic":""}],"answer":"0","explanation":"Tempat dan waktu disebutkan secara jelas.","skill":"Kosakata kontekstual"},{"id":"i7","arabic":"مَاذَا تَدُلُّ كَلِمَةُ هُنَاكَ؟","prompt":"Apa arti هُنَاكَ?","options":[{"id":"0","label":"Di sana","arabic":""},{"id":"1","label":"Di sini","arabic":""},{"id":"2","label":"Sekarang","arabic":""}],"answer":"0","explanation":"هُنَاكَ berarti di sana.","skill":"Inferensi simakan"},{"id":"i8","arabic":"هَلْ وَافَقَ الشَّخْصُ عَلَى الْمَوْعِدِ؟","prompt":"Apakah orang tersebut menyetujui janji?","options":[{"id":"0","arabic":"نَعَمْ","label":"Ya"},{"id":"1","arabic":"لَا","label":"Tidak"},{"id":"2","arabic":"لَا نَعْلَمُ","label":"Tidak diketahui"}],"answer":"0","explanation":"Jawaban نَعَمْ menunjukkan persetujuan.","skill":"Kosakata kontekstual"},{"id":"i9","arabic":"مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟","prompt":"Apa yang dapat disimpulkan?","options":[{"id":"0","arabic":"الشَّخْصَانِ يُخَطِّطَانِ لِلِقَاءِ","label":"Kedua orang merencanakan pertemuan"},{"id":"1","arabic":"الشَّخْصَانِ فِي رِحْلَةٍ","label":"Keduanya sedang bepergian"},{"id":"2","arabic":"الشَّخْصَانِ يَتَشَاجَرَانِ","label":"Keduanya bertengkar"}],"answer":"0","explanation":"Pertanyaan dan jawaban menunjukkan kesepakatan untuk bertemu.","skill":"Inferensi simakan"},{"id":"i10","arabic":"مَا مَعْنَى بَعْدَ الدَّرْسِ؟","prompt":"Apa arti بَعْدَ الدَّرْسِ?","options":[{"id":"0","label":"Setelah pelajaran","arabic":""},{"id":"1","label":"Sebelum pelajaran","arabic":""},{"id":"2","label":"Saat malam","arabic":""}],"answer":"0","explanation":"بَعْدَ الدَّرْسِ berarti setelah pelajaran.","skill":"Kosakata kontekstual"}]}$aq$::jsonb, 'draft')
on conflict (id) do nothing;

insert into public.missions (id, world_id, grade, semester, mission_number, title, content, publication_status)
values ('istima-g7-m3', 'istima', 7, 1, 3, 'Rencana Akhir Pekan', $aq${"id":"istima-g7-m3","world":"istima","grade":7,"semester":1,"number":3,"title":"Rencana Akhir Pekan","subtitle":"Dengarkan audio dan temukan informasi penting","status":"draft_unverified","duration":6,"story":{"title":"Rencana Akhir Pekan","arabic":"خُطَّةُ عُطْلَةِ نِهَايَةِ الْأُسْبُوعِ","transcript":"فِي يَوْمِ السَّبْتِ أَزُورُ جَدَّتِي. وَفِي يَوْمِ الْأَحَدِ أَقْرَأُ كِتَابًا وَأُسَاعِدُ أُسْرَتِي فِي الْبَيْتِ.","translation":"Pada hari Sabtu aku mengunjungi nenekku. Pada hari Minggu aku membaca buku dan membantu keluargaku di rumah.","questions":[["مَنْ يَزُورُ الْمُتَحَدِّثُ؟","Siapa yang dikunjungi pembicara?",["جَدَّتَهُ","Neneknya","مُعَلِّمَهُ","Gurunya","صَدِيقَهُ","Temannya"],0,"Audio menyebut أَزُورُ جَدَّتِي."],["مَاذَا يَفْعَلُ يَوْمَ الْأَحَدِ؟","Apa yang dilakukan hari Minggu?",["يَقْرَأُ وَيُسَاعِدُ أُسْرَتَهُ","Membaca dan membantu keluarga","يَذْهَبُ إِلَى الْمَدْرَسَةِ","Pergi ke sekolah","يَلْعَبُ كُرَةَ الْقَدَمِ","Bermain sepak bola"],0,"Audio menyebut أَقْرَأُ كِتَابًا وَأُسَاعِدُ أُسْرَتِي."]]},"questions":[{"id":"i1","arabic":"مَنْ يَزُورُ الْمُتَحَدِّثُ؟","prompt":"Siapa yang dikunjungi pembicara?","options":[{"id":"0","arabic":"جَدَّتَهُ","label":"Neneknya"},{"id":"1","arabic":"مُعَلِّمَهُ","label":"Gurunya"},{"id":"2","arabic":"صَدِيقَهُ","label":"Temannya"}],"answer":"0","explanation":"Audio menyebut أَزُورُ جَدَّتِي.","skill":"Pemahaman simakan"},{"id":"i2","arabic":"مَاذَا يَفْعَلُ يَوْمَ الْأَحَدِ؟","prompt":"Apa yang dilakukan hari Minggu?","options":[{"id":"0","arabic":"يَقْرَأُ وَيُسَاعِدُ أُسْرَتَهُ","label":"Membaca dan membantu keluarga"},{"id":"1","arabic":"يَذْهَبُ إِلَى الْمَدْرَسَةِ","label":"Pergi ke sekolah"},{"id":"2","arabic":"يَلْعَبُ كُرَةَ الْقَدَمِ","label":"Bermain sepak bola"}],"answer":"0","explanation":"Audio menyebut أَقْرَأُ كِتَابًا وَأُسَاعِدُ أُسْرَتِي.","skill":"Pemahaman simakan"},{"id":"i3","arabic":"فِي أَيِّ يَوْمٍ يَزُورُ جَدَّتَهُ؟","prompt":"Pada hari apa ia mengunjungi neneknya?","options":[{"id":"0","arabic":"يَوْمَ السَّبْتِ","label":"Hari Sabtu"},{"id":"1","arabic":"يَوْمَ الْأَحَدِ","label":"Hari Minggu"},{"id":"2","arabic":"يَوْمَ الْجُمُعَةِ","label":"Hari Jumat"}],"answer":"0","explanation":"Audio menyebut فِي يَوْمِ السَّبْتِ.","skill":"Inferensi simakan"},{"id":"i4","arabic":"مَاذَا يَفْعَلُ يَوْمَ السَّبْتِ؟","prompt":"Apa yang dilakukan pada hari Sabtu?","options":[{"id":"0","arabic":"يَزُورُ جَدَّتَهُ","label":"Mengunjungi nenek"},{"id":"1","arabic":"يَقْرَأُ كِتَابًا","label":"Membaca buku"},{"id":"2","arabic":"يَذْهَبُ إِلَى الْمَدْرَسَةِ","label":"Pergi ke sekolah"}],"answer":"0","explanation":"Audio menyebut أَزُورُ جَدَّتِي.","skill":"Kosakata kontekstual"},{"id":"i5","arabic":"مَا الْمَوْضُوعُ الرَّئِيسُ؟","prompt":"Apa topik utama audio?","options":[{"id":"0","arabic":"خُطَّةُ عُطْلَةِ نِهَايَةِ الْأُسْبُوعِ","label":"Rencana akhir pekan"},{"id":"1","arabic":"جَدْوَلُ الدِّرَاسَةِ","label":"Jadwal belajar"},{"id":"2","arabic":"رِحْلَةٌ إِلَى الْبَحْرِ","label":"Perjalanan ke laut"}],"answer":"0","explanation":"Audio menyampaikan rencana kegiatan hari Sabtu dan Minggu.","skill":"Inferensi simakan"},{"id":"i6","arabic":"مَا الْعَمَلَانِ فِي يَوْمِ الْأَحَدِ؟","prompt":"Dua kegiatan apa pada hari Minggu?","options":[{"id":"0","label":"Membaca dan membantu keluarga","arabic":""},{"id":"1","label":"Mengunjungi nenek dan berenang","arabic":""},{"id":"2","label":"Belajar dan berbelanja","arabic":""}],"answer":"0","explanation":"Audio menyebut أَقْرَأُ كِتَابًا وَأُسَاعِدُ أُسْرَتِي.","skill":"Kosakata kontekstual"},{"id":"i7","arabic":"مَا مَعْنَى أُسَاعِدُ؟","prompt":"Apa arti أُسَاعِدُ?","options":[{"id":"0","label":"Aku membantu","arabic":""},{"id":"1","label":"Aku mengunjungi","arabic":""},{"id":"2","label":"Aku bepergian","arabic":""}],"answer":"0","explanation":"أُسَاعِدُ berarti aku membantu.","skill":"Inferensi simakan"},{"id":"i8","arabic":"أَيْنَ يُسَاعِدُ أُسْرَتَهُ؟","prompt":"Di mana ia membantu keluarganya?","options":[{"id":"0","arabic":"فِي الْبَيْتِ","label":"Di rumah"},{"id":"1","arabic":"فِي الْمَكْتَبَةِ","label":"Di perpustakaan"},{"id":"2","arabic":"فِي الْمَدْرَسَةِ","label":"Di sekolah"}],"answer":"0","explanation":"Audio menyebut فِي الْبَيْتِ.","skill":"Kosakata kontekstual"},{"id":"i9","arabic":"مَا التَّرْتِيبُ الصَّحِيحُ؟","prompt":"Urutan yang benar?","options":[{"id":"0","label":"زيارة الجدة يوم السبت ثم القراءة والمساعدة يوم الأحد","arabic":""},{"id":"1","label":"Mengunjungi nenek Sabtu, membaca dan membantu Minggu","arabic":""},{"id":"2","label":"Membantu keluarga Sabtu lalu mengunjungi nenek Minggu","arabic":""}],"answer":"0","explanation":"Urutan hari dan aktivitas sesuai audio.","skill":"Inferensi simakan"},{"id":"i10","arabic":"مَا الَّذِي يُمْكِنُ اسْتِنْتَاجُهُ؟","prompt":"Apa yang dapat disimpulkan?","options":[{"id":"0","arabic":"يُخَطِّطُ لِقَضَاءِ وَقْتٍ مَعَ الْأُسْرَةِ","label":"Ia merencanakan waktu bersama keluarga"},{"id":"1","arabic":"لَا يُحِبُّ الْقِرَاءَةَ","label":"Ia tidak suka membaca"},{"id":"2","arabic":"يَعْمَلُ فِي الْمَكْتَبَةِ","label":"Ia bekerja di perpustakaan"}],"answer":"0","explanation":"Kunjungan keluarga dan membantu di rumah menunjukkan kegiatan bersama keluarga.","skill":"Kosakata kontekstual"}]}$aq$::jsonb, 'draft')
on conflict (id) do nothing;


-- ============================================================
-- Section 4 — server-side scoring and review workflow
-- ============================================================
-- Server-side scoring: clients submit selected options, never the score or XP.
drop policy if exists "student inserts own attempts" on public.mission_attempts;
drop policy if exists "student updates own progress" on public.student_progress;
drop policy if exists "student manages own review" on public.review_items;
create policy "student reads own review items" on public.review_items for select using (student_id = auth.uid());
create policy "student reads assigned missions" on public.teacher_assignments for select
using (exists (select 1 from public.class_members cm where cm.class_id = teacher_assignments.class_id and cm.student_id = auth.uid()));

create or replace function public.submit_mission_attempt(p_mission_id text, p_answers jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_mission public.missions%rowtype;
  v_question jsonb;
  v_answer jsonb;
  v_total integer := 0;
  v_correct integer := 0;
  v_score integer := 0;
  v_xp integer := 0;
  v_passed boolean := false;
  v_world text;
  v_grade smallint;
  v_previous_xp integer := 0;
  v_previous_coins integer := 0;
  v_previous_stars integer := 0;
  v_unlocked smallint := 1;
  v_recorded_answers jsonb := '[]'::jsonb;
  v_selected text;
  v_is_correct boolean;
begin
  if v_uid is null then raise exception 'Authentication required'; end if;
  select * into v_mission from public.missions where id = p_mission_id and publication_status = 'published';
  if v_mission.id is null then raise exception 'Mission is not published'; end if;
  if jsonb_typeof(p_answers) <> 'array' then raise exception 'Answers must be an array'; end if;
  if v_mission.mission_number > 1 and not exists (select 1 from public.missions prev join public.mission_attempts att on att.mission_id=prev.id and att.student_id=v_uid and att.score>=70 where prev.world_id=v_mission.world_id and prev.grade=v_mission.grade and prev.mission_number=v_mission.mission_number-1) then raise exception 'Selesaikan misi sebelumnya dengan nilai minimal 70'; end if;
  for v_question in select value from jsonb_array_elements(v_mission.content->'questions') loop
    v_total := v_total + 1;
    select value into v_answer from jsonb_array_elements(p_answers) where value->>'question_id' = v_question->>'id' limit 1;
    v_selected := case when v_answer is null then null else v_answer->>'selected' end;
    v_is_correct := v_selected is not null and v_selected = v_question->>'answer';
    v_recorded_answers := v_recorded_answers || jsonb_build_array(jsonb_build_object('question_id',v_question->>'id','selected',v_selected,'correct',v_is_correct));
    if v_is_correct then
      v_correct := v_correct + 1;
    else
      insert into public.review_items(student_id,mission_id,item_key,item_content)
      values (v_uid,v_mission.id,v_mission.id||'-'||(v_question->>'id'),jsonb_build_object(
        'arabic',v_question->>'arabic','prompt',v_question->>'prompt','explanation',v_question->>'explanation',
        'options',v_question->'options','answer',v_question->>'answer'))
      on conflict (student_id,item_key) do update set review_count = public.review_items.review_count + 1, last_seen_at = now();
    end if;
    v_answer := null;
  end loop;
  if v_total = 0 then raise exception 'Mission has no questions'; end if;
  v_score := round((v_correct::numeric / v_total::numeric) * 100)::integer;
  v_passed := v_score >= 70;
  v_xp := case when v_passed then 100 else 25 end;
  v_world := v_mission.world_id;
  v_grade := v_mission.grade;
  insert into public.mission_attempts(student_id,mission_id,score,xp_earned,answers)
  values (v_uid,v_mission.id,v_score,v_xp,v_recorded_answers);
  select coalesce(xp,0),coalesce(coins,0),coalesce(stars,0),coalesce(unlocked_mission,1)
  into v_previous_xp,v_previous_coins,v_previous_stars,v_unlocked
  from public.student_progress where student_id=v_uid and world_id=v_world and grade=v_grade;
  v_previous_xp := coalesce(v_previous_xp,0);
  v_previous_coins := coalesce(v_previous_coins,0);
  v_previous_stars := coalesce(v_previous_stars,0);
  v_unlocked := coalesce(v_unlocked,1);
  insert into public.student_progress(student_id,world_id,grade,xp,coins,stars,unlocked_mission,updated_at)
  values (v_uid,v_world,v_grade,v_previous_xp+v_xp,v_previous_coins+20,v_previous_stars+case when v_passed then 1 else 0 end,
    case when v_passed then least(6,greatest(v_unlocked,v_mission.mission_number+1)) else v_unlocked end,now())
  on conflict(student_id,world_id,grade) do update set xp=excluded.xp,coins=excluded.coins,stars=excluded.stars,unlocked_mission=excluded.unlocked_mission,updated_at=now();
  return jsonb_build_object('score',v_score,'xp',v_xp,'coins',20,'stars',case when v_passed then 1 else 0 end,'passed',v_passed,'correct',v_correct,'total',v_total);
end;
$$;
revoke all on function public.submit_mission_attempt(text,jsonb) from public;
grant execute on function public.submit_mission_attempt(text,jsonb) to authenticated;
create policy "student deletes own review items" on public.review_items for delete using (student_id = auth.uid());


-- ============================================================
-- Section 5 — profile avatar field
-- ============================================================
alter table public.profiles add column if not exists avatar text not null default '✦';
