import React from 'react';
import { Chart, ChartAxis, ChartBar, ChartGroup, ChartLegend } from '@patternfly/react-charts/victory';

export default function SourceChart({ rows }) {
  const compliant = rows.map((r) => ({ x: r.name, y: r.compliant }));
  const noncompliant = rows.map((r) => ({ x: r.name, y: r.noncompliant }));

  return (
    <div style={{ height: 360 }}>
      <Chart
        ariaDesc="Host compliance by Satellite source"
        ariaTitle="Compliance by source"
        height={350}
        width={850}
        padding={{ bottom: 100, left: 60, right: 30, top: 30 }}
        legendComponent={<ChartLegend data={[{ name: 'Compliant' }, { name: 'Non-compliant' }]} orientation="horizontal" />}
        legendPosition="bottom"
        domainPadding={{ x: [30, 30] }}
      >
        <ChartAxis tickFormat={(x) => x.length > 18 ? `${x.slice(0, 18)}…` : x} />
        <ChartAxis dependentAxis />
        <ChartGroup offset={18}>
          <ChartBar data={compliant} />
          <ChartBar data={noncompliant} />
        </ChartGroup>
      </Chart>
    </div>
  );
}
