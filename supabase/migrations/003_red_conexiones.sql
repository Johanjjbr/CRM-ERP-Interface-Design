-- ============================================================
-- MIGRACIÓN 003: Red — Nodos, Planes y Conexiones
-- Mapeado desde ISPCube API: /api/nodes, /api/plans, /api/connections
-- ============================================================

-- ----------------------------
-- NODOS (Routers / OLTs)
-- ----------------------------
create table if not exists nodos (
  id                      bigint primary key,       -- id ISPCube sincronizado
  ispcube_id              bigint unique,
  code                    text,                     -- "Node1"
  ip                      inet not null,            -- IP pública del router
  local_ip                inet,
  remote_ip               inet,
  port                    integer default 8728,     -- puerto API MikroTik
  dns                     inet,
  "user"                  text,                     -- usuario API MikroTik
  pass                    text,                     -- password (cifrado en Edge Function)

  -- Tipo de nodo y capacidades
  type                    text default 'Mikrotik',
  -- valores: 'Mikrotik' | 'SmartOLT' | 'Huawei' | 'ZTE' | 'AP'
  ver                     text,                     -- versión firmware "v6.43"
  pppoe                   boolean default false,
  hostspot                boolean default false,
  integration             boolean default false,    -- integración activa con ISPCube
  ap                      boolean default false,    -- es un punto de acceso

  -- Configuración MikroTik
  mk_queue_target_type    text default 'target',    -- "target" | "src-address"
  mk_validation_type      text,
  addlist_id              bigint,                   -- address-list de corte
  addlist_id2             bigint,

  -- Configuración SmartOLT (GPON)
  smart_olt_apikey        text,
  smart_olt_profile_down  text,
  smart_olt_profile_up    text,
  smart_olt_vlan          text,

  -- Metadata
  status                  boolean default true,     -- 1=activo, 0=inactivo
  next_check              timestamptz,
  comment                 text,
  address                 text,
  lat                     double precision,
  lng                     double precision,
  shapes                  text,
  shapes_color            text,
  tags_ids                jsonb default '[]',

  created_at              timestamptz default now(),
  updated_at              timestamptz default now()
);

-- ----------------------------
-- PLANES DE SERVICIO
-- ----------------------------
create table if not exists planes (
  id                      bigint primary key,       -- id ISPCube sincronizado
  ispcube_id              bigint unique,
  code                    text unique,              -- "000003"
  name                    text not null,            -- "INTERNET PYME 30MB"

  -- Precios
  price                   numeric(12,2),
  currency_id             bigint references currencies(id) default 1,
  tax_id                  bigint references taxes(id),

  -- Velocidades (en Kbps — así los guarda ISPCube)
  speeddown               integer,                 -- 30720 = 30Mbps
  speedup                 integer,
  burstlimit              integer default 0,
  burstthreshold          integer default 0,
  bursttime               integer default 0,
  limit_at                integer default 0,        -- velocidad garantizada
  priority                integer default 8,        -- 1=máxima, 8=mínima (MikroTik)

  -- Tipo de conexión
  pppoe                   boolean default false,
  radius                  boolean default false,
  hotspot                 boolean default false,

  -- Configuración avanzada MikroTik
  profile                 text,                    -- nombre de perfil en MikroTik
  parent                  text,                    -- queue tree parent

  -- Límite de tráfico (0 = ilimitado)
  total_traffic_limit     numeric(15,4) default 0,
  post_limit_plan_id      bigint,                  -- plan al agotar cuota

  -- Configuración Huawei OLT
  huawei_sport            text,
  huawei_lineProf         text,
  huawei_srvProf          text,
  huawei_lineProf_epon    text,
  huawei_srvProf_epon     text,
  huawei_policy           text,

  -- Configuración ZTE OLT
  zte_commands            text,
  zte_profileup           text,
  zte_profiledown         text,
  zte_vlan                text,

  -- Configuraciones adicionales
  cycle                   integer default 1,        -- ciclo de facturación en meses
  prepaid                 boolean default false,
  type1                   text,
  type2                   text,
  quantity                integer,
  go_turner               text,
  message                 text,
  addlist_id              bigint,                  -- address-list asociado

  tags_ids                jsonb default '[]',
  active                  boolean default true,

  created_at              timestamptz default now(),
  updated_at              timestamptz default now()
);

-- ----------------------------
-- CONEXIONES (cliente ↔ nodo ↔ plan)
-- ----------------------------
create table if not exists conexiones (
  id                      bigint primary key,       -- id ISPCube sincronizado
  ispcube_id              bigint unique,
  customer_id             bigint not null references clientes(id),
  node_id                 bigint references nodos(id),
  plan_id                 bigint references planes(id),

  -- Credenciales PPPoE / RADIUS
  username                text,                    -- usuario PPPoE (login en RADIUS)
  password                text,                    -- password PPPoE

  -- Red
  ip_address              inet,                    -- IP fija asignada (null=dinámica)
  mac_address             macaddr,                 -- MAC del equipo del cliente
  ipv6                    text,

  -- Estado
  status                  text default 'active',
  -- valores ISPCube: 'active' | 'blocked' | 'suspended' | 'no_service'
  speed_limited           boolean default false,

  -- DHCP / PPPoE específico
  dhcp_pool               text,                    -- nombre del pool DHCP en MikroTik
  pppoe_profile           text,                    -- perfil PPPoE aplicado

  -- Fibra óptica (GPON/FTTH)
  onu_serial              text,                    -- serial ONU/ONT
  onu_mac                 macaddr,
  olt_port                text,                    -- puerto OLT (ej: "0/1/3")
  ftth_box_id             bigint,                  -- referencia a caja FTTH

  -- Geolocalización
  lat                     double precision,
  lng                     double precision,

  -- Fechas
  start_date              date,
  end_date                date,

  -- Auditoría
  created_at              timestamptz default now(),
  updated_at              timestamptz default now(),
  deleted_at              timestamptz
);

-- Logs de movimientos de aprovisionamiento
-- (ISPCube: GET /api/connections/connections_provisioning_logs)
create table if not exists conexion_provisioning_logs (
  id              bigserial primary key,
  connection_id   bigint references conexiones(id),
  action          text not null,        -- 'enable' | 'block' | 'speed_change' | 'delete'
  old_status      text,
  new_status      text,
  old_plan_id     bigint,
  new_plan_id     bigint,
  triggered_by    text,                 -- 'system' | 'user' | 'ispcube'
  user_id         uuid references auth.users(id),
  payload         jsonb,               -- datos adicionales del evento
  created_at      timestamptz default now()
);

-- Address Lists (para MikroTik — ISPCube: sección "Gestión de Red > Configuración")
create table if not exists address_lists (
  id          bigserial primary key,
  name        text not null,
  network     cidr not null,           -- ej: "10.6.0.0/16"
  comment     text,
  created_at  timestamptz default now()
);

-- IP Pools de RADIUS
create table if not exists ip_pools (
  id          bigserial primary key,
  name        text not null,
  network     cidr not null,
  gateway     inet,
  dns1        inet,
  dns2        inet,
  dns3        inet,
  lease_time  interval default '1 day',
  netmask     inet,
  active      boolean default true,
  created_at  timestamptz default now()
);

-- Cajas FTTH (ISPCube: GET /api/ftth/ftth_boxes_list)
create table if not exists ftth_boxes (
  id          bigint primary key,
  ispcube_id  bigint unique,
  name        text,
  address     text,
  lat         double precision,
  lng         double precision,
  node_id     bigint references nodos(id),
  capacity    integer,
  created_at  timestamptz default now(),
  updated_at  timestamptz
);

-- Índices
create index if not exists idx_conexiones_customer  on conexiones(customer_id);
create index if not exists idx_conexiones_node      on conexiones(node_id);
create index if not exists idx_conexiones_plan      on conexiones(plan_id);
create index if not exists idx_conexiones_status    on conexiones(status);
create index if not exists idx_conexiones_username  on conexiones(username);
create index if not exists idx_conexiones_ip        on conexiones(ip_address);
create index if not exists idx_conexiones_deleted   on conexiones(deleted_at) where deleted_at is null;
create index if not exists idx_planes_active        on planes(active) where active = true;
create index if not exists idx_nodos_status         on nodos(status) where status = true;

-- Triggers updated_at
create trigger trg_nodos_updated_at
  before update on nodos
  for each row execute function update_updated_at();

create trigger trg_planes_updated_at
  before update on planes
  for each row execute function update_updated_at();

create trigger trg_conexiones_updated_at
  before update on conexiones
  for each row execute function update_updated_at();
