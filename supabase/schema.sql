-- SERENVIA Supabase schema. Run the entire file in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text not null,
  description text not null,
  price numeric(10,2) not null check (price > 0),
  image_url text not null,
  featured boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','customer')) default 'customer'
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  total numeric(10,2) not null default 0,
  status text not null default 'pending' check (status in ('pending','processing','completed','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(10,2) not null check (unit_price > 0)
);

create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  subject text not null,
  message text not null,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.user_roles where user_id = auth.uid() and role = 'admin'); $$;

alter table public.products enable row level security;
alter table public.user_roles enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.contact_messages enable row level security;

drop policy if exists "Public can read active products" on public.products;
create policy "Public can read active products" on public.products for select using (active = true or public.is_admin());
drop policy if exists "Admins manage products" on public.products;
create policy "Admins manage products" on public.products for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Users read own role" on public.user_roles;
create policy "Users read own role" on public.user_roles for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists "Admins manage roles" on public.user_roles;
create policy "Admins manage roles" on public.user_roles for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Users read own orders" on public.orders;
create policy "Users read own orders" on public.orders for select to authenticated using (user_id = auth.uid() or public.is_admin());
drop policy if exists "Admins update orders" on public.orders;
create policy "Admins update orders" on public.orders for update to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Users read own order items" on public.order_items;
create policy "Users read own order items" on public.order_items for select to authenticated using (
  exists(select 1 from public.orders o where o.id = order_id and (o.user_id = auth.uid() or public.is_admin()))
);
drop policy if exists "Admins manage order items" on public.order_items;
create policy "Admins manage order items" on public.order_items for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Anyone can send contact message" on public.contact_messages;
create policy "Anyone can send contact message" on public.contact_messages for insert to anon, authenticated with check (
  length(trim(name)) between 2 and 100 and length(trim(email)) between 5 and 254
  and length(trim(subject)) between 2 and 160 and length(trim(message)) between 5 and 5000
);
drop policy if exists "Admins read contact messages" on public.contact_messages;
create policy "Admins read contact messages" on public.contact_messages for select to authenticated using (public.is_admin());

create or replace function public.place_order(items jsonb)
returns uuid language plpgsql security definer set search_path = public
as $$
declare
  new_order_id uuid;
  calculated_total numeric(10,2) := 0;
  item jsonb;
  product_row public.products%rowtype;
  item_qty integer;
begin
  if auth.uid() is null then raise exception 'Sipariş için giriş yapmalısınız.'; end if;
  if jsonb_typeof(items) <> 'array' or jsonb_array_length(items) = 0 then raise exception 'Sepet boş.'; end if;
  if jsonb_array_length(items) > 30 then raise exception 'Sepet ürün sınırını aştı.'; end if;

  insert into public.orders(user_id,total,status) values(auth.uid(),0,'pending') returning id into new_order_id;

  for item in select * from jsonb_array_elements(items) loop
    item_qty := (item->>'quantity')::integer;
    if item_qty < 1 or item_qty > 50 then raise exception 'Geçersiz ürün adedi.'; end if;
    select * into product_row from public.products where id = (item->>'product_id')::uuid and active = true for share;
    if not found then raise exception 'Ürün bulunamadı veya satışta değil.'; end if;
    calculated_total := calculated_total + product_row.price * item_qty;
    insert into public.order_items(order_id,product_id,product_name,quantity,unit_price)
      values(new_order_id,product_row.id,product_row.name,item_qty,product_row.price);
  end loop;

  update public.orders set total = calculated_total where id = new_order_id;
  return new_order_id;
end;
$$;
revoke all on function public.place_order(jsonb) from public;
grant execute on function public.place_order(jsonb) to authenticated;

grant select on public.products to anon, authenticated;
grant insert,update,delete on public.products to authenticated;
grant select on public.user_roles to authenticated;
grant select,update on public.orders to authenticated;
grant select on public.order_items to authenticated;
grant insert on public.contact_messages to anon,authenticated;
grant select on public.contact_messages to authenticated;

-- After creating your account, replace the email below with your own login email
-- and run this statement once to grant yourself admin access:
-- insert into public.user_roles(user_id, role)
-- select id, 'admin' from auth.users where email = 'YOUR_EMAIL@example.com'
-- on conflict (user_id) do update set role = 'admin';
