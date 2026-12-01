import { DAY_OF_WEEKDAY } from "./roster.js";

const pad = n => String(n).padStart(2, "0");

export const keyOf = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
export const monthKeyOf = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}`;

export const parseKey = k => {
  const [y, m, d] = k.split("-").map(Number);
  return new Date(y, m - 1, d || 1);
};

export const shiftMonth = (mk, n) => {
  const d = parseKey(mk);
  return monthKeyOf(new Date(d.getFullYear(), d.getMonth() + n, 1));
};

export const fmt = (d, withYear) =>
  d.toLocaleDateString("en-GB", withYear ? { day: "numeric", month: "short", year: "numeric" } : { day: "numeric", month: "short" });

export const monthLabel = mk => parseKey(mk).toLocaleDateString("en-GB", { month: "long", year: "numeric" });

// Every Tuesday, Thursday and Sunday in the month, in date order.
export const servicesIn = mk => {
  const first = parseKey(mk);
  const out = [];
  for (let d = new Date(first); d.getMonth() === first.getMonth(); d.setDate(d.getDate() + 1)) {
    const day = DAY_OF_WEEKDAY[d.getDay()];
    if (day) out.push({ key: keyOf(d), day, date: new Date(d) });
  }
  return out;
};

// Used only to carry over data saved by the old weekly version.
const OLD_DAY_OFFSET = { Tuesday: 1, Thursday: 3, Sunday: 6 };
export const dateOfWeekDay = (weekKey, day) => {
  const d = parseKey(weekKey);
  d.setDate(d.getDate() + OLD_DAY_OFFSET[day]);
  return keyOf(d);
};
