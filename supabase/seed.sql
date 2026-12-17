-- ============================================================================
-- SEED DATA: PENCATAT KESEHATAN HARIAN (CPMK 04 - PAKET 5)
-- Catatan: Pastikan sudah ada minimal 1 user terdaftar di Supabase Auth
-- sebelum menjalankan script ini di Supabase SQL Editor.
-- ============================================================================

insert into public.kesehatan (
  user_id,
  tanggal,
  berat_kg,
  tinggi_cm,
  sistolik,
  diastolik,
  jam_tidur,
  catatan
)
select
  u.id,
  v.tanggal,
  v.berat_kg,
  v.tinggi_cm,
  v.sistolik,
  v.diastolik,
  v.jam_tidur,
  v.catatan
from (
  select id
  from auth.users
  order by created_at asc
  limit 1
) u
cross join (
  values
    (current_date - interval '14 days', 68.50, 170.00, 118, 76, 7.5, 'Olahraga lari pagi 30 menit'),
    (current_date - interval '13 days', 68.20, 170.00, 120, 78, 7.0, 'Kondisi badan cukup fit'),
    (current_date - interval '12 days', 68.00, 170.00, 122, 80, 6.5, 'Begadang mengerjakan tugas kuliah'),
    (current_date - interval '10 days', 67.80, 170.00, 116, 75, 8.0, 'Tidur cukup, makan teratur'),
    (current_date - interval '9 days',  67.60, 170.00, 125, 82, 6.0, 'Agak lelah setelah praktikum'),
    (current_date - interval '7 days',  67.40, 170.00, 119, 77, 7.5, 'Jalan santai sore hari'),
    (current_date - interval '6 days',  67.30, 170.00, 132, 85, 5.5, 'Kurang tidur, tekanan darah sedikit naik'),
    (current_date - interval '4 days',  67.00, 170.00, 118, 76, 8.0, 'Minum air putih lebih banyak'),
    (current_date - interval '2 days',  66.80, 170.00, 115, 74, 7.5, 'Bersepeda keliling kampus'),
    (current_date - interval '1 days',  66.50, 170.00, 117, 75, 8.0, 'Berat badan mulai stabil'),
    (current_date,                      66.40, 170.00, 116, 74, 7.5, 'Kondisi sehat dan bugar')
) as v(tanggal, berat_kg, tinggi_cm, sistolik, diastolik, jam_tidur, catatan)
on conflict (user_id, tanggal) do nothing;
