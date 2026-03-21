# Ciudad Fibra CRM/ERP — Backend

Backend completo para el CRM/ERP de ISP, construido sobre **Supabase** y conectado
a la API de **ISPCube**.

---

## Stack

| Capa               | Tecnología                        |
|--------------------|-----------------------------------|
| Base de datos      | PostgreSQL (Supabase)             |
| Autenticación      | Supabase Auth (JWT + roles)       |
| API REST           | Supabase PostgREST (auto)         |
| Tiempo real        | Supabase Realtime                 |
| Lógica de negocio  | Supabase Edge Functions (Deno)    |
| Fuente de datos    | ISPCube API                       |

---

## Estructura del proyecto

```
supabase/
  migrations/
    001_catalogos.sql          — Tablas de referencia (ciudades, tipos doc, impuestos)
    002_clientes.sql           — Clientes, teléfonos, emails, CBU
    003_red_conexiones.sql     — Nodos, Planes, Conexiones, FTTH, IP Pools
    004_facturacion_caja.sql   — Facturas, Caja, Extras
    005_tickets_usuarios.sql   — Tickets y usuarios ISPCube
    006_rls_policies.sql       — Row Level Security por roles

  functions/
    ispcube-sync/index.ts      — Sincronización con ISPCube API

src/lib/supabase/
  types.ts                     — Tipos TypeScript del schema
  client.ts                    — Cliente Supabase + queries del frontend
```

---

## Paso 1: Crear el proyecto en Supabase

1. Ir a https://supabase.com/dashboard
2. Clic en **New Project**
3. Nombre: `ciudad-fibra-crm`
4. Región: **South America (São Paulo)** — la más cercana
5. Guardar la contraseña de la DB
6. Esperar ~2 minutos a que el proyecto inicialice

---

## Paso 2: Instalar Supabase CLI

```bash
# macOS
brew install supabase/tap/supabase

# Windows (con Scoop)
scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
scoop install supabase

# npm (cualquier plataforma)
npm install -g supabase
```

---

## Paso 3: Vincular el proyecto

```bash
# En la raíz del repo
supabase login
supabase link --project-ref TU_PROJECT_REF

# TU_PROJECT_REF lo encontrás en:
# Supabase Dashboard → Settings → General → Reference ID
```

---

## Paso 4: Aplicar migraciones

```bash
# Aplica TODAS las migraciones en orden
supabase db push

# O aplica una a una si querés verificar:
supabase db push --dry-run   # ver qué va a ejecutar sin aplicar
```

---

## Paso 5: Configurar variables de entorno

### En Supabase Dashboard → Settings → Edge Functions → Secrets:

```
ISPCUBE_BASE_URL   = https://tudominio.ispcube.com
ISPCUBE_TOKEN      = tu_token_de_ispcube
```

### En tu proyecto React (archivo `.env.local`):

```env
VITE_SUPABASE_URL=https://XXXX.supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

Ambos valores los encontrás en:
**Supabase Dashboard → Settings → API**

---

## Paso 6: Deployar Edge Functions

```bash
# Deploy de la función de sync con ISPCube
supabase functions deploy ispcube-sync --no-verify-jwt
```

> ⚠️ `--no-verify-jwt` es solo para pruebas iniciales.
> En producción, quitá ese flag y usá JWT válido.

---

## Paso 7: Sincronización inicial con ISPCube

Una vez deployada la función, ejecutar la primera sync completa:

```bash
curl -X POST https://nijxnztkkycemyypsmme.supabase.co/functions/v1/ispcube-sync \
  -H "Authorization: Bearer TU_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"entity": "all"}'
```

Respuesta esperada:
```json
{
  "ok": true,
  "result": [
    { "entity": "nodos", "upserted": 3 },
    { "entity": "planes", "upserted": 12 },
    { "entity": "clientes", "upserted": 5000 }
  ]
}
```

---

## Paso 8: Conectar el frontend

Reemplazar los imports de datos estáticos en tus componentes:

```tsx
// ANTES (datos estáticos hardcodeados)
import { clientesData } from "../data/clientes";

// DESPUÉS (query real a Supabase)
import { getClientes } from "@/lib/supabase/client";

function ClientsList() {
  const [clientes, setClientes] = useState([]);
  const [total, setTotal] = useState(0);

  useEffect(() => {
    getClientes({ page: 1, perPage: 10 })
      .then(({ data, total }) => {
        setClientes(data);
        setTotal(total);
      });
  }, []);
}
```

---

## Roles de usuario

Los roles se configuran en el JWT mediante Supabase Auth metadata.
Roles disponibles:

| Rol          | Permisos                                              |
|--------------|-------------------------------------------------------|
| `admin`      | Todo — lectura, escritura, configuración              |
| `operador`   | Clientes, conexiones, tickets, caja                   |
| `tecnico`    | Ver clientes, crear y actualizar tickets              |
| `facturador` | Facturas y caja                                       |
| `cajero`     | Solo registro de movimientos de caja                  |
| `viewer`     | Solo lectura de datos no sensibles                    |

Para asignar un rol a un usuario:

```sql
-- Ejecutar en Supabase SQL Editor
update auth.users
set raw_app_meta_data = raw_app_meta_data || '{"user_role": "operador"}'
where email = 'usuario@ciudadfibra.com';
```

---

## Sincronización automática (cron)

Para mantener los datos sincronizados con ISPCube automáticamente,
crear un cron job en **Supabase Dashboard → Database → Extensions → pg_cron**:

```sql
-- Sincronizar clientes cada hora
select cron.schedule(
  'sync-ispcube-clientes',
  '0 * * * *',    -- cada hora
  $$
  select net.http_post(
    url := 'https://XXXX.supabase.co/functions/v1/ispcube-sync',
    headers := '{"Authorization": "Bearer TU_SERVICE_ROLE_KEY", "Content-Type": "application/json"}',
    body := '{"entity": "clientes"}'
  );
  $$
);
```

---

## Tablas generadas (resumen)

### Catálogos
- `tax_situations` — Situaciones impositivas
- `identification_types` — Tipos de documento
- `cities` — Ciudades/localidades
- `businesses` — Empresas del ISP
- `entities` — Entidades de cobro
- `currencies` — Monedas
- `taxes` — Impuestos (IVA, etc.)

### Clientes
- `clientes` — Datos completos del cliente (mapeado de ISPCube)
- `cliente_phones` — Teléfonos
- `cliente_emails` — Emails de contacto
- `cliente_cbu` — CBU/CVU para débito
- `compromisos_pago` — Compromisos de pago

### Red
- `nodos` — Routers MikroTik / OLTs / APs
- `planes` — Planes de servicio con velocidades y perfiles
- `conexiones` — Conexiones PPPoE/DHCP/Estáticas
- `conexion_provisioning_logs` — Log de aprovisionamiento
- `address_lists` — Address-lists de MikroTik
- `ip_pools` — Pools de IPs RADIUS
- `ftth_boxes` — Cajas de fibra óptica

### Facturación
- `facturas` — Comprobantes (FA, NC, ND, CX)
- `factura_items` — Ítems de facturas
- `caja` — Movimientos de caja/cobranzas
- `extras` — Extras de facturación

### Tickets
- `ticket_areas` — Áreas (Soporte, Ventas, etc.)
- `ticket_statuses` — Estados (Abierto, Cerrado, etc.)
- `ticket_priorities` — Prioridades
- `ticket_categories` — Categorías/Asuntos
- `tickets` — Tickets
- `ticket_items` — Notas e historial del ticket

### Usuarios
- `ispcube_users` — Usuarios de ISPCube (para referencia)
