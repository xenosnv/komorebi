# Komorebi

**Komorebi** adalah aplikasi mobile berbasis **Flutter** berupa papan pesan anonim (*safe space*) untuk berbagi cerita singkat dan saling menguatkan tanpa risiko komentar negatif. Antarmuka dirancang dengan nuansa tenang dan hangat (gradasi *sage-cream*) serta dilengkapi maskot interaktif **baby fox** berbasis SVG dinamis.

## Teknologi yang Digunakan
- **Frontend:** Flutter (Dart)
- **State Management:** Riverpod
- **Backend & Database:** Supabase (PostgreSQL)
- **Penyimpanan Lokal:** SharedPreferences (toggle reaksi anti-spam per perangkat)
- **Konfigurasi Environment:** `flutter_dotenv`

## Fitur Utama
- **Maskot Interaktif (Baby Fox SVG):** Animasi *idle* (napas, kedip, menguap), reaksi saat di-tap, dan perubahan ekspresi sesuai filter *mood*.
- **Pemantik Harian (Daily Prompt):** Pertanyaan reflektif yang berganti setiap hari untuk membantu pengguna memulai cerita.
- **Filter Mood & Mood Pulse:** Chip filter *mood* horizontal disertai ringkasan suasana hati dominan hari ini.
- **Reaksi Empati Anti-Spam:** Pilihan reaksi **Hangat**, **Relate**, dan **Semangat** dengan mekanisme *toggle* 1 kali per perangkat per pesan.
- **Balasan Cepat Preset (Quick Encouragement):** Pilihan kalimat penyemangat siap pakai untuk menjaga ruang tetap positif.
- **Baca Pesan Acak:** Memunculkan satu pesan lama secara acak sebagai bacaan hangat.

## Setup Lokal

### 1. Clone Repository
```bash
git clone [https://github.com/xenosnv/komorebi.git](https://github.com/xenosnv/komorebi.git)
cd komorebi
flutter pub get
```

### 2. Konfigurasi `.env`
Salin file `.env.example` menjadi `.env`, lalu isi dengan kredensial project Supabase kamu:
```env
SUPABASE_URL=[https://your-project-id.supabase.co](https://your-project-id.supabase.co)
SUPABASE_ANON_KEY=your-anon-key
```

### 3. Setup Tabel Supabase
Jalankan query berikut di **SQL Editor** Supabase:

```sql
create table if not exists komorebi_notes (
  id uuid default gen_random_uuid() primary key,
  content text not null,
  mood text not null,
  reactions jsonb default '{"hangat": 0, "relate": 0, "semangat": 0}'::jsonb,
  encouragements jsonb default '[]'::jsonb,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Izin baca, tambah, dan update anonim untuk demo
alter table komorebi_notes enable row level security;

create policy "Allow public read" on komorebi_notes
  for select using (true);

create policy "Allow public insert" on komorebi_notes
  for insert with check (true);

create policy "Allow public update" on komorebi_notes
  for update using (true) with check (true);
```

### 4. Jalankan Aplikasi
```bash
flutter run
```
