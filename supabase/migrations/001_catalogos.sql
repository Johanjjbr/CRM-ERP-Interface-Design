-- ============================================================
-- MIGRACIÓN 001: Catálogos / Tablas de Referencia
-- Basado en ISPCube API (Postman Collection)
-- ============================================================

-- Situaciones impositivas (IVA: Consumidor Final, Responsable Inscripto, etc.)
create table if not exists tax_situations (
  id          bigint primary key,           -- viene de ISPCube tax_situation_id
  name        text not null,
  created_at  timestamptz default now()
);

-- Tipos de identificación (DNI, CUIL, CUIT, Pasaporte, etc.)
create table if not exists identification_types (
  id          bigint primary key,           -- viene de ISPCube identification_type_id
  name        text not null,
  created_at  timestamptz default now()
);

-- Ciudades / localidades
create table if not exists cities (
  id          bigint primary key,           -- viene de ISPCube city_id
  name        text not null,
  province    text,
  postal_code text,
  created_at  timestamptz default now(),
  updated_at  timestamptz
);

-- Empresas / negocios del ISP
create table if not exists businesses (
  id          bigint primary key,           -- viene de ISPCube business_id
  name        text not null,
  created_at  timestamptz default now()
);

-- Entidades de cobro (Caja, Banco, Mercado Pago, etc.)
create table if not exists entities (
  id                bigint primary key,     -- viene de ISPCube entity_id
  name              text not null,
  comment           text,
  oldcode           text,
  send              boolean default false,
  receive           boolean default false,
  bank              boolean default false,
  paymethod         boolean default false,
  editable          boolean default true,
  enabled           boolean default true,
  account_id        bigint,
  system_created    boolean default false,
  cash_resume       boolean default false,
  selected_default  boolean default false,
  created_at        timestamptz default now(),
  updated_at        timestamptz
);

-- Tipos de vencimiento
create table if not exists expiration_types (
  id          bigint primary key,
  name        text not null,
  created_at  timestamptz default now()
);

-- Percepciones impositivas
create table if not exists perceptions (
  id          bigint primary key,
  name        text not null,
  created_at  timestamptz default now()
);

-- Monedas
create table if not exists currencies (
  id          bigint primary key,           -- viene de ISPCube currency_id
  name        text not null,
  symbol      text,
  created_at  timestamptz default now()
);

-- Impuestos (IVA 21%, 10.5%, 27%, etc.)
create table if not exists taxes (
  id          bigint primary key,           -- viene de ISPCube tax_id
  name        text not null,
  percentage  numeric(5,2),
  created_at  timestamptz default now()
);

-- Datos de seed básicos
insert into identification_types (id, name) values
  (7, 'DNI'), (1, 'CUIL'), (2, 'CUIT'), (3, 'Pasaporte'), (4, 'CI')
on conflict (id) do nothing;

insert into tax_situations (id, name) values
  (1, 'Responsable Inscripto'),
  (2, 'Monotributista'),
  (3, 'Exento'),
  (4, 'Consumidor Final'),
  (5, 'No Responsable')
on conflict (id) do nothing;

insert into currencies (id, name, symbol) values
  (1, 'Pesos Argentinos', '$'),
  (2, 'Dólares', 'USD')
on conflict (id) do nothing;
