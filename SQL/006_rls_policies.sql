-- ============================================================
-- MIGRACIÓN 006: Row Level Security (RLS)
-- Políticas de seguridad por rol
-- ============================================================

-- Habilitar RLS en todas las tablas
alter table clientes                  enable row level security;
alter table cliente_phones            enable row level security;
alter table cliente_emails            enable row level security;
alter table cliente_cbu               enable row level security;
alter table compromisos_pago          enable row level security;
alter table nodos                     enable row level security;
alter table planes                    enable row level security;
alter table conexiones                enable row level security;
alter table conexion_provisioning_logs enable row level security;
alter table address_lists             enable row level security;
alter table ip_pools                  enable row level security;
alter table ftth_boxes                enable row level security;
alter table facturas                  enable row level security;
alter table factura_items             enable row level security;
alter table caja                      enable row level security;
alter table extras                    enable row level security;
alter table tickets                   enable row level security;
alter table ticket_items              enable row level security;
alter table ispcube_users             enable row level security;

-- Catálogos: lectura pública para usuarios autenticados
alter table tax_situations            enable row level security;
alter table identification_types      enable row level security;
alter table cities                    enable row level security;
alter table businesses                enable row level security;
alter table entities                  enable row level security;
alter table currencies                enable row level security;
alter table taxes                     enable row level security;
alter table ticket_areas              enable row level security;
alter table ticket_statuses           enable row level security;
alter table ticket_priorities         enable row level security;
alter table ticket_categories         enable row level security;

-- ============================================================
-- HELPER: función para obtener el rol del usuario actual
-- ============================================================
create or replace function get_user_role()
returns text as $$
  select coalesce(
    (auth.jwt() ->> 'user_role'),
    'viewer'
  );
$$ language sql stable security definer;

-- ============================================================
-- POLÍTICAS: Catálogos (solo lectura para todos los autenticados)
-- ============================================================
create policy "Catálogos visibles para autenticados"
  on tax_situations for select
  to authenticated using (true);

create policy "Catálogos visibles para autenticados"
  on identification_types for select
  to authenticated using (true);

create policy "Catálogos visibles para autenticados"
  on cities for select
  to authenticated using (true);

create policy "Catálogos visibles para autenticados"
  on businesses for select
  to authenticated using (true);

create policy "Catálogos visibles para autenticados"
  on entities for select
  to authenticated using (true);

create policy "Catálogos visibles para autenticados"
  on currencies for select
  to authenticated using (true);

create policy "Catálogos visibles para autenticados"
  on taxes for select
  to authenticated using (true);

create policy "Ticket catálogos visibles"
  on ticket_areas for select to authenticated using (true);

create policy "Ticket catálogos visibles"
  on ticket_statuses for select to authenticated using (true);

create policy "Ticket catálogos visibles"
  on ticket_priorities for select to authenticated using (true);

create policy "Ticket catálogos visibles"
  on ticket_categories for select to authenticated using (true);

-- ============================================================
-- POLÍTICAS: Clientes
-- ============================================================

-- Ver clientes: todos los autenticados pueden ver
create policy "Ver clientes"
  on clientes for select
  to authenticated
  using (deleted_at is null);

-- Insertar: solo admin y operador
create policy "Insertar clientes"
  on clientes for insert
  to authenticated
  with check (get_user_role() in ('admin', 'operador'));

-- Actualizar: solo admin y operador
create policy "Actualizar clientes"
  on clientes for update
  to authenticated
  using (get_user_role() in ('admin', 'operador'));

-- Tablas relacionadas a clientes: hereda los mismos permisos
create policy "Ver phones"
  on cliente_phones for select to authenticated using (true);
create policy "Gestionar phones"
  on cliente_phones for all to authenticated
  using (get_user_role() in ('admin', 'operador'))
  with check (get_user_role() in ('admin', 'operador'));

create policy "Ver emails"
  on cliente_emails for select to authenticated using (true);
create policy "Gestionar emails"
  on cliente_emails for all to authenticated
  using (get_user_role() in ('admin', 'operador'))
  with check (get_user_role() in ('admin', 'operador'));

create policy "Ver CBU"
  on cliente_cbu for select to authenticated using (true);

-- ============================================================
-- POLÍTICAS: Red (Nodos, Planes, Conexiones)
-- ============================================================

create policy "Ver nodos"
  on nodos for select to authenticated using (true);
create policy "Gestionar nodos"
  on nodos for all to authenticated
  using (get_user_role() = 'admin')
  with check (get_user_role() = 'admin');

create policy "Ver planes"
  on planes for select to authenticated using (active = true);
create policy "Gestionar planes"
  on planes for all to authenticated
  using (get_user_role() in ('admin', 'operador'))
  with check (get_user_role() in ('admin', 'operador'));

create policy "Ver conexiones"
  on conexiones for select to authenticated
  using (deleted_at is null);
create policy "Gestionar conexiones"
  on conexiones for all to authenticated
  using (get_user_role() in ('admin', 'operador'))
  with check (get_user_role() in ('admin', 'operador'));

create policy "Ver logs provisioning"
  on conexion_provisioning_logs for select to authenticated using (true);

create policy "Ver address lists"
  on address_lists for select to authenticated using (true);
create policy "Gestionar address lists"
  on address_lists for all to authenticated
  using (get_user_role() = 'admin')
  with check (get_user_role() = 'admin');

create policy "Ver ip pools"
  on ip_pools for select to authenticated using (true);

-- ============================================================
-- POLÍTICAS: Facturación
-- ============================================================

create policy "Ver facturas"
  on facturas for select to authenticated using (true);
create policy "Gestionar facturas"
  on facturas for all to authenticated
  using (get_user_role() in ('admin', 'facturador'))
  with check (get_user_role() in ('admin', 'facturador'));

create policy "Ver items factura"
  on factura_items for select to authenticated using (true);

create policy "Ver caja"
  on caja for select to authenticated using (true);
create policy "Registrar movimientos caja"
  on caja for insert to authenticated
  with check (get_user_role() in ('admin', 'operador', 'cajero'));

-- ============================================================
-- POLÍTICAS: Tickets
-- ============================================================

create policy "Ver tickets"
  on tickets for select to authenticated
  using (deleted_at is null);
create policy "Crear tickets"
  on tickets for insert to authenticated
  with check (get_user_role() in ('admin', 'operador', 'tecnico'));
create policy "Actualizar tickets"
  on tickets for update to authenticated
  using (get_user_role() in ('admin', 'operador', 'tecnico'));

create policy "Ver ticket items"
  on ticket_items for select to authenticated
  using (deleted_at is null and (internal = false or get_user_role() in ('admin', 'operador')));
create policy "Agregar notas ticket"
  on ticket_items for insert to authenticated
  with check (get_user_role() in ('admin', 'operador', 'tecnico'));

-- ============================================================
-- POLÍTICAS: Usuarios ISPCube
-- ============================================================
create policy "Ver usuarios ISPCube"
  on ispcube_users for select to authenticated using (true);
create policy "Gestionar usuarios ISPCube"
  on ispcube_users for all to authenticated
  using (get_user_role() = 'admin')
  with check (get_user_role() = 'admin');
