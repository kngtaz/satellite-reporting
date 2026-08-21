export function compliancePercentage(summary) {
  const compliant = Number(summary?.compliant || 0);
  const nonCompliant = Number(summary?.non_compliant || 0);
  const total = compliant + nonCompliant;
  return total === 0 ? 0 : Math.round((compliant / total) * 1000) / 10;
}

export function sourceChartData(rows = []) {
  return rows.map((row) => ({
    name: row.source || row.name || 'Unknown',
    compliant: Number(row.compliant || 0),
    nonCompliant: Number(row.non_compliant || 0)
  }));
}
