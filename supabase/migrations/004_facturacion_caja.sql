-- ============================================================
-- MIGRACIÓN 004: Facturación y Caja
-- Mapeado desde ISPCube API: /api/bills, /api/cash
-- ============================================================

-- ----------------------------
-- FACTURAS
-- ----------------------------
create table if not exists facturas (
  id                    bigint primary key,       -- id ISPCube
  ispcube_id            bigint unique,
  customer_id           bigint references clientes(id),

  -- Datos del comprobante
  type                  text,                    -- "FA" | "NC" | "ND" | "CX" | "FC"
  number                text,                    -- número de factura
  tal                   integer,                 -- punto de venta
  description           text,

  -- Montos
  subtotal              numeric(12,2) default 0,
  tax_amount            numeric(12,2) default 0,
  total                 numeric(12,2) not null,
  currency_id           bigint references currencies(id),

  -- Vencimientos
  first_due_date        date,
  second_due_date       date,
  first_due_total       numeric(12,2),
  second_due_total      numeric(12,2),

  -- Estado
  canceled              boolean default false,
  monthly_bill          boolean default false,   -- generada por facturación mensual
  
  -- Relaciones
  bill_date             date,
  created_at            timestamptz default now(),
  updated_at            timestamptz default now()
);

-- Ítems de factura
create table if not exists factura_items (
  id            bigserial primary key,
  bill_id       bigint not null references facturas(id) on delete cascade,
  description   text not null,
  quantity      numeric(10,3) default 1,
  unit_price    numeric(12,2) not null,
  tax_id        bigint references taxes(id),
  tax_amount    numeric(12,2) default 0,
  subtotal      numeric(12,2),
  total         numeric(12,2),
  created_at    timestamptz default now()
);

-- ----------------------------
-- CAJA / COBRANZAS
-- ----------------------------
-- (ISPCube: GET /api/cash/cash_list, POST /api/cash/new_cash_movement)
create table if not exists caja (
  id                      bigint primary key,     -- id ISPCube
  ispcube_id              bigint unique,
  uuid                    text unique,            -- UUID de ISPCube para comprobantes

  -- Partes del movimiento
  customer_id             bigint references clientes(id),
  source_id               bigint references entities(id),    -- origen del dinero
  destiny_id              bigint references entities(id),    -- destino del dinero
  user_id                 bigint,                            -- usuario ISPCube que registró
  provider_id             bigint,

  -- Datos del movimiento
  total                   numeric(12,2) not null,
  type                    text,                  -- "CO"=cobranza | "TC"=transferencia | etc.
  comment                 text,
  identifier              text,                  -- referencia externa (ej: nro de transferencia)

  -- Retenciones impositivas
  ret_ganancias           numeric(12,2),
  ret_iibb                numeric(12,2),
  ret_iva                 numeric(12,2),
  ret_sellos              numeric(12,2),
  ret_suss                numeric(12,2),
  ret_rentas              numeric(12,2),
  cash_discount_value     numeric(12,2),

  -- Datos adicionales
  associated_cash         jsonb,
  idReferenciaOperacion   text,                  -- referencia de pago online (MP, etc.)
  auto_convert_bill       boolean default false,
  converted_bill_id       bigint references facturas(id),
  import_file             text,
  url                     text,                  -- URL del comprobante en ISPCube

  -- Fechas
  date                    date,                  -- fecha del movimiento (declarada)
  real_date               date,                  -- fecha real de registración
  real_time               time,

  created_at              timestamptz default now(),
  updated_at              timestamptz default now()
);

-- Extras de facturación (ISPCube: POST /api/extras/new_extra)
create table if not exists extras (
  id              bigint primary key,
  ispcube_id      bigint unique,
  customer_id     bigint references clientes(id),
  code            text,
  description     text not null,
  amount          numeric(12,2) not null,
  currency_id     bigint references currencies(id) default 1,
  months          integer default 1,             -- cantidad de meses
  remaining       integer,                       -- meses restantes
  unlimited       boolean default false,         -- sin límite de tiempo
  finished        boolean default false,
  label           text,
  comment         text,
  operator        text,
  deleted         boolean default false,
  start_date      date,
  created_at      timestamptz default now(),
  updated_at      timestamptz default now()
);

-- Índices
create index if not exists idx_facturas_customer  on facturas(customer_id);
create index if not exists idx_facturas_type      on facturas(type);
create index if not exists idx_facturas_date      on facturas(bill_date);
create index if not exists idx_facturas_canceled  on facturas(canceled);
create index if not exists idx_caja_customer      on caja(customer_id);
create index if not exists idx_caja_date          on caja(date);
create index if not exists idx_caja_type          on caja(type);
create index if not exists idx_extras_customer    on extras(customer_id);

-- Triggers
create trigger trg_facturas_updated_at
  before update on facturas
  for each row execute function update_updated_at();

create trigger trg_caja_updated_at
  before update on caja
  for each row execute function update_updated_at();
