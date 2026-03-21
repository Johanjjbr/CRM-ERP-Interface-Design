// src/lib/supabase/client.ts
// Cliente Supabase y funciones de query para reemplazar los datos estáticos del frontend

import { createClient } from "@supabase/supabase-js";
import type { Cliente, Conexion, Nodo, Plan, Ticket } from "./types";

const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_ANON_KEY = import.meta.env.VITE_SUPABASE_ANON_KEY;

export const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

// ── CLIENTES ───────────────────────────────────────────────────

export async function getClientes(opts?: {
  page?: number;
  perPage?: number;
  search?: string;
  status?: string;
}) {
  const { page = 1, perPage = 10, search, status } = opts ?? {};
  const from = (page - 1) * perPage;
  const to = from + perPage - 1;

  let query = supabase
    .from("clientes")
    .select(`
      *,
      tax_situation:tax_situations(id, name),
      identification_type:identification_types(id, name),
      city:cities(id, name, province, postal_code),
      phones:cliente_phones(id, number, detail),
      contact_emails:cliente_emails(id, email)
    `, { count: "exact" })
    .is("deleted_at", null)
    .order("code", { ascending: true })
    .range(from, to);

  if (search) {
    query = query.or(
      `name.ilike.%${search}%,code.ilike.%${search}%,doc_number.ilike.%${search}%`
    );
  }

  if (status) {
    query = query.eq("status", status);
  }

  const { data, error, count } = await query;
  if (error) throw error;
  return { data: data as Cliente[], total: count ?? 0 };
}

export async function getClienteById(id: number) {
  const { data, error } = await supabase
    .from("clientes")
    .select(`
      *,
      tax_situation:tax_situations(id, name),
      identification_type:identification_types(id, name),
      city:cities(*),
      entity:entities(id, name),
      phones:cliente_phones(*),
      contact_emails:cliente_emails(*),
      connections:conexiones(
        *,
        nodo:nodos(id, code, ip, type),
        plan:planes(id, code, name, speeddown, speedup, price)
      )
    `)
    .eq("id", id)
    .is("deleted_at", null)
    .single();

  if (error) throw error;
  return data as Cliente;
}

// ── CONEXIONES ─────────────────────────────────────────────────

export async function getConexiones(opts?: {
  page?: number;
  perPage?: number;
  search?: string;
  status?: string;
  nodeId?: number;
  planId?: number;
}) {
  const { page = 1, perPage = 10, search, status, nodeId, planId } = opts ?? {};
  const from = (page - 1) * perPage;
  const to = from + perPage - 1;

  let query = supabase
    .from("conexiones")
    .select(`
      *,
      cliente:clientes(id, code, name, status, debt),
      nodo:nodos(id, code, ip, type),
      plan:planes(id, code, name, speeddown, speedup)
    `, { count: "exact" })
    .is("deleted_at", null)
    .order("id", { ascending: false })
    .range(from, to);

  if (search) {
    query = query.or(`username.ilike.%${search}%,ip_address::text.ilike.%${search}%`);
  }
  if (status)  query = query.eq("status", status);
  if (nodeId)  query = query.eq("node_id", nodeId);
  if (planId)  query = query.eq("plan_id", planId);

  const { data, error, count } = await query;
  if (error) throw error;
  return { data: data as Conexion[], total: count ?? 0 };
}

// ── NODOS ──────────────────────────────────────────────────────

export async function getNodos() {
  const { data, error } = await supabase
    .from("nodos")
    .select("*")
    .eq("status", true)
    .order("code");

  if (error) throw error;
  return data as Nodo[];
}

// ── PLANES ─────────────────────────────────────────────────────

export async function getPlanes() {
  const { data, error } = await supabase
    .from("planes")
    .select("*")
    .eq("active", true)
    .order("name");

  if (error) throw error;
  return data as Plan[];
}

// ── TICKETS ────────────────────────────────────────────────────

export async function getTickets(opts?: {
  page?: number;
  perPage?: number;
  search?: string;
  statusId?: number;
  areaId?: number;
  assignedUserId?: number;
}) {
  const { page = 1, perPage = 10, search, statusId, areaId, assignedUserId } = opts ?? {};
  const from = (page - 1) * perPage;
  const to = from + perPage - 1;

  let query = supabase
    .from("tickets")
    .select(`
      *,
      cliente:clientes(id, code, name),
      ticket_area:ticket_areas(id, name),
      ticket_status:ticket_statuses(id, name, color),
      ticket_category:ticket_categories(id, name),
      ticket_priority:ticket_priorities(id, name, color)
    `, { count: "exact" })
    .is("deleted_at", null)
    .order("created_at", { ascending: false })
    .range(from, to);

  if (search) {
    query = query.or(`id::text.ilike.%${search}%`);
  }
  if (statusId)        query = query.eq("ticket_status_id", statusId);
  if (areaId)          query = query.eq("ticket_area_id", areaId);
  if (assignedUserId)  query = query.eq("assigned_user_id", assignedUserId);

  const { data, error, count } = await query;
  if (error) throw error;
  return { data: data as Ticket[], total: count ?? 0 };
}

// ── REALTIME ───────────────────────────────────────────────────

// Suscripción en tiempo real a cambios de conexiones
// Útil para el panel de Estado RADIUS
export function subscribeToConexiones(
  callback: (payload: any) => void
) {
  return supabase
    .channel("conexiones-changes")
    .on(
      "postgres_changes",
      { event: "*", schema: "public", table: "conexiones" },
      callback
    )
    .subscribe();
}

// Suscripción en tiempo real a nuevos tickets
export function subscribeToTickets(
  callback: (payload: any) => void
) {
  return supabase
    .channel("tickets-changes")
    .on(
      "postgres_changes",
      { event: "INSERT", schema: "public", table: "tickets" },
      callback
    )
    .subscribe();
}

// ── SYNC con ISPCube ───────────────────────────────────────────

// Llama a la Edge Function de sync (usar solo desde componentes admin)
export async function syncFromISPCube(
  entity: "clientes" | "nodos" | "planes" | "all"
) {
  const { data, error } = await supabase.functions.invoke("ispcube-sync", {
    body: { entity },
  });
  if (error) throw error;
  return data;
}
