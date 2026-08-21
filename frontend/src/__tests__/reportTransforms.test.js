import { describe, expect, it } from 'vitest';
import { compliancePercentage, sourceChartData } from '../services/reportTransforms';

describe('reportTransforms', () => {
  it('calculates compliance percentage', () => {
    expect(compliancePercentage({ compliant: 90, non_compliant: 10 })).toBe(90);
  });

  it('normalizes chart values to numbers', () => {
    expect(sourceChartData([{ source: 'Enterprise', compliant: '12', non_compliant: '3' }]))
      .toEqual([{ name: 'Enterprise', compliant: 12, nonCompliant: 3 }]);
  });
});
