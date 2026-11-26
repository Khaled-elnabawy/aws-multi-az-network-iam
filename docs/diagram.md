```mermaid
flowchart TB
  Internet((Internet)) --- IGW[Internet Gateway]
  subgraph VPC["VPC 10.0.0.0/16"]
    subgraph AZa["AZ eu-west-1a"]
      PUBA["Public 10.0.1.0/24<br/>NAT GW + EIP"]
      PRIVA["Private 10.0.11.0/24<br/>App instance"]
    end
    subgraph AZb["AZ eu-west-1b"]
      PUBB["Public 10.0.2.0/24<br/>NAT GW + EIP"]
      PRIVB["Private 10.0.12.0/24"]
    end
  end
  IGW --- PUBA
  IGW --- PUBB
  PRIVA -->|0.0.0.0/0| PUBA
  PRIVB -->|0.0.0.0/0| PUBB
  PRIVA -.->|IAM role: S3 GetObject on reports/*| S3[(S3 bucket)]
```
