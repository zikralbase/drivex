-- ============================================================
-- RLS: BOOKINGS
-- ============================================================
alter table public.bookings enable row level security;

-- Customers can read their own bookings
create policy "Users can view own bookings"
  on public.bookings
  for select
  using (auth.uid() = user_id);

-- Admins can read all bookings
create policy "Admins can view all bookings"
  on public.bookings
  for select
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- Customers can create bookings for themselves
create policy "Users can create own bookings"
  on public.bookings
  for insert
  with check (auth.uid() = user_id);

-- Customers can cancel their own bookings (update status)
create policy "Users can update own bookings"
  on public.bookings
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Admins can update any booking (approve / reject / complete)
create policy "Admins can update all bookings"
  on public.bookings
  for update
  using (
    exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'admin'
    )
  );

-- ============================================================
-- RLS: FAVORITES
-- ============================================================
alter table public.favorites enable row level security;

-- Users see only their own favorites
create policy "Users can view own favorites"
  on public.favorites
  for select
  using (auth.uid() = user_id);

-- Users add their own favorites
create policy "Users can add own favorites"
  on public.favorites
  for insert
  with check (auth.uid() = user_id);

-- Users remove their own favorites
create policy "Users can remove own favorites"
  on public.favorites
  for delete
  using (auth.uid() = user_id);

-- ============================================================
-- RLS: REVIEWS
-- ============================================================
alter table public.reviews enable row level security;

-- Anyone can read reviews (public info on vehicles)
create policy "Reviews are publicly readable"
  on public.reviews
  for select
  using (true);

-- Users can create their own review
create policy "Users can create own reviews"
  on public.reviews
  for insert
  with check (auth.uid() = user_id);

-- Users can update their own review
create policy "Users can update own reviews"
  on public.reviews
  for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Users can delete their own review
create policy "Users can delete own reviews"
  on public.reviews
  for delete
  using (auth.uid() = user_id);