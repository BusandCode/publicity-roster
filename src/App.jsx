import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { ROLES, emptyService, countService, cloneService, autoMonth } from "./roster.js";
import { keyOf, monthKeyOf, shiftMonth, fmt, monthLabel, servicesIn } from "./dates.js";
import { supabase } from "./supabase.js";
import * as api from "./api.js";
import { loadLocal } from "./storage.js";
import { ADMIN_EMAIL, ADMIN_NAME } from "./config.js";
import Sheet from "./Sheet.jsx";

const WIDE = "(min-width: 1100px)";
const isWide = () => window.matchMedia && window.matchMedia(WIDE).matches;

function copyText(text, onDone, onFail) {
  const fallback = () => {
    const ta = document.createElement("textarea");
    ta.value = text;
    document.body.appendChild(ta);
    ta.select();
    try {
      document.execCommand("copy");
      onDone();
    } catch (e) {
      onFail();
    }
    document.body.removeChild(ta);
  };
  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(text).then(onDone, fallback);
  } else {
    fallback();
  }
}

const short = day => day.slice(0, 3);
const OVERVIEW = "overview";
const useHash = () => {
  const [hash, setHash] = useState(() => window.location.hash);
  useEffect(() => {
    const h = () => setHash(window.location.hash);
    window.addEventListener("hashchange", h);
    return () => window.removeEventListener("hashchange", h);
  }, []);
  return hash;
};

function RoleCard({ role, names, available, canEdit, onAdd, onRemove }) {
  return (
    <section className={`role${canEdit ? "" : " readonly"}`} style={{ "--c": role.color }}>
      <h2>
        {role.name}
        <span>{names.length} {canEdit ? "assigned" : names.length === 1 ? "person" : "people"}</span>
      </h2>
      <div className="chips">
        {names.length === 0 ? (
          <span className="empty">{canEdit ? "Nobody yet" : "Not assigned yet"}</span>
        ) : (
          names.map(n => (
            <span className={`chip${canEdit ? "" : " plain"}`} key={n}>
              {n}
              {canEdit ? (
                <button aria-label={`Remove ${n} from ${role.name}`} onClick={() => onRemove(role.name, n)}>×</button>
              ) : null}
            </span>
          ))
        )}
      </div>
      {canEdit ? (
        <select
          aria-label={`Add someone to ${role.name}`}
          value=""
          disabled={available.length === 0}
          onChange={e => onAdd(role.name, e.target.value)}
        >
          <option value="">{available.length ? "Add a person" : "Everyone is assigned"}</option>
          {available.map(p => (
            <option key={p} value={p}>{p}</option>
          ))}
        </select>
      ) : null}
    </section>
  );
}

function SignIn({ onDone }) {
  const [email, setEmail] = useState(ADMIN_EMAIL);
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  const submit = async e => {
    e.preventDefault();
    setBusy(true);
    setError("");
    try {
      await api.signIn(email.trim(), password);
      onDone();
    } catch (err) {
      setError(/invalid/i.test(err.message) ? "Wrong email or password." : err.message);
    }
    setBusy(false);
  };

  return (
    <div className="wrap narrow">
      <h1>Admin sign-in</h1>
      <p className="sub">Only the roster admin can sign in. Everyone else can view the roster without an account.</p>
      <form className="panel signin" onSubmit={submit}>
        <label>
          Email
          <input type="email" autoComplete="username" value={email} onChange={e => setEmail(e.target.value)} required />
        </label>
        <label>
          Password
          <input type="password" autoComplete="current-password" value={password} onChange={e => setPassword(e.target.value)} required autoFocus />
        </label>
        {error ? <p className="error" role="alert">{error}</p> : null}
        <button className="btn primary" type="submit" disabled={busy}>{busy ? "Signing in…" : "Sign in"}</button>
      </form>
      <p><a href="#" className="link">← Back to the roster</a></p>
    </div>
  );
}

function SetupNeeded() {
  return (
    <div className="wrap narrow">
      <h1>Media team roster</h1>
      <div className="panel">
        <h3>Database not connected</h3>
        <p className="sub">
          Add <code>VITE_SUPABASE_URL</code> and <code>VITE_SUPABASE_ANON_KEY</code> to a <code>.env</code> file
          (or your host's environment settings), then rebuild. See README.md.
        </p>
      </div>
    </div>
  );
}

export default function App() {
  if (!supabase) return <SetupNeeded />;
  return <Roster />;
}

function Roster() {
  const hash = useHash();
  const today = keyOf(new Date());
  const thisMonth = monthKeyOf(new Date());
  const [monthKey, setMonthKey] = useState(thisMonth);
  const [people, setPeople] = useState([]);
  const [services, setServices] = useState({});
  const [loaded, setLoaded] = useState(false);
  const [loadError, setLoadError] = useState("");
  const [session, setSession] = useState(null);
  const [authReady, setAuthReady] = useState(false);
  const [tab, setTab] = useState(null);
  const [newName, setNewName] = useState("");
  const [toast, setToast] = useState("");
  const [saving, setSaving] = useState(0);
  // Open beside the roster on big screens; on phones it opens full-screen from a button.
  const [sheetOpen, setSheetOpen] = useState(isWide);
  const closeSheet = useCallback(() => setSheetOpen(false), []);
  const pickFromSheet = key => {
    setTab(key);
    if (!isWide()) {
      setSheetOpen(false);
      window.scrollTo({ top: 0 });
    }
  };

  // Stop the page behind the full-screen sheet from scrolling on phones.
  useEffect(() => {
    if (!sheetOpen || isWide()) return;
    const prev = document.body.style.overflow;
    document.body.style.overflow = "hidden";
    return () => { document.body.style.overflow = prev; };
  }, [sheetOpen]);
  const inFlight = useRef(0);
  const stale = useRef(false);

  const email = session && session.user && session.user.email ? session.user.email.toLowerCase() : "";
  const canEdit = email === ADMIN_EMAIL.toLowerCase();

  const refresh = useCallback(() => {
    api.loadAll().then(
      d => {
        setServices(d.services);
        setPeople(d.people);
        setLoaded(true);
        setLoadError("");
      },
      e => setLoadError(e.message || "Couldn't load the roster.")
    );
  }, []);

  useEffect(() => {
    refresh();
    // While the admin is mid-save, hold live updates and reload once the saves finish.
    return api.subscribe(() => {
      if (inFlight.current > 0) stale.current = true;
      else refresh();
    });
  }, [refresh]);

  useEffect(() => {
    api.getSession().then(s => { setSession(s); setAuthReady(true); });
    return api.onAuth(s => setSession(s));
  }, []);

  useEffect(() => {
    if (!toast) return;
    const t = setTimeout(() => setToast(""), 2600);
    return () => clearTimeout(t);
  }, [toast]);

  const write = async fn => {
    inFlight.current += 1;
    setSaving(inFlight.current);
    try {
      await fn();
    } catch (e) {
      setToast(`Couldn't save: ${e.message || "unknown error"}`);
      stale.current = true;
    } finally {
      inFlight.current -= 1;
      setSaving(inFlight.current);
      if (inFlight.current === 0 && stale.current) {
        stale.current = false;
        refresh();
      }
    }
  };

  const dates = useMemo(() => servicesIn(monthKey), [monthKey]);
  const planOf = key => services[key] || emptyService();

  const defaultTab = (dates.find(s => s.key >= today) || dates[0]).key;
  const active = tab === OVERVIEW || dates.some(s => s.key === tab) ? tab : defaultTab;

  const goMonth = mk => {
    setMonthKey(mk);
    setTab(null);
  };

  const isPast = monthKey < thisMonth;
  const monthTag = monthKey === thisMonth ? "This month" : isPast ? "Past month" : "Upcoming month";
  const monthCount = dates.reduce((n, s) => n + countService(services[s.key]), 0);

  // Apply locally first so the screen responds at once, then save.
  const saveMany = changes => {
    setServices(prev => ({ ...prev, ...changes }));
    write(() => api.saveServices(changes));
  };
  const saveOne = (key, s) => saveMany({ [key]: s });

  const savePeopleList = next => {
    setPeople(next);
    write(() => api.savePeople(next));
  };

  const assign = (key, role, name) => {
    if (!name) return;
    const s = cloneService(planOf(key));
    s[role].push(name);
    saveOne(key, s);
  };

  const unassign = (key, role, name) => {
    const s = cloneService(planOf(key));
    s[role] = s[role].filter(n => n !== name);
    saveOne(key, s);
  };

  const clearService = key => saveOne(key, emptyService());

  const clearMonth = () => {
    if (monthCount > 0 && !window.confirm(`Clear all ${monthCount} assignments in ${monthLabel(monthKey)}?`)) return;
    const changes = {};
    dates.forEach(s => { if (services[s.key]) changes[s.key] = emptyService(); });
    saveMany(changes);
    setToast(`${monthLabel(monthKey)} is cleared`);
  };

  const autoAssign = () => {
    if (people.length === 0) {
      setToast("Add people to the team first");
      return;
    }
    if (monthCount > 0 && !window.confirm(`Replace the ${monthCount} assignments already in ${monthLabel(monthKey)}?`)) return;
    saveMany(autoMonth(people, dates.map(s => s.key)));
    setToast(`Filled all ${dates.length} services in ${monthLabel(monthKey)}`);
  };

  const addPerson = () => {
    const n = newName.trim();
    if (!n) return;
    if (people.some(p => p.toLowerCase() === n.toLowerCase())) {
      setToast(`${n} is already on the list`);
      return;
    }
    savePeopleList([...people, n]);
    setNewName("");
  };

  // Removing someone takes them off this month's and later services; past months stay as a record.
  const removePerson = name => {
    if (!window.confirm(`Remove ${name} from the team? They'll also come off ${monthLabel(monthKey)} and later months.`)) return;
    savePeopleList(people.filter(p => p !== name));
    const changes = {};
    Object.keys(services).forEach(k => {
      if (k.slice(0, 7) < monthKey) return;
      const s = cloneService(services[k]);
      ROLES.forEach(r => { s[r.name] = s[r.name].filter(n => n !== name); });
      if (countService(s) !== countService(services[k])) changes[k] = s;
    });
    if (Object.keys(changes).length) saveMany(changes);
  };

  // Data saved in this browser by the older, offline versions of the app.
  const local = useMemo(() => (canEdit ? loadLocal() : { services: {}, people: [] }), [canEdit]);
  const localNew = Object.keys(local.services).filter(k => !services[k]);
  const localPeopleNew = local.people.filter(p => !people.includes(p));
  const importLocal = () => {
    const changes = {};
    localNew.forEach(k => { changes[k] = local.services[k]; });
    if (localNew.length) saveMany(changes);
    if (localPeopleNew.length) savePeopleList([...people, ...localPeopleNew]);
    setToast("Copied to the online roster");
  };

  const summary = svc => {
    const s = planOf(svc.key);
    const lines = [`${svc.day}, ${fmt(svc.date)}`];
    ROLES.forEach(r => {
      const who = s[r.name];
      lines.push(`${r.name}: ${who.length ? who.join(", ") : "—"}`);
    });
    return lines.join("\n");
  };

  const copy = text =>
    copyText(text, () => setToast("Copied. Paste it into WhatsApp"), () => setToast("Copy is blocked in this browser"));

  const copyMonth = () => copy(`Media team, ${monthLabel(monthKey)}\n\n${dates.map(summary).join("\n\n")}`);

  const pastMonths = useMemo(() => {
    const counts = {};
    Object.keys(services).forEach(k => {
      const c = countService(services[k]);
      if (c) counts[k.slice(0, 7)] = (counts[k.slice(0, 7)] || 0) + c;
    });
    return Object.keys(counts).sort().reverse().map(mk => ({ mk, count: counts[mk] }));
  }, [services]);

  const rowNames = useMemo(() => {
    const planned = dates.flatMap(s => ROLES.flatMap(r => planOf(s.key)[r.name]));
    return people.concat(planned.filter((n, i) => planned.indexOf(n) === i && !people.includes(n)));
  }, [people, services, dates]);

  const roleOf = (key, name) => ROLES.find(r => planOf(key)[r.name].includes(name));

  if (hash === "#admin" && authReady && !session) return <SignIn onDone={() => { window.location.hash = ""; }} />;

  const renderService = svc => {
    const s = planOf(svc.key);
    const taken = ROLES.flatMap(r => s[r.name]);
    const available = people.filter(p => !taken.includes(p));
    const label = `${short(svc.day)} ${fmt(svc.date)}`;
    return (
      <div>
        <div className="bar">
          <button className="btn primary" onClick={() => copy(summary(svc))}>Copy {label}</button>
          {canEdit ? <button className="btn" onClick={() => clearService(svc.key)}>Clear {label}</button> : null}
        </div>
        <div className="grid">
          {ROLES.map(r => (
            <RoleCard
              key={r.name}
              role={r}
              names={s[r.name]}
              available={available}
              canEdit={canEdit}
              onAdd={(role, n) => assign(svc.key, role, n)}
              onRemove={(role, n) => unassign(svc.key, role, n)}
            />
          ))}
        </div>
        {canEdit || taken.length ? (
          <div className="free">
            <h3>{canEdit ? "Free" : "Not serving"} on {svc.day}, {fmt(svc.date)} ({available.length})</h3>
            {available.length === 0 ? (
              <span className="empty">Everyone has a role.</span>
            ) : (
              <div className="chips">
                {available.map(p => (
                  <span className="chip plain" key={p}>{p}</span>
                ))}
              </div>
            )}
          </div>
        ) : null}
      </div>
    );
  };

  const renderOverview = () => (
    <div>
      <div className="bar">
        <button className="btn primary" onClick={copyMonth}>Copy whole month</button>
      </div>
      <div className="table-scroll">
        <table className="month">
          <thead>
            <tr>
              <th className="sticky">Person</th>
              {dates.map(s => (
                <th key={s.key}>
                  {short(s.day)}
                  <small>{s.date.getDate()}</small>
                </th>
              ))}
              <th>Total</th>
            </tr>
          </thead>
          <tbody>
            {rowNames.map(p => {
              const total = dates.filter(s => roleOf(s.key, p)).length;
              return (
                <tr key={p}>
                  <td className="sticky"><strong>{p}</strong></td>
                  {dates.map(s => {
                    const r = roleOf(s.key, p);
                    return (
                      <td key={s.key}>
                        {r ? (
                          <span className="tag" style={{ "--c": r.color }} title={r.name}>{r.name.slice(0, 5)}</span>
                        ) : (
                          <span className="dim">–</span>
                        )}
                      </td>
                    );
                  })}
                  <td><strong>{total}</strong></td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      <div className="legend">
        {ROLES.map(r => (
          <span key={r.name}><span className="tag" style={{ "--c": r.color }}>{r.name.slice(0, 5)}</span> {r.name}</span>
        ))}
      </div>
    </div>
  );

  const activeService = dates.find(s => s.key === active);

  return (
    <div className={`wrap${sheetOpen ? " with-sheet" : ""}`}>
      {session ? (
        <div className={`adminbar${canEdit ? "" : " warn"}`}>
          {canEdit ? (
            <span>
              <strong>Admin</strong> · Signed in as {ADMIN_NAME}
              <small>{saving ? "Saving…" : "All changes saved"}</small>
            </span>
          ) : (
            <span><strong>View only</strong> · {email} can't edit this roster</span>
          )}
          <button className="btn" onClick={() => api.signOut()}>Sign out</button>
        </div>
      ) : null}

      <header>
        <div>
          <h1>Media team roster</h1>
          <p className="sub">
            {canEdit
              ? "Assign Videography, Photography, Projection and Excerpts for every Tuesday, Thursday and Sunday of the month."
              : "Who's on Videography, Photography, Projection and Excerpts each Tuesday, Thursday and Sunday."}
          </p>
        </div>
        <div className="bar" style={{ margin: 0 }}>
          {canEdit ? <button className="btn primary" onClick={autoAssign}>Auto-assign month</button> : null}
          {canEdit ? <button className="btn" onClick={clearMonth}>Clear month</button> : null}
          <button className="btn" aria-expanded={sheetOpen} onClick={() => setSheetOpen(o => !o)}>
            {sheetOpen ? "Hide roster sheet" : "Roster sheet"}
          </button>
        </div>
      </header>

      {canEdit && (localNew.length || localPeopleNew.length) ? (
        <div className="panel notice">
          <span>
            This browser has {localNew.length} service{localNew.length === 1 ? "" : "s"}
            {localPeopleNew.length ? ` and ${localPeopleNew.length} name${localPeopleNew.length === 1 ? "" : "s"}` : ""} saved
            from the old offline version that aren't online yet.
          </span>
          <button className="btn primary" onClick={importLocal}>Copy them online</button>
        </div>
      ) : null}

      <div className="layout">
      <main className="main">
      <div className="weeknav">
        <button className="arrow" aria-label="Previous month" onClick={() => goMonth(shiftMonth(monthKey, -1))}>‹</button>
        <div className="label">
          {monthLabel(monthKey)}
          <small>{monthTag} · {dates.length} services</small>
        </div>
        <button className="arrow" aria-label="Next month" onClick={() => goMonth(shiftMonth(monthKey, 1))}>›</button>
        <button className="btn" disabled={monthKey === thisMonth} onClick={() => goMonth(thisMonth)}>This month</button>
      </div>

      {loadError ? (
        <div className="panel error-panel" role="alert">
          Couldn't load the roster: {loadError} <button className="btn" onClick={refresh}>Try again</button>
        </div>
      ) : null}

      {!loaded && !loadError ? (
        <p className="empty">Loading roster…</p>
      ) : loaded ? (
        <>
          <div className="tabs" role="tablist">
            <button className="tab" role="tab" aria-selected={active === OVERVIEW} onClick={() => setTab(OVERVIEW)}>Overview</button>
            {dates.map(s => (
              <button
                key={s.key}
                className={`tab${countService(services[s.key]) ? " filled" : ""}${s.key === today ? " today" : ""}`}
                role="tab"
                aria-selected={active === s.key}
                onClick={() => setTab(s.key)}
              >
                {short(s.day)}
                <small>{fmt(s.date)}</small>
              </button>
            ))}
          </div>

          {active === OVERVIEW ? renderOverview() : renderService(activeService)}

          <div className="panel">
            <h3>Months</h3>
            {pastMonths.length === 0 ? (
              <span className="empty">Months with assignments will be listed here.</span>
            ) : (
              <div className="history">
                {pastMonths.map(({ mk, count }) => (
                  <button key={mk} aria-current={mk === monthKey} onClick={() => goMonth(mk)}>
                    {monthLabel(mk)}
                    <small>{count} assignments{mk === thisMonth ? " · this month" : ""}</small>
                  </button>
                ))}
              </div>
            )}
          </div>

          {canEdit ? (
            <div className="panel">
              <h3>People ({people.length})</h3>
              <div className="add">
                <input
                  type="text"
                  placeholder="Add a name"
                  value={newName}
                  aria-label="New person's name"
                  onChange={e => setNewName(e.target.value)}
                  onKeyDown={e => { if (e.key === "Enter") addPerson(); }}
                />
                <button className="btn" onClick={addPerson}>Add</button>
              </div>
              <div className="people">
                {people.map(p => (
                  <span className="chip" key={p}>
                    {p}
                    <button aria-label={`Remove ${p} from the team`} onClick={() => removePerson(p)}>×</button>
                  </span>
                ))}
              </div>
            </div>
          ) : null}
        </>
      ) : null}
      </main>

      {sheetOpen && loaded ? (
        <Sheet
          monthKey={monthKey}
          dates={dates}
          planOf={planOf}
          today={today}
          active={active}
          onPick={pickFromSheet}
          onClose={closeSheet}
          onError={setToast}
        />
      ) : null}
      </div>

      {toast ? <div className="toast" role="status">{toast}</div> : null}
    </div>
  );
}
