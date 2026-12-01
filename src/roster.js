export const DAYS = ["Tuesday", "Thursday", "Sunday"];
export const DAY_OF_WEEKDAY = { 2: "Tuesday", 4: "Thursday", 0: "Sunday" };

export const ROLES = [
  { name: "Videography", color: "var(--video)" },
  { name: "Photography", color: "var(--photo)" },
  { name: "Projection", color: "var(--proj)" },
  { name: "Excerpts", color: "var(--exc)" }
];

export const DEFAULT_PEOPLE = [
  "Inioluwa", "Dada", "Seyi", "Ayomide", "Deborah", "Tolu",
  "Daniel Abiodun", "Ayanfe", "Pelumi Evang", "Joy", "Torere", "Andrew"
];

// A service is one Tuesday/Thursday/Sunday: { Videography: [...], Photography: [...], ... }
export const emptyService = () => Object.fromEntries(ROLES.map(r => [r.name, []]));

export const normalizeService = raw => {
  const base = emptyService();
  if (!raw || typeof raw !== "object") return base;
  ROLES.forEach(r => {
    const list = raw[r.name];
    if (Array.isArray(list)) base[r.name] = list.filter(x => typeof x === "string");
  });
  return base;
};

export const countService = s => (s ? ROLES.reduce((n, r) => n + s[r.name].length, 0) : 0);

export const cloneService = s => JSON.parse(JSON.stringify(s || emptyService()));

export const shuffle = list => {
  const a = list.slice();
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
};

// Split people into one group per role, then rotate the groups through the roles
// service by service, so across a month everyone takes each role in turn.
export const autoMonth = (people, serviceKeys) => {
  const order = shuffle(people);
  const size = Math.ceil(order.length / ROLES.length);
  const groups = ROLES.map((_, i) => order.slice(i * size, (i + 1) * size));
  const out = {};
  serviceKeys.forEach((key, si) => {
    const s = emptyService();
    ROLES.forEach((r, ri) => {
      s[r.name] = groups[(ri + si) % ROLES.length].slice();
    });
    out[key] = s;
  });
  return out;
};
