import React from 'react';
import { Card, CardBody, CardTitle, Content } from '@patternfly/react-core';

export default function MetricCard({ title, value }) {
  return (
    <Card isFullHeight>
      <CardTitle>{title}</CardTitle>
      <CardBody><Content component="p" style={{ fontSize: '2rem', fontWeight: 600 }}>{value}</Content></CardBody>
    </Card>
  );
}
