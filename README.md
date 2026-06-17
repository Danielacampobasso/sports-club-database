# Sports Club Management Database

Database coursework for **Databases** (Bases de Dados) in the Cybersecurity &
Computer Networks degree (LSIRC) at ESTG / IPP.

A complete **SQL Server (T-SQL)** database for managing a sports club: players,
guardians, coaches, age groups, seasons, registrations, training sessions,
attendance, fees and payments, plus an automated alert system.

---

## What it includes

- **17 normalized tables** (up to 3rd Normal Form) with primary/foreign keys,
  `CHECK`, `UNIQUE` and `DEFAULT` constraints, and a filtered index.
- **8 views** for common queries (players per age group, attendance rates,
  overdue fees, pending alerts, most committed players, etc.).
- **9 stored procedures** for the main operations (register a player, record
  attendance, register a payment, calculate attendance, renew federative
  registration, validate a registration…).
- **5 triggers** that automate business logic — generating attendance and
  federative alerts, marking fees as paid, auto-creating attendance records when
  a training session is inserted, and preventing attendance on future sessions.
- **3 functions** (calculate age, attendance rate, total fees owed).
- **Sample data** to test everything end to end.

The scripts are **idempotent** — they can be run multiple times without errors.

---

## Files

| File | Description |
|------|-------------|
| [`01_modelo_fisico.sql`](01_modelo_fisico.sql) | Physical model — the 17 tables and their constraints |
| [`02_constraints_views_procedures_triggers.sql`](02_constraints_views_procedures_triggers.sql) | Extra constraints, indexes, sample data, views, procedures, triggers and functions |

## How to run

1. In SQL Server Management Studio (SSMS), create the database:
   ```sql
   CREATE DATABASE GestaoClubeDesportivo;
   ```
2. Run `01_modelo_fisico.sql` to create the tables.
3. Run `02_constraints_views_procedures_triggers.sql` to add the rest and load sample data.

---

## Tech

`SQL Server` · `T-SQL` · database normalization (1NF→3NF) · views · stored procedures · triggers · functions

---

*Academic project (group work) — ESTG / IPP, LSIRC. Comments and identifiers are in Portuguese.*
