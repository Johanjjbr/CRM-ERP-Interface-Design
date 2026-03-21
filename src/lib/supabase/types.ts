// src/lib/supabase/types.ts
// Tipos TypeScript generados del schema de Supabase
// Usados en todo el frontend para tipado fuerte

// ── Catálogos ──────────────────────────────────────────────────

export interface TaxSituation {
  id: number;
  name: string;                          // "Consumidor Final", "Responsable Inscripto"
}

export interface IdentificationType {
  id: number;
  name: string;                          // "DNI", "CUIT", "CUIL"
}

export interface City {
  id: number;
  name: string;
  province: string | null;
  postal_code: string | null;
}

export interface Entity {
  id: number;
  name: string;                          // "Caja", "Banco", "Mercado Pago"
  enabled: boolean;
  selected_default: boolean;
}

// ── Cliente ────────────────────────────────────────────────────

export type ClienteStatus = "enabled" | "blocked" | "no_service";

export interface Cliente {
  id: number;
  ispcube_id: number | null;
  code: string;                          // "003310"
  name: string;
  nickname: string | null;
  type: string | null;                   // "invoice" | "no_fiscal_invoice"
  tax_situation_id: number | null;
  identification_type_id: number | null;
  doc_number: string | null;
  tax_residence: string | null;
  address: string | null;
  between_address1: string | null;
  between_address2: string | null;
  city_id: number | null;
  lat: number | null;
  lng: number | null;
  entity_id: number | null;
  collector_id: number | null;
  seller_id: number | null;
  business_id: number | null;
  expiration_type_id: number | null;
  auto_bill_sending: boolean;
  auto_payment_recipe_sending: boolean;
  first_expiration_date: number | null;
  second_expiration_date: number | null;
  start_date: string | null;             // "2022-09-01"
  contract: boolean;
  apply_late_payment_due: boolean;
  apply_reconnection: boolean;
  debt: number;                          // deuda total
  duedebt: number;                       // deuda vencida
  status: ClienteStatus;
  block: boolean;
  free: boolean;
  speed_limited: boolean;
  temporary: boolean;
  uuid: string | null;
  created_at: string;
  updated_at: string;
  deleted_at: string | null;

  // Relaciones (joins)
  tax_situation?: TaxSituation;
  identification_type?: IdentificationType;
  city?: City;
  entity?: Entity;
  phones?: ClientePhone[];
  contact_emails?: ClienteEmail[];
  connections?: Conexion[];
}

export interface ClientePhone {
  id: number;
  customer_id: number;
  number: string;
  detail: string | null;
  sms: boolean;
  created_at: string;
}

export interface ClienteEmail {
  id: number;
  customer_id: number;
  email: string;
}

// ── Red ────────────────────────────────────────────────────────

export interface Nodo {
  id: number;
  ispcube_id: number | null;
  code: string | null;
  ip: string;
  local_ip: string | null;
  remote_ip: string | null;
  port: number;
  user: string | null;
  type: string;                          // "Mikrotik" | "SmartOLT" | "Huawei" | "ZTE"
  ver: string | null;
  pppoe: boolean;
  hostspot: boolean;
  integration: boolean;
  ap: boolean;
  status: boolean;
  mk_queue_target_type: string | null;
  mk_validation_type: string | null;
  addlist_id: number | null;
  smart_olt_apikey: string | null;
  comment: string | null;
  address: string | null;
  lat: number | null;
  lng: number | null;
  created_at: string;
  updated_at: string;
}

export interface Plan {
  id: number;
  ispcube_id: number | null;
  code: string | null;
  name: string;
  price: number | null;
  currency_id: number | null;
  speeddown: number | null;              // Kbps (30720 = 30Mbps)
  speedup: number | null;               // Kbps
  burstlimit: number | null;
  priority: number | null;
  pppoe: boolean;
  radius: boolean;
  hotspot: boolean;
  profile: string | null;
  total_traffic_limit: number | null;
  cycle: number;                         // meses de ciclo
  prepaid: boolean;
  active: boolean;
  created_at: string;
  updated_at: string;
}

export type ConexionStatus = "active" | "blocked" | "suspended" | "no_service";

export interface Conexion {
  id: number;
  ispcube_id: number | null;
  customer_id: number;
  node_id: number | null;
  plan_id: number | null;
  username: string | null;              // usuario PPPoE
  ip_address: string | null;
  mac_address: string | null;
  status: ConexionStatus;
  speed_limited: boolean;
  dhcp_pool: string | null;
  pppoe_profile: string | null;
  onu_serial: string | null;
  olt_port: string | null;
  lat: number | null;
  lng: number | null;
  start_date: string | null;
  created_at: string;
  updated_at: string;
  deleted_at: string | null;

  // Relaciones
  cliente?: Cliente;
  nodo?: Nodo;
  plan?: Plan;
}

// ── Facturación ────────────────────────────────────────────────

export interface Factura {
  id: number;
  ispcube_id: number | null;
  customer_id: number | null;
  type: string | null;                   // "FA" | "NC" | "ND" | "CX"
  number: string | null;
  tal: number | null;
  description: string | null;
  subtotal: number;
  tax_amount: number;
  total: number;
  first_due_date: string | null;
  second_due_date: string | null;
  canceled: boolean;
  monthly_bill: boolean;
  bill_date: string | null;
  created_at: string;

  // Relaciones
  cliente?: Cliente;
  items?: FacturaItem[];
}

export interface FacturaItem {
  id: number;
  bill_id: number;
  description: string;
  quantity: number;
  unit_price: number;
  tax_id: number | null;
  tax_amount: number;
  total: number | null;
}

export interface CajaMovimiento {
  id: number;
  ispcube_id: number | null;
  uuid: string | null;
  customer_id: number | null;
  source_id: number | null;
  destiny_id: number | null;
  total: number;
  type: string | null;
  comment: string | null;
  identifier: string | null;
  date: string | null;
  real_date: string | null;
  real_time: string | null;
  url: string | null;
  created_at: string;
}

// ── Tickets ────────────────────────────────────────────────────

export interface TicketArea {
  id: number;
  name: string;                          // "Soporte Tecnico", "Ventas"
}

export interface TicketStatus {
  id: number;
  name: string;                          // "Abierto", "Cerrado"
  color: string | null;
}

export interface TicketPriority {
  id: number;
  name: string;                          // "Baja", "Normal", "Alta"
  color: string | null;
}

export interface TicketCategory {
  id: number;
  name: string;                          // "Reparaciones Cableado"
  ticketarea_id: number | null;
  amount: number;
  view_customer: boolean;
}

export interface Ticket {
  id: number;
  ispcube_id: number | null;
  customer_id: number | null;
  connection_id: number | null;
  ticket_area_id: number | null;
  ticket_category_id: number | null;
  ticket_priority_id: number | null;
  ticket_status_id: number | null;
  user_id: number | null;
  assigned_user_id: number | null;
  price: number;
  visit_date: string | null;
  visit_time_start: string | null;
  visit_time_end: string | null;
  created_at: string;
  updated_at: string;
  deleted_at: string | null;

  // Relaciones
  cliente?: Cliente;
  ticket_area?: TicketArea;
  ticket_status?: TicketStatus;
  ticket_category?: TicketCategory;
  ticket_priority?: TicketPriority;
  items?: TicketItem[];
}

export interface TicketItem {
  id: number;
  ticket_id: number;
  user_id: number | null;
  content: string;
  internal: boolean;
  created_at: string;
}

// ── Helpers ────────────────────────────────────────────────────

// Convierte velocidad de Kbps a texto legible
export function formatSpeed(kbps: number | null): string {
  if (!kbps) return "—";
  if (kbps >= 1024) return `${(kbps / 1024).toFixed(0)} Mbps`;
  return `${kbps} Kbps`;
}

// Mapea status de ISPCube a etiqueta en español
export const clienteStatusLabel: Record<ClienteStatus, string> = {
  enabled:    "Habilitado",
  blocked:    "Bloqueado",
  no_service: "Sin servicio",
};

export const conexionStatusLabel: Record<ConexionStatus, string> = {
  active:     "Activo",
  blocked:    "Bloqueado",
  suspended:  "Suspendido",
  no_service: "Sin servicio",
};
