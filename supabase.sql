-- =========================================================
-- KAS MASJID AL-HUDA (INFAQ & JARIYAH)
-- Aman dijalankan ulang walaupun sudah pernah di-Run sebelumnya
-- Tempel semua isi file ini di Supabase > SQL Editor > Run
-- =========================================================

-- 1. Tabel catatan uang masuk / keluar
create table if not exists transaksi (
  id           bigint generated always as identity primary key,
  dana         text   not null default 'infaq' check (dana in ('infaq','jariyah')),
  tanggal      date   not null default current_date,
  jenis        text   not null check (jenis in ('masuk','keluar')),
  kategori     text   not null,
  penyumbang   text,
  keterangan   text,
  jumlah       bigint not null check (jumlah > 0),
  dicatat_oleh text,
  created_at   timestamptz not null default now()
);

-- 1b. Kolom dana (infaq / jariyah) — untuk tabel yang sudah terlanjur dibuat sebelumnya
alter table transaksi add column if not exists dana text not null default 'infaq'
  check (dana in ('infaq','jariyah'));

alter table transaksi add column if not exists penyumbang text;

-- 2. Daftar takmir yang boleh input (berdasarkan email login)
create table if not exists takmir (
  email text primary key,
  nama  text not null
);

-- 3. Keamanan
alter table transaksi enable row level security;
alter table takmir    enable row level security;

-- Semua orang (jamaah) boleh MELIHAT laporan
drop policy if exists "publik lihat" on transaksi;
create policy "publik lihat" on transaksi
  for select using (true);

-- Hanya takmir terdaftar yang boleh tambah / ubah / hapus
drop policy if exists "takmir tambah" on transaksi;
create policy "takmir tambah" on transaksi
  for insert to authenticated
  with check (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));

drop policy if exists "takmir ubah" on transaksi;
create policy "takmir ubah" on transaksi
  for update to authenticated
  using      (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'))
  with check (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));

drop policy if exists "takmir hapus" on transaksi;
create policy "takmir hapus" on transaksi
  for delete to authenticated
  using (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));

-- Takmir hanya bisa lihat datanya sendiri di tabel takmir
drop policy if exists "takmir lihat diri" on takmir;
create policy "takmir lihat diri" on takmir
  for select to authenticated
  using (email = auth.jwt() ->> 'email');

-- 4. DAFTARKAN TAKMIR DI SINI
--    Ganti / tambah baris sesuai email & nama takmir.
--    Email harus sama dengan email akun yang dibuat di Authentication > Users.
insert into takmir (email, nama) values
  ('farhancangkring09@gmail.com', 'Firhun')
  -- , ('emailtakmir2@gmail.com', 'Pak Ahmad')
  -- , ('emailtakmir3@gmail.com', 'Pak Budi')
on conflict (email) do update set nama = excluded.nama;

-- =========================================================
-- 5. SUMBANGAN MATERIAL (jariyah berupa barang: semen, pasir, dll)
--    Tidak dihitung ke saldo uang.
-- =========================================================
create table if not exists material (
  id              bigint generated always as identity primary key,
  tanggal         date    not null default current_date,
  barang          text    not null,
  banyak          numeric not null check (banyak > 0),
  satuan          text    not null,
  penyumbang      text,
  perkiraan_nilai bigint  check (perkiraan_nilai is null or perkiraan_nilai >= 0),
  keterangan      text,
  dicatat_oleh    text,
  created_at      timestamptz not null default now()
);
alter table material enable row level security;

drop policy if exists "publik lihat material" on material;
create policy "publik lihat material" on material for select using (true);

drop policy if exists "takmir tambah material" on material;
create policy "takmir tambah material" on material for insert to authenticated
  with check (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));

drop policy if exists "takmir ubah material" on material;
create policy "takmir ubah material" on material for update to authenticated
  using      (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'))
  with check (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));

drop policy if exists "takmir hapus material" on material;
create policy "takmir hapus material" on material for delete to authenticated
  using (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));

-- =========================================================
-- 6. PENGATURAN LAPORAN (alamat, kota, nama ketua & bendahara)
-- =========================================================
create table if not exists pengaturan (
  kunci text primary key,
  nilai text
);
alter table pengaturan enable row level security;

drop policy if exists "publik lihat pengaturan" on pengaturan;
create policy "publik lihat pengaturan" on pengaturan for select using (true);

drop policy if exists "takmir tambah pengaturan" on pengaturan;
create policy "takmir tambah pengaturan" on pengaturan for insert to authenticated
  with check (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));

drop policy if exists "takmir ubah pengaturan" on pengaturan;
create policy "takmir ubah pengaturan" on pengaturan for update to authenticated
  using      (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'))
  with check (exists (select 1 from takmir t where t.email = auth.jwt() ->> 'email'));
