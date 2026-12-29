# InfoCell Database Lab

A MySQL database lab for an IT repair and maintenance service, adapted from academic coursework. The focus is relational modeling, business rules, access management and operational reporting.

**Public portfolio edition** — a fresh Git history, with newly written synthetic seed data. Original reports, personal records, credentials and media links are excluded.

## Data model

```mermaid
erDiagram
    CLIENTES ||--o{ APARELHOS : owns
    CLIENTES ||--o{ ORDENS_SERVICO : requests
    APARELHOS ||--o{ ORDENS_SERVICO : receives
    FUNCIONARIOS ||--o{ ORDENS_SERVICO : handles
    ORDENS_SERVICO ||--o{ ORDEM_SERVICO_SERVICOS : includes
    SERVICOS ||--o{ ORDEM_SERVICO_SERVICOS : defines
    ORDENS_SERVICO ||--o{ ORDEM_SERVICO_PECAS : consumes
    PECAS ||--o{ ORDEM_SERVICO_PECAS : stocked
    ORDENS_SERVICO ||--o{ PAGAMENTOS : receives
    ORDENS_SERVICO ||--o| GARANTIAS : covers
```

## What's included

| Component | Practice |
|---|---|
| 01–02 | Schema, foreign keys, constraints and synthetic fixtures |
| 03–05 | Reporting views, stored functions and triggers |
| 06 | Query plans and indexes |
| 07 | Privilege templates using roles without embedded credentials |
| 08–09 | Dimensional model and analytical queries |
| 10 | Expected-result queries for a fresh lab |

## Run locally

Target: MySQL 8.x, on a disposable local test instance. The schema creates a new database and does not drop an existing one. Stop on any error. Do not run on a production server.

Run from this repository using an administrative **lab** account, with the password entered interactively. Triggers are installed before the synthetic fixtures.

```bash
set -e
for script in 01_criacao_banco_tabelas.sql 03_views.sql 04_functions.sql 05_triggers.sql 02_inserts.sql 06_otimizacao_performance.sql 08_dw.sql 09_5consultas.sql 10_checks.sql; do
  mysql -u root -p < "$script"
done
```

The six check queries should each return `passed = 1`. Script 07 is optional and requires role-administration privileges. Assign roles only to locally created restricted accounts; no password is stored in this repository.

Example logical backup with an appropriately authorized local account:

```bash
mysqldump -u backup_lab -p --single-transaction --routines --triggers infocell_manutencao > infocell.sql
```

Keep dumps private; verify restore separately on a disposable database. The example assumes that the local backup account has the necessary privileges, including access to routines. Do not commit backup files.

## Status and limits

This public edition preserves the original academic SQL structure while replacing seed records, removing destructive database initialization and embedded passwords, and correcting warehouse aggregation of equal-valued installments. The performance exercise contains EXPLAIN queries and proposed indexes, not verified benchmark improvements.

Static review completed; execution in MySQL, role setup and backup/restore have not been verified in this edition. This is not a production deployment.

---

**Português:** Laboratório acadêmico de banco de dados para manutenção de equipamentos de TI. A versão pública contém somente código revisado, registros simulados e documentação, com histórico independente do material original. As validações operacionais ainda precisam ser executadas em uma instância descartável do MySQL.
