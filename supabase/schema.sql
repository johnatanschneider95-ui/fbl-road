-- Executar no projeto Supabase exclusivo da FBL ROAD.
create table if not exists public.orders (
 id uuid primary key default gen_random_uuid(),
 customer_name text not null,
 customer_email text not null,
 customer_phone text,
 customer_document text,
 shipping_address jsonb,
 subtotal_cents bigint not null check (subtotal_cents >= 0),
 shipping_cents bigint not null check (shipping_cents >= 0),
 total_cents bigint not null check (total_cents = subtotal_cents + shipping_cents),
 total_weight_kg numeric not null check (total_weight_kg > 0),
 payment_method text not null default 'credit_card' check (payment_method = 'credit_card'),
 payment_status text not null default 'pending',
 installments integer not null default 1 check (installments between 1 and 12),
 pagarme_order_id text unique,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.order_items (
 id uuid primary key default gen_random_uuid(),
 order_id uuid not null references public.orders(id) on delete cascade,
 product_id text not null,
 product_name text not null,
 sale_format text not null check (sale_format in ('unit','lot')),
 quantity integer not null check (quantity > 0),
 units_per_package integer not null check (units_per_package > 0),
 package_weight_kg numeric not null check (package_weight_kg > 0),
 unit_price_cents bigint not null check (unit_price_cents >= 0),
 total_price_cents bigint not null check (total_price_cents = unit_price_cents * quantity),
 created_at timestamptz not null default now()
);
create index if not exists fbl_order_items_order_idx on public.order_items(order_id);
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
revoke all on public.orders, public.order_items from anon, authenticated;
grant select, insert, update, delete on public.orders, public.order_items to service_role;
