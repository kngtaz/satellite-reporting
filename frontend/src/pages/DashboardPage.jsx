import React, { useEffect, useState } from 'react';
import {
  Alert, Button, Card, CardBody, CardTitle, Gallery, GalleryItem,
  PageSection, PageSectionVariants, Spinner, Title
} from '@patternfly/react-core';
import { SyncAltIcon } from '@patternfly/react-icons';
import { api } from '../services/api';
import MetricCard from '../components/MetricCard';
import HostTable from '../components/HostTable';
import SourceChart from '../components/SourceChart';

export default function DashboardPage() {
  const [data, setData] = useState(null);
  const [error, setError] = useState(null);
  const [runMessage, setRunMessage] = useState(null);

  const load = () => api.summary().then(setData).catch((e) => setError(e.message));
  useEffect(() => { load(); }, []);

  const consolidate = async () => {
    try {
      const result = await api.consolidate();
      setRunMessage(`${result.message}: ${result.processed_hosts} hosts`);
      await load();
    } catch (e) { setError(e.message); }
  };

  if (!data) return <PageSection><Spinner aria-label="Loading report" /></PageSection>;

  return <>
    <PageSection variant={PageSectionVariants.light}>
      <Title headingLevel="h1">Enterprise Satellite Reporting</Title>
      <p>Consolidated current-state reporting across source systems.</p>
      <Button icon={<SyncAltIcon />} onClick={consolidate}>Run consolidation</Button>
      {runMessage && <Alert isInline variant="success" title={runMessage} style={{ marginTop: 16 }} />}
      {error && <Alert isInline variant="danger" title={error} style={{ marginTop: 16 }} />}
    </PageSection>

    <PageSection>
      <Gallery hasGutter minWidths={{ default: '220px' }}>
        <GalleryItem><MetricCard title="Hosts" value={data.totals.hosts} /></GalleryItem>
        <GalleryItem><MetricCard title="Compliant" value={data.totals.compliant} /></GalleryItem>
        <GalleryItem><MetricCard title="Non-compliant" value={data.totals.noncompliant} /></GalleryItem>
        <GalleryItem><MetricCard title="High / Critical Risk" value={data.totals.at_risk} /></GalleryItem>
      </Gallery>
    </PageSection>

    <PageSection>
      <Card><CardTitle>Compliance by source</CardTitle><CardBody><SourceChart rows={data.by_source} /></CardBody></Card>
    </PageSection>

    <PageSection>
      <Card><CardTitle>Consolidated hosts</CardTitle><CardBody><HostTable hosts={data.hosts} /></CardBody></Card>
    </PageSection>
  </>;
}
