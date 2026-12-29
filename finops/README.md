# Monthly AWS Cost Reports — KAN-40

## Purpose

Generate monthly AWS cost reports by account and service
for Management, Dev, and Prod.

## Prerequisites

- AWS CLI v2
- Bash
- AWS SSO access with Cost Explorer permissions

## Authentication

```bash
aws sso login --profile infra26a-management
```

## Generate a report

```bash
./finops/monthly-cost-report.sh 2026-12-01 2026-12-30
```

The end date is exclusive.

## Output

JSON reports are saved in:

`~/Downloads/finops-reports/`

Reports include AWS account, service, unblended cost,
reporting period, and estimated billing status.

## Cost

AWS Cost Explorer API charges $0.01 per page.
No additional AWS infrastructure is required.

## References

- [AWS Cost Explorer API](https://docs.aws.amazon.com/cost-management/latest/userguide/ce-api.html)
- [AWS CLI GetCostAndUsage](https://docs.aws.amazon.com/cli/latest/reference/ce/get-cost-and-usage.html)