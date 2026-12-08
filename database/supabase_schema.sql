-- ============================================================================
-- Skema PostgreSQL untuk SUPABASE (versi online dari db_project MySQL)
-- Cara pakai: Supabase Dashboard -> SQL Editor -> New query -> tempel
-- seluruh isi file ini -> Run. Aman dijalankan sekali di project kosong.
-- ============================================================================

create table if not exists public.jurusan (
  kode      varchar(30) primary key,
  jalur     varchar(10) not null check (jalur in ('SMA','SMK')),
  nama      varchar(150) not null,
  rumpun    varchar(100) not null,
  deskripsi text,
  prospek   text
);

create table if not exists public.aturan (
  id_aturan  varchar(10) primary key,
  premis     varchar(255) not null, -- Fakta premis, pisah koma. Contoh: MTK_TINGGI,IPA_TINGGI
  kesimpulan varchar(50) not null,  -- Fakta lanjutan atau kode jurusan
  penjelasan text
);

create table if not exists public.pertanyaan (
  id       bigint generated always as identity primary key,
  kategori varchar(50) not null,
  teks     varchar(255) not null,
  fakta    varchar(50) not null
);

create table if not exists public.hasil_konsultasi (
  id             bigint generated always as identity primary key,
  nama_siswa     varchar(100) not null,
  kode_jurusan   varchar(30) references public.jurusan(kode) on delete set null,
  fakta          jsonb,
  aturan_terpicu jsonb,
  created_at     timestamptz not null default now()
);

-- --- Data jurusan (cerminan knowledge_base.dart) ---
insert into public.jurusan (kode, jalur, nama, rumpun, deskripsi, prospek) values
('SMA_IPA','SMA','SMA - Peminatan MIPA (IPA)','Matematika dan Sains','Fokus pada Matematika, Fisika, Kimia, dan Biologi. Banyak teori, hitungan, dan analisis.','Kuliah ke Teknik, Kedokteran, MIPA, Informatika, dan bidang sains lainnya.'),
('SMA_IPS','SMA','SMA - Peminatan IPS','Sosial dan Ekonomi','Fokus pada Ekonomi, Sosiologi, Geografi, dan Sejarah. Banyak diskusi dan memahami masyarakat.','Kuliah ke Ekonomi, Hukum, Manajemen, Ilmu Sosial, dan bidang bisnis.'),
('SMA_BAHASA','SMA','SMA - Peminatan Bahasa','Bahasa dan Sosial','Fokus pada Bahasa Indonesia, Bahasa Inggris, dan bahasa asing lain serta sastra.','Kuliah ke Sastra, Pendidikan Bahasa, Hubungan Internasional, dan Komunikasi.'),
('SMK_TKJ','SMK','SMK - Teknik Komputer dan Jaringan (TKJ)','Keterampilan Teknis / Teknologi','Fokus praktik komputer, jaringan, dan perangkat keras/lunak.','Langsung kerja sebagai teknisi jaringan / IT support, atau kuliah ke Informatika.'),
('SMK_DKV','SMK','SMK - Desain Komunikasi Visual (DKV)','Grafis dan Seni','Fokus pada desain grafis, ilustrasi, dan media visual. Banyak praktik berkarya.','Langsung kerja sebagai desainer grafis / konten kreator, atau kuliah ke DKV / Seni Rupa.'),
('SMK_AKUNTANSI','SMK','SMK - Akuntansi dan Bisnis','Ekonomi','Fokus pada pembukuan, keuangan, dan administrasi bisnis.','Langsung kerja di bidang administrasi / keuangan, atau kuliah ke Akuntansi / Manajemen.'),
('SMK_TEKNOLOGI','SMK','SMK - Teknik Mesin / Otomotif','Keterampilan Teknis / Prakarya','Fokus pada mesin, kendaraan, dan pekerjaan teknis lapangan. Dominan praktik.','Langsung kerja sebagai teknisi / mekanik, atau kuliah ke Teknik Mesin / Otomotif.')
on conflict (kode) do update set nama = excluded.nama;

-- --- Data aturan Forward Chaining v2, 30 aturan (cerminan knowledge_base.dart) ---
insert into public.aturan (id_aturan, premis, kesimpulan, penjelasan) values
('R01','MTK_TINGGI,IPA_TINGGI','SAINS_KUAT','Matematika & IPA tinggi -> kekuatan sains.'),
('R02','IPA_TINGGI,MINAT_TEORI_TINGGI','SAINS_KUAT','IPA tinggi + minat teori -> kekuatan sains.'),
('R03','IPS_TINGGI,SUKA_DISKUSI','SOSIAL_KUAT','IPS tinggi + suka diskusi -> kekuatan sosial.'),
('R04','IPS_TINGGI,MINAT_EKONOMI','SOSIAL_KUAT','IPS tinggi + minat ekonomi -> kekuatan sosial-ekonomi.'),
('R05','IPS_TINGGI,MINAT_TEORI_TINGGI','SOSIAL_KUAT','IPS tinggi + minat teori -> kekuatan sosial.'),
('R06','BAHASA_TINGGI,MAPEL_FAVORIT_BAHASA','BAHASA_KUAT','Bahasa tinggi + mapel favorit bahasa -> kekuatan bahasa.'),
('R07','BAHASA_TINGGI,SUKA_DISKUSI','BAHASA_KUAT','Bahasa tinggi + hobi membaca/diskusi -> kekuatan bahasa.'),
('R08','MINAT_PRAKTIK_TINGGI,HOBI_TEKNIS','TEKNIS_KUAT','Minat praktik + hobi teknis -> kekuatan teknis.'),
('R09','INFORMATIKA_TINGGI,MINAT_PRAKTIK_TINGGI','KOMPUTER_KUAT','Informatika tinggi + minat praktik -> kekuatan komputer.'),
('R10','TEKNIS_KUAT,INFORMATIKA_TINGGI','KOMPUTER_KUAT','Kekuatan teknis + Informatika tinggi -> kekuatan komputer.'),
('R11','MINAT_PRAKTIK_TINGGI,SENI_TINGGI','GRAFIS_KUAT','Minat praktik + Seni tinggi -> kekuatan grafis.'),
('R12','MINAT_PRAKTIK_TINGGI,HOBI_GAMBAR','GRAFIS_KUAT','Minat praktik + hobi gambar -> kekuatan grafis.'),
('R13','MTK_TINGGI,MINAT_EKONOMI','EKONOMI_KUAT','Matematika tinggi + minat ekonomi -> kekuatan ekonomi.'),
('R14','IPS_TINGGI,MINAT_EKONOMI','EKONOMI_KUAT','IPS tinggi + minat ekonomi -> kekuatan ekonomi.'),
('R15','TEKNIS_KUAT,ORIENTASI_KERJA','SIAP_KERJA_TEKNIS','Kekuatan teknis + orientasi kerja -> siap kejuruan teknis.'),
('R16','EKONOMI_KUAT,MINAT_PRAKTIK_TINGGI','SMK_AKUNTANSI','Ekonomi kuat + praktik -> SMK Akuntansi dan Bisnis.'),
('R17','EKONOMI_KUAT,MINAT_TEORI_TINGGI','SMA_IPS','Ekonomi kuat + teori -> SMA Peminatan IPS.'),
('R18','EKONOMI_KUAT,ORIENTASI_KULIAH','SMA_IPS','Ekonomi kuat + orientasi kuliah -> SMA Peminatan IPS.'),
('R19','SAINS_KUAT,MINAT_TEORI_TINGGI','SMA_IPA','Sains kuat + teori -> SMA Peminatan MIPA.'),
('R20','KOMPUTER_KUAT,ORIENTASI_KERJA','SMK_TKJ','Komputer kuat + orientasi kerja -> SMK TKJ.'),
('R21','GRAFIS_KUAT,ORIENTASI_KERJA','SMK_DKV','Grafis kuat + orientasi kerja -> SMK DKV.'),
('R22','SOSIAL_KUAT,MINAT_TEORI_TINGGI','SMA_IPS','Sosial kuat + teori -> SMA Peminatan IPS.'),
('R23','SAINS_KUAT','SMA_IPA','Sains dominan -> SMA Peminatan MIPA.'),
('R24','SOSIAL_KUAT','SMA_IPS','Sosial dominan -> SMA Peminatan IPS.'),
('R25','BAHASA_KUAT','SMA_BAHASA','Bahasa dominan -> SMA Peminatan Bahasa.'),
('R26','KOMPUTER_KUAT','SMK_TKJ','Komputer dominan -> SMK TKJ.'),
('R27','GRAFIS_KUAT','SMK_DKV','Grafis dominan -> SMK DKV.'),
('R28','EKONOMI_KUAT','SMK_AKUNTANSI','Ekonomi dominan -> SMK Akuntansi dan Bisnis.'),
('R29','SIAP_KERJA_TEKNIS','SMK_TEKNOLOGI','Siap kerja teknis -> SMK Teknik Mesin / Otomotif.'),
('R30','TEKNIS_KUAT','SMK_TEKNOLOGI','Teknis dominan -> SMK Teknik Mesin / Otomotif.')
on conflict (id_aturan) do update set premis = excluded.premis, kesimpulan = excluded.kesimpulan;

insert into public.pertanyaan (kategori, teks, fakta) values
('nilai','Nilai Matematika >= 80','MTK_TINGGI'),
('nilai','Nilai IPA >= 80','IPA_TINGGI'),
('minat','Minat praktik >= 4 dari 5','MINAT_PRAKTIK_TINGGI'),
('minat','Minat teori >= 4 dari 5','MINAT_TEORI_TINGGI'),
('pilihan','Hobi teknis / ngoprek','HOBI_TEKNIS'),
('pilihan','Hobi menggambar / desain','HOBI_GAMBAR');

-- ============================================================================
-- AKSES UNTUK APLIKASI (anon key)
-- Aplikasi memakai anon key, jadi tabel harus: (1) dapat grant untuk role
-- anon, dan (2) Row Level Security aktif + policy yang mengizinkan.
-- jurusan/aturan/pertanyaan: hanya BACA. hasil_konsultasi: ISI + BACA.
-- ============================================================================
grant select on public.jurusan, public.aturan, public.pertanyaan to anon;
grant insert, select on public.hasil_konsultasi to anon;
grant usage, select on sequence public.hasil_konsultasi_id_seq, public.pertanyaan_id_seq to anon;

alter table public.jurusan enable row level security;
alter table public.aturan enable row level security;
alter table public.pertanyaan enable row level security;
alter table public.hasil_konsultasi enable row level security;

create policy "jurusan dibaca publik" on public.jurusan
  for select to anon using (true);
create policy "aturan dibaca publik" on public.aturan
  for select to anon using (true);
create policy "pertanyaan dibaca publik" on public.pertanyaan
  for select to anon using (true);
create policy "hasil boleh diisi publik" on public.hasil_konsultasi
  for insert to anon with check (true);
create policy "hasil dibaca publik" on public.hasil_konsultasi
  for select to anon using (true);
