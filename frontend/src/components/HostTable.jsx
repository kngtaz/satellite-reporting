import React from 'react';
import { Label } from '@patternfly/react-core';
import { Table, Thead, Tr, Th, Tbody, Td } from '@patternfly/react-table';

const complianceLabel = (value) => (
  <Label color={value === 'compliant' ? 'green' : 'red'}>{value || 'unknown'}</Label>
);

export default function HostTable({ hosts }) {
  return (
    <Table aria-label="Consolidated hosts" variant="compact">
      <Thead><Tr>
        <Th>Host</Th><Th>Source</Th><Th>Organization</Th><Th>OS</Th><Th>Compliance</Th><Th>Risk</Th><Th>Subscription</Th>
      </Tr></Thead>
      <Tbody>
        {hosts.map((h) => <Tr key={h.id}>
          <Td dataLabel="Host">{h.hostname}</Td>
          <Td dataLabel="Source">{h.source}</Td>
          <Td dataLabel="Organization">{h.organization}</Td>
          <Td dataLabel="OS">{h.operating_system}</Td>
          <Td dataLabel="Compliance">{complianceLabel(h.compliance_status)}</Td>
          <Td dataLabel="Risk"><Label color={['critical','high'].includes(h.security_risk) ? 'red' : 'blue'}>{h.security_risk}</Label></Td>
          <Td dataLabel="Subscription">{h.subscription_status}</Td>
        </Tr>)}
      </Tbody>
    </Table>
  );
}
