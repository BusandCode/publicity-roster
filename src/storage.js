// Reads roster data the older versions of this app saved in the browser, so the admin
// can copy it into the online roster once.
import { DAYS, countService, normalizeService } from "./roster.js";
import { dateOfWeekDay } from "./dates.js";

const read = key => {
  try {
    const raw = localStorage.getItem(key);
    return raw ? JSON.parse(raw) : null;
  } catch (e) {
    return null;
  }
};

const isDateKey = k => /^\d{4}-\d{2}-\d{2}$/.test(k);

export function loadLocal() {
  const services = {};
  const weeks = read("media-roster:weeks");
  if (weeks && typeof weeks === "object") {
    Object.keys(weeks).forEach(wk => {
      if (!isDateKey(wk) || !weeks[wk]) return;
      DAYS.forEach(day => {
        const s = normalizeService(weeks[wk][day]);
        if (countService(s) > 0) services[dateOfWeekDay(wk, day)] = s;
      });
    });
  }
  const monthly = read("media-roster:services");
  if (monthly && typeof monthly === "object") {
    Object.keys(monthly).forEach(k => {
      const s = normalizeService(monthly[k]);
      if (isDateKey(k) && countService(s) > 0) services[k] = s;
    });
  }
  const p = read("media-roster:people");
  const people = Array.isArray(p) ? p.filter(x => typeof x === "string") : [];
  return { services, people };
}
