-- ============================================================
-- SQL SETUP CHO SUPABASE (CHẠY TRONG SUPABASE SQL EDITOR)
-- ============================================================

-- 1. Tạo bảng lưu lời chúc (wishes)
create table if not exists public.wishes (
  id uuid default gen_random_uuid() primary key,
  author text not null,
  role text default 'Bạn bè',
  message text not null,
  color text default '#FFFBEA',
  photo_url text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. Bật Row Level Security (RLS)
alter table public.wishes enable row level security;

-- Cho phép tất cả mọi người xem lời chúc
create policy "Cho phép mọi người xem lời chúc" 
on public.wishes for select 
using (true);

-- Cho phép tất cả mọi người gửi lời chúc
create policy "Cho phép mọi người gửi lời chúc" 
on public.wishes for insert 
with check (true);

-- Cho phép xóa lời chúc (Dành cho Admin)
create policy "Cho phép xóa lời chúc" 
on public.wishes for delete 
using (true);

-- 3. BẬT TÍNH NĂNG REALTIME (ĐỒNG BỘ TỨC THÌ)
alter publication supabase_realtime add table public.wishes;

-- 4. TẠO STORAGE BUCKET LƯU ẢNH (GUESTBOOK-PHOTOS)
-- (Bạn có thể vào mục Storage -> New bucket -> Đặt tên: "guestbook-photos" -> Bật Public bucket)
insert into storage.buckets (id, name, public) 
values ('guestbook-photos', 'guestbook-photos', true)
on conflict (id) do nothing;

create policy "Cho phép mọi người xem ảnh bucket" 
on storage.objects for select 
using (bucket_id = 'guestbook-photos');

create policy "Cho phép mọi người tải ảnh lên bucket" 
on storage.objects for insert 
with check (bucket_id = 'guestbook-photos');
