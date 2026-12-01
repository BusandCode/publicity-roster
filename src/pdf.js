import { ROLES } from "./roster.js";
import { fmt, monthLabel } from "./dates.js";

// Print colours for each role (the light-theme colours from styles.css).
const ROLE_RGB = {
  Videography: [214, 51, 108],
  Photography: [232, 137, 12],
  Projection: [11, 143, 106],
  Excerpts: [112, 72, 232]
};
const INK = [16, 26, 51];
const MUTED = [93, 103, 131];

// The PDF library is only downloaded when someone actually asks for a PDF.
export async function downloadMonthPdf({ monthKey, dates, planOf }) {
  const [{ jsPDF }, { autoTable }] = await Promise.all([import("jspdf"), import("jspdf-autotable")]);
  const doc = new jsPDF({ orientation: "landscape", unit: "pt", format: "a4" });
  const pageW = doc.internal.pageSize.getWidth();
  const margin = 36;

  doc.setFont("helvetica", "bold");
  doc.setFontSize(20);
  doc.setTextColor(...INK);
  doc.text(`Media team roster - ${monthLabel(monthKey)}`, margin, margin + 14);
  doc.setFont("helvetica", "normal");
  doc.setFontSize(10);
  doc.setTextColor(...MUTED);
  doc.text(`${dates.length} services: every Tuesday, Thursday and Sunday. Generated ${fmt(new Date(), true)}.`, margin, margin + 32);

  const body = dates.map(s => {
    const plan = planOf(s.key);
    return [`${s.day.slice(0, 3)} ${fmt(s.date)}`, ...ROLES.map(r => (plan[r.name].length ? plan[r.name].join(", ") : "-"))];
  });

  autoTable(doc, {
    startY: margin + 46,
    margin: { left: margin, right: margin },
    head: [["Date", ...ROLES.map(r => r.name)]],
    body,
    theme: "grid",
    styles: { font: "helvetica", fontSize: 10, cellPadding: 6, textColor: INK, lineColor: [217, 222, 233], lineWidth: 0.5, valign: "middle" },
    headStyles: { fontStyle: "bold", textColor: [255, 255, 255], fillColor: INK },
    columnStyles: { 0: { fontStyle: "bold", cellWidth: 78 } },
    didParseCell: data => {
      if (data.section === "head" && data.column.index > 0) {
        data.cell.styles.fillColor = ROLE_RGB[ROLES[data.column.index - 1].name];
      }
      if (data.section === "body") {
        if (dates[data.row.index].day === "Sunday") data.cell.styles.fillColor = [244, 246, 251];
        if (data.cell.raw === "-") data.cell.styles.textColor = MUTED;
      }
    },
    didDrawPage: () => {
      const h = doc.internal.pageSize.getHeight();
      doc.setFontSize(9);
      doc.setTextColor(...MUTED);
      doc.text(`Page ${doc.getNumberOfPages()}`, pageW - margin, h - 18, { align: "right" });
    }
  });

  doc.save(`media-roster-${monthKey}.pdf`);
}
