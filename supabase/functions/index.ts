// supabase/functions/ispcube-sync/index.ts
// Edge Function: Sincronización bidireccional con ISPCube API
// Invocación: POST /functions/v1/ispcube-sync
// Body: { "entity": "clientes" | "conexiones" | "nodos" | "planes", "full": false }

import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const ISPCUBE_BASE_URL = Deno.env.get("ISPCUBE_BASE_URL")!;
const ISPCUBE_TOKEN    = Deno.env.get("ISPCUBE_TOKEN")!;
const SUPABASE_URL     = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_KEY);

// ── Headers comunes para ISPCube API ──────────────────────────
const ispcubeHeaders = {
  "Authorization": `Bearer ${ISPCUBE_TOKEN}`,
  "Content-Type": "application/json",
  "Accept": "application/json",
};

// ── Fetch paginado desde ISPCube ──────────────────────────────
async function fetchFromISPCube(path: string, params: Record<string, string> = {}) {
  const url = new URL(`${ISPCUBE_BASE_URL}${path}`);
  Object.entries(params).forEach(([k, v]) => url.searchParams.set(k, v));

  const res = await fetch(url.toString(), { headers: ispcubeHeaders });
  if (!res.ok) {
    throw new Error(`ISPCube API error ${res.status}: ${await res.text()}`);
  }
  return res.json();
}

// ── Sincronizar CLIENTES ──────────────────────────────────────
async function syncClientes() {
  console.log("Sincronizando clientes...");
  const data = await fetchFromISPCube("/api/customers");
  const clientes = Array.isArray(data) ? data : [data];

  let upserted = 0;
  const BATCH = 50;

  for (let i = 0; i < clientes.length; i += BATCH) {
    const batch = clientes.slice(i, i + BATCH).map((c: any) => ({
      id:                           c.id,
      ispcube_id:                   c.id,
      code:                         c.code,
      name:                         c.name,
      nickname:                     c.nickname,
      type:                         c.type,
      tax_situation_id:             c.tax_situation_id,
      identification_type_id:       c.identification_type_id,
      doc_number:                   c.doc_number,
      tax_residence:                c.tax_residence,
      address:                      c.address,
      between_address1:             c.between_address1,
      between_address2:             c.between_address2,
      city_id:                      c.city_id,
      lat:                          c.lat ? parseFloat(c.lat) : null,
      lng:                          c.lng ? parseFloat(c.lng) : null,
      extra1:                       c.extra1,
      extra2:                       c.extra2,
      entity_id:                    c.entity_id,
      collector_id:                 c.collector_id,
      seller_id:                    c.seller_id,
      business_id:                  c.business_id,
      expiration_type_id:           c.expiration_type_id,
      auto_bill_sending:            Boolean(c.auto_bill_sending),
      auto_payment_recipe_sending:  Boolean(c.auto_payment_recipe_sending),
      first_expiration_date:        c.first_expiration_date || null,
      second_expiration_date:       c.second_expiration_date || null,
      next_month_corresponding_date: Boolean(c.next_month_corresponding_date),
      start_date:                   c.start_date ? c.start_date.substring(0, 10) : null,
      contract:                     Boolean(c.contract),
      apply_late_payment_due:       Boolean(c.apply_late_payment_due),
      apply_reconnection:           Boolean(c.apply_reconnection),
      debt:                         parseFloat(c.debt || "0"),
      duedebt:                      parseFloat(c.duedebt || "0"),
      status:                       c.status,
      block:                        Boolean(c.block),
      free:                         Boolean(c.free),
      speed_limited:                Boolean(c.speed_limited),
      temporary:                    Boolean(c.temporary),
      paycomm:                      c.paycomm,
      uuid:                         c.uuid,
      deleted_at:                   c.deleted_at,
      created_at:                   c.created_at,
      updated_at:                   c.updated_at,
    }));

    const { error } = await supabase
      .from("clientes")
      .upsert(batch, { onConflict: "ispcube_id" });

    if (error) throw error;
    upserted += batch.length;
  }

  // Sincronizar teléfonos de cada cliente
  for (const c of clientes) {
    if (c.phones?.length) {
      const phones = c.phones.map((p: any) => ({
        id:          p.id,
        customer_id: c.id,
        number:      p.number,
        detail:      p.detail,
        sms:         Boolean(p.sms),
        created_at:  p.created_at,
      }));
      await supabase.from("cliente_phones").upsert(phones, { onConflict: "id" });
    }

    if (c.contact_emails?.length) {
      const emails = c.contact_emails.map((e: any) => ({
        customer_id: c.id,
        email:       e.email,
      }));
      // Eliminar los emails actuales del cliente y reinsertar
      await supabase.from("cliente_emails").delete().eq("customer_id", c.id);
      await supabase.from("cliente_emails").insert(emails);
    }
  }

  return { entity: "clientes", upserted };
}

// ── Sincronizar NODOS ─────────────────────────────────────────
async function syncNodos() {
  console.log("Sincronizando nodos...");
  const data = await fetchFromISPCube("/api/nodes");
  const nodos = Array.isArray(data) ? data : [data];

  const rows = nodos.map((n: any) => ({
    id:                     n.id,
    ispcube_id:             n.id,
    code:                   n.code,
    ip:                     n.ip,
    local_ip:               n.local_ip,
    remote_ip:              n.remote_ip,
    port:                   n.port ? parseInt(n.port) : 8728,
    dns:                    n.dns,
    user:                   n.user,
    pass:                   n.pass,
    type:                   n.type,
    ver:                    n.ver,
    pppoe:                  Boolean(n.pppoe),
    hostspot:               Boolean(n.hostspot),
    integration:            Boolean(n.integration),
    ap:                     Boolean(n.ap),
    mk_queue_target_type:   n.mk_queue_target_type,
    mk_validation_type:     n.mk_validation_type,
    addlist_id:             n.addlist_id,
    addlist_id2:            n.addlist_id2,
    smart_olt_apikey:       n.smart_olt_apikey,
    smart_olt_profile_down: n.smart_olt_profile_down,
    smart_olt_profile_up:   n.smart_olt_profile_up,
    smart_olt_vlan:         n.smart_olt_vlan,
    status:                 Boolean(n.status),
    comment:                n.comment,
    address:                n.address,
    lat:                    n.lat ? parseFloat(n.lat) : null,
    lng:                    n.lng ? parseFloat(n.lng) : null,
    tags_ids:               n.tags_ids ?? [],
    created_at:             n.created_at,
    updated_at:             n.updated_at,
  }));

  const { error } = await supabase
    .from("nodos")
    .upsert(rows, { onConflict: "ispcube_id" });

  if (error) throw error;
  return { entity: "nodos", upserted: rows.length };
}

// ── Sincronizar PLANES ────────────────────────────────────────
async function syncPlanes() {
  console.log("Sincronizando planes...");
  const data = await fetchFromISPCube("/api/plans");
  const planes = Array.isArray(data) ? data : [data];

  const rows = planes.map((p: any) => ({
    id:                   p.id,
    ispcube_id:           p.id,
    code:                 p.code,
    name:                 p.name,
    price:                parseFloat(p.price || "0"),
    currency_id:          p.currency_id,
    tax_id:               p.tax_id,
    speeddown:            p.speeddown,
    speedup:              p.speedup,
    burstlimit:           p.burstlimit,
    burstthreshold:       p.burstthreshold,
    bursttime:            p.bursttime,
    limit_at:             p.limit_at,
    priority:             p.priority,
    profile:              p.profile,
    parent:               p.parent,
    pppoe:                Boolean(p.pppoe),
    radius:               Boolean(p.radius),
    hotspot:              Boolean(p.hotspot),
    total_traffic_limit:  parseFloat(p.total_traffic_limit || "0"),
    post_limit_plan_id:   p.post_limit_plan_id,
    prepaid:              Boolean(p.prepaid),
    cycle:                p.cycle || 1,
    huawei_sport:         p.huawei_sport,
    huawei_lineProf:      p.huawei_lineProf,
    huawei_srvProf:       p.huawei_srvProf,
    huawei_lineProf_epon: p.huawei_lineProf_epon,
    huawei_srvProf_epon:  p.huawei_srvProf_epon,
    huawei_policy:        p.huawei_policy,
    zte_commands:         p.zte_commands,
    zte_profileup:        p.zte_profileup,
    zte_profiledown:      p.zte_profiledown,
    zte_vlan:             p.zte_vlan,
    addlist_id:           p.addlist_id,
    tags_ids:             p.tags_ids ?? [],
    created_at:           p.created_at,
    updated_at:           p.updated_at,
  }));

  const { error } = await supabase
    .from("planes")
    .upsert(rows, { onConflict: "ispcube_id" });

  if (error) throw error;
  return { entity: "planes", upserted: rows.length };
}

// ── Handler principal ─────────────────────────────────────────
Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response(null, {
      headers: {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "POST",
        "Access-Control-Allow-Headers": "Authorization, Content-Type",
      },
    });
  }

  try {
    const { entity } = await req.json();

    let result;
    switch (entity) {
      case "clientes":
        result = await syncClientes();
        break;
      case "nodos":
        result = await syncNodos();
        break;
      case "planes":
        result = await syncPlanes();
        break;
      case "all":
        result = await Promise.all([syncNodos(), syncPlanes(), syncClientes()]);
        break;
      default:
        return new Response(
          JSON.stringify({ error: `Entidad desconocida: ${entity}` }),
          { status: 400, headers: { "Content-Type": "application/json" } }
        );
    }

    return new Response(
      JSON.stringify({ ok: true, result }),
      { headers: { "Content-Type": "application/json" } }
    );
  } catch (err) {
    console.error("Error en ispcube-sync:", err);
    return new Response(
      JSON.stringify({ ok: false, error: String(err) }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});
