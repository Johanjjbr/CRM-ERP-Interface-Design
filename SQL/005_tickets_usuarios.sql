-- ============================================================
-- MIGRACIÓN 005: Tickets y Usuarios
-- Mapeado desde ISPCube API: /api/tickets, /api/users
-- ============================================================

-- ----------------------------
-- CATÁLOGOS DE TICKETS
-- ----------------------------

create table if not exists ticket_areas (
  id          bigint primary key,               -- id ISPCube
  name        text not null,                   -- "Soporte Tecnico", "Ventas", etc.
  created_at  timestamptz default now(),
  updated_at  timestamptz
);

create table if not exists ticket_statuses (
  id          bigint primary key,
  name        text not null,                   -- "Abierto", "En proceso", "Cerrado"
  color       text,                            -- color hex para badges
  oldcode     text,
  created_at  timestamptz default now(),
  updated_at  timestamptz
);

create table if not exists ticket_priorities (
  id          bigint primary key,
  name        text not null,                   -- "Baja", "Normal", "Alta", "Urgente"
  color       text,
  created_at  timestamptz default now(),
  updated_at  timestamptz
);

-- Categorías / Asuntos (ISPCube: ticket_category)
create table if not exists ticket_categories (
  id              bigint primary key,
  name            text not null,              -- "Reparaciones Cableado", "Instalación"
  comment         text,
  amount          numeric(12,2) default 0,   -- precio del servicio si aplica
  color           text,
  colortext       text,
  view_customer   boolean default false,     -- visible en portal del cliente
  ticketarea_id   bigint references ticket_areas(id),
  discontinued    boolean default false,
  cat_op          boolean default false,
  oldcode         text,
  created_at      timestamptz default now(),
  updated_at      timestamptz
);

-- Seed de valores por defecto
insert into ticket_statuses (id, name, color) values
  (1, 'Abierto',    '#EAB308'),
  (2, 'En proceso', '#3B82F6'),
  (3, 'Resuelto',   '#22C55E'),
  (4, 'Cerrado',    '#6B7280'),
  (5, 'Rechazado',  '#EF4444')
on conflict (id) do nothing;

insert into ticket_priorities (id, name, color) values
  (1, 'Baja',    '#6B7280'),
  (2, 'Normal',  '#3B82F6'),
  (3, 'Alta',    '#EF4444'),
  (4, 'Urgente', '#DC2626')
on conflict (id) do nothing;

-- ----------------------------
-- TICKETS
-- ----------------------------
create table if not exists tickets (
  id                  bigint primary key,         -- id ISPCube sincronizado
  ispcube_id          bigint unique,
  oldcode             text,

  -- Relaciones principales
  customer_id         bigint references clientes(id),
  connection_id       bigint references conexiones(id),
  ticket_area_id      bigint references ticket_areas(id),
  ticket_category_id  bigint references ticket_categories(id),
  ticket_priority_id  bigint references ticket_priorities(id),
  ticket_status_id    bigint references ticket_statuses(id),

  -- Usuarios involucrados (IDs de ISPCube — no auth.users)
  user_id             bigint,                     -- usuario que creó el ticket
  assigned_user_id    bigint,                     -- técnico asignado

  -- Datos del ticket
  price               numeric(12,2) default 0,   -- costo de la visita/servicio
  visit_date          date,
  visit_time_start    time,
  visit_time_end      time,

  -- Auditoría
  created_at          timestamptz default now(),
  updated_at          timestamptz default now(),
  deleted_at          timestamptz
);

-- Ítems / Notas del ticket (historial de actividad)
create table if not exists ticket_items (
  id            bigint primary key,               -- id ISPCube
  ispcube_id    bigint unique,
  ticket_id     bigint not null references tickets(id) on delete cascade,
  user_id       bigint,                           -- usuario ISPCube que escribió
  customer_id   bigint references clientes(id),  -- si lo escribió el cliente
  content       text not null,
  internal      boolean default false,            -- nota interna (no visible al cliente)
  created_at    timestamptz default now(),
  updated_at    timestamptz,
  deleted_at    timestamptz
);

-- ----------------------------
-- USUARIOS (ISPCube operators)
-- ----------------------------
-- Nota: estos son los usuarios de ISPCube, mapeados para referencia.
-- La autenticación real del CRM usa Supabase Auth (auth.users).
create table if not exists ispcube_users (
  id                    bigint primary key,       -- id de ISPCube
  name                  text not null,
  username              text unique,
  rol                   text,                    -- "Director", "Operador", etc.
  email                 text,
  send_mail             boolean default false,
  tickets_filter        boolean default false,
  entity_cash           bigint,
  calendar              boolean default false,
  no_tickets_closed     boolean default false,
  cash_filter           boolean default false,
  create_nc_and_extras  boolean default false,

  -- Vínculo con auth.users de Supabase (opcional)
  supabase_user_id      uuid references auth.users(id),

  created_at            timestamptz default now(),
  updated_at            timestamptz
);

-- Índices
create index if not exists idx_tickets_customer   on tickets(customer_id);
create index if not exists idx_tickets_status     on tickets(ticket_status_id);
create index if not exists idx_tickets_assigned   on tickets(assigned_user_id);
create index if not exists idx_tickets_created    on tickets(created_at desc);
create index if not exists idx_tickets_deleted    on tickets(deleted_at) where deleted_at is null;
create index if not exists idx_ticket_items_ticket on ticket_items(ticket_id);

-- Triggers
create trigger trg_tickets_updated_at
  before update on tickets
  for each row execute function update_updated_at();
