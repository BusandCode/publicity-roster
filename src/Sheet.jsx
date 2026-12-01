import { useEffect, useState } from "react";
import { ROLES, countService } from "./roster.js";
import { fmt, monthLabel } from "./dates.js";
import { downloadMonthPdf } from "./pdf.js";

// Side panel listing every service in the month with each task and who is on it.
export default function Sheet({ monthKey, dates, planOf, today, active, onPick, onClose, onError }) {
  const [making, setMaking] = useState(false);

  useEffect(() => {
    const onKey = e => { if (e.key === "Escape") onClose(); };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [onClose]);

  const pdf = async () => {
    setMaking(true);
    try {
      await downloadMonthPdf({ monthKey, dates, planOf });
    } catch (e) {
      onError("Couldn't make the PDF. Check your connection and try again.");
    }
    setMaking(false);
  };

  const filled = dates.filter(s => countService(planOf(s.key)) > 0).length;

  return (
    <aside className="sheet" aria-label="Roster sheet">
      <div className="sheet-head">
        <div>
          <h2>Roster sheet</h2>
          <small>{monthLabel(monthKey)} · {filled} of {dates.length} services planned</small>
        </div>
        <button className="icon-btn" aria-label="Close roster sheet" onClick={onClose}>×</button>
      </div>
      <button className="btn primary block" onClick={pdf} disabled={making}>
        {making ? "Making PDF…" : "Download PDF"}
      </button>
      <div className="sheet-list">
        {dates.map(s => {
          const plan = planOf(s.key);
          return (
            <article
              key={s.key}
              className={`svc${s.key < today ? " past" : ""}${s.key === active ? " current" : ""}`}
            >
              <button className="svc-date" onClick={() => onPick(s.key)} aria-label={`Open ${s.day} ${fmt(s.date)}`}>
                <span>{s.day}, {fmt(s.date)}</span>
                {s.key === today ? <em>Today</em> : null}
                <span className="go" aria-hidden="true">›</span>
              </button>
              <dl>
                {ROLES.map(r => (
                  <div key={r.name} style={{ "--c": r.color }}>
                    <dt>{r.name}</dt>
                    <dd className={plan[r.name].length ? "" : "dim"}>
                      {plan[r.name].length ? plan[r.name].join(", ") : "Not assigned"}
                    </dd>
                  </div>
                ))}
              </dl>
            </article>
          );
        })}
      </div>
    </aside>
  );
}
