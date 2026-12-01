import { supabase } from "./supabase.js";
import { countService, normalizeService } from "./roster.js";

const SERVICES = "roster_services";
const SETTINGS = "roster_settings";

const check = ({ data, error }) => {
  if (error) throw error;
  return data;
};

export async function loadAll() {
  const [rows, peopleRow] = await Promise.all([
    supabase.from(SERVICES).select("service_date, plan").then(check),
    supabase.from(SETTINGS).select("value").eq("key", "people").maybeSingle().then(check)
  ]);
  const services = {};
  (rows || []).forEach(r => { services[r.service_date] = normalizeService(r.plan); });
  const list = peopleRow && Array.isArray(peopleRow.value) ? peopleRow.value.filter(x => typeof x === "string") : [];
  return { services, people: list };
}

// Write the given services. Empty ones are deleted so the table only holds real assignments.
export async function saveServices(map) {
  const keys = Object.keys(map);
  const rows = keys.filter(k => countService(map[k]) > 0).map(k => ({ service_date: k, plan: map[k] }));
  const empty = keys.filter(k => countService(map[k]) === 0);
  if (rows.length) check(await supabase.from(SERVICES).upsert(rows));
  if (empty.length) check(await supabase.from(SERVICES).delete().in("service_date", empty));
}

export async function savePeople(people) {
  check(await supabase.from(SETTINGS).upsert({ key: "people", value: people }));
}

export function subscribe(onChange) {
  const ch = supabase
    .channel("roster")
    .on("postgres_changes", { event: "*", schema: "public", table: SERVICES }, onChange)
    .on("postgres_changes", { event: "*", schema: "public", table: SETTINGS }, onChange)
    .subscribe();
  return () => supabase.removeChannel(ch);
}

export async function getSession() {
  const { data } = await supabase.auth.getSession();
  return data.session;
}

export function onAuth(cb) {
  const { data } = supabase.auth.onAuthStateChange((_e, session) => cb(session));
  return () => data.subscription.unsubscribe();
}

export async function signIn(email, password) {
  check(await supabase.auth.signInWithPassword({ email, password }));
}

export async function signOut() {
  await supabase.auth.signOut();
}
