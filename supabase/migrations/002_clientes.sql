-- ============================================================
-- MIGRACIÓN 002: Clientes
-- Mapeado 1:1 desde ISPCube API GET /api/customers
-- ============================================================

create table if not exists clientes (
  -- Identificación (ISPCube)
  id                          bigint primary key,   -- id de ISPCube (sincronizado)
  ispcube_id                  bigint unique,        -- referencia externa para sync
  code                        text unique not null, -- "003310"
  name                        text not null,        -- "Juan Carlos Gonzalez"
  nickname                    text,

  -- Datos fiscales
  type                        text,                 -- "no_fiscal_invoice" | "invoice"
  tax_situation_id            bigint references tax_situations(id),
  identification_type_id      bigint references identification_types(id),
  doc_number                  text,
  tax_residence               text,
  comercial_activity          text,
  perception_id               bigint references perceptions(id),

  -- Domicilio
  address                     text,
  between_address1            text,
  between_address2            text,
  city_id                     bigint references cities(id),
  lat                         double precision,
  lng                         double precision,
  extra1                      text,
  extra2                      text,

  -- Relaciones comerciales
  entity_id                   bigint references entities(id),    -- entidad de cobro
  collector_id                bigint,                            -- cobrador asignado
  seller_id                   bigint,                            -- vendedor asignado
  business_id                 bigint references businesses(id),
  expiration_type_id          bigint references expiration_types(id),

  -- Configuración de facturación
  auto_bill_sending           boolean default false,
  auto_payment_recipe_sending boolean default false,
  first_expiration_date       integer,              -- día del mes (0 = no configurado)
  second_expiration_date      integer,
  next_month_corresponding_date boolean default false,
  start_date                  date,
  contract                    boolean default false,
  contract_type_id            bigint,
  contract_expiration_date    date,
  apply_late_payment_due      boolean default false,  -- aplicar mora
  apply_reconnection          boolean default false,  -- aplicar cargo por reconexión

  -- Estado financiero
  debt                        numeric(12,2) default 0.00,      -- deuda total
  duedebt                     numeric(12,2) default 0.00,      -- deuda vencida

  -- Estado del servicio
  status                      text default 'enabled',
  -- valores ISPCube: 'enabled' | 'blocked' | 'no_service'
  block                       boolean default false,
  free                        boolean default false,           -- servicio gratuito
  speed_limited               boolean default false,
  enable_date                 timestamptz,
  block_date                  timestamptz,
  temporary                   boolean default false,

  -- Pagos y comisiones
  paycomm                     text,
  paycomm_request_date        timestamptz,
  phonekey                    text,

  -- Identificadores externos
  uuid                        text,

  -- Auditoría
  created_at                  timestamptz default now(),
  updated_at                  timestamptz default now(),
  deleted_at                  timestamptz    -- soft delete (como ISPCube)
);

-- Teléfonos del cliente (relación 1:N)
create table if not exists cliente_phones (
  id          bigserial primary key,
  customer_id bigint not null references clientes(id) on delete cascade,
  number      text not null,
  detail      text,               -- descripción (ej: "celular", "trabajo")
  sms         boolean default false,
  created_at  timestamptz default now(),
  updated_at  timestamptz
);

-- Emails de contacto del cliente (relación 1:N)
create table if not exists cliente_emails (
  id          bigserial primary key,
  customer_id bigint not null references clientes(id) on delete cascade,
  email       text not null,
  created_at  timestamptz default now()
);

-- CBU / CVU para débito automático (relación 1:N)
create table if not exists cliente_cbu (
  id          bigserial primary key,
  customer_id bigint not null references clientes(id) on delete cascade,
  cbu         text not null,
  bank_name   text,
  alias       text,
  active      boolean default true,
  created_at  timestamptz default now()
);

-- Compromisos de pago
create table if not exists compromisos_pago (
  id          bigserial primary key,
  customer_id bigint not null references clientes(id) on delete cascade,
  fecha       date not null,
  monto       numeric(12,2),
  comment     text,
  created_by  uuid references auth.users(id),
  created_at  timestamptz default now()
);

-- Índices para búsquedas frecuentes
create index if not exists idx_clientes_code    on clientes(code);
create index if not exists idx_clientes_status  on clientes(status);
create index if not exists idx_clientes_doc     on clientes(doc_number);
create index if not exists idx_clientes_deleted on clientes(deleted_at) where deleted_at is null;
create index if not exists idx_clientes_city    on clientes(city_id);
create index if not exists idx_phones_customer  on cliente_phones(customer_id);
create index if not exists idx_emails_customer  on cliente_emails(customer_id);

-- Trigger: actualizar updated_at automáticamente
create or replace function update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger trg_clientes_updated_at
  before update on clientes
  for each row execute function update_updated_at();
