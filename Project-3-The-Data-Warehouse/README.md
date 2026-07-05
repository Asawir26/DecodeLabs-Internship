# Project 3 — The Data Warehouse
**AWS RDS (MariaDB) + EC2 Bastion Host + SSH Tunneling**

## Scenario

An e-commerce company is struggling with Excel sheets to manage customer data. As their user base grows, they need a robust, scalable, and secure cloud database to store user records reliably — with zero risk of data corruption, loss, or unauthorized access.

## Mission

Act as a Cloud Infrastructure Engineer — provision a managed relational database using AWS RDS, isolate it inside a private subnet, secure it with strict firewall rules, and connect to it through a hardened SSH tunnel via an EC2 Bastion Host. Create a structured Interns table, insert dummy records, and verify data persistence.

---

## Architecture

```
Local Terminal (MariaDB Client)
        │
        │  SSH Tunnel (Port 3307 → 3306)
        ▼
EC2 Bastion Host (Public Subnet)    ← project3-bastion
        │                              Amazon Linux 2023
        │  Port Forwarding (Port 3306)  t3.micro
        ▼
RDS MariaDB Instance (Private Subnet) ← project3-db
        │                                MariaDB 10.11
        │                                db.t3.micro | 20GB gp2
        ▼
    decodelabs database
        └── Interns table
```

**Why a Bastion Host?**
The RDS instance lives in a private subnet with no public IP — it is completely unreachable from the internet. The only way in is through the EC2 Bastion Host, which acts as a secure bridge. This is standard production architecture for database security.

---

## Implementation

### AWS Services Used
- **Amazon RDS** — Managed relational database service (MariaDB engine)
- **Amazon EC2** — Bastion Host for secure tunneled access
- **VPC + Subnets** — Network isolation (public subnet for EC2, private subnet for RDS)
- **Security Groups** — Firewall rules controlling traffic at instance level

---

### Phase 1 — Provisioning the RDS Instance

**RDS Configuration:**

| Setting | Value |
|---|---|
| Instance Identifier | `project3-db` |
| Engine | MariaDB 10.11 |
| Instance Class | db.t3.micro (Free Tier) |
| Storage | 20 GB General Purpose SSD (gp2) |
| Region | ap-south-1 (Mumbai) |
| Public Access | **No** (private subnet only) |
| Parameter Group | `project3-params` (custom) |

**Why MariaDB over MySQL?**
MariaDB is a community-driven fork of MySQL with identical SQL syntax. It was chosen because the local development environment also runs MariaDB — ensuring consistency between local and cloud environments.

**Why disable Public Access?**
A publicly accessible database endpoint gets scanned and attacked by bots within minutes of creation. Private access forces all connections to route through the controlled Bastion Host — the only authorized entry point.

---

### Phase 2 — Launching the EC2 Bastion Host

**EC2 Configuration:**

| Setting | Value |
|---|---|
| Instance Name | `project3-bastion` |
| AMI | Amazon Linux 2023 |
| Instance Type | t3.micro (Free Tier) |
| Key Pair | `project3-key.pem` (RSA) |
| Subnet | Public subnet (auto-assign public IP enabled) |
| Security Group | `launch-wizard-2` |

The Bastion Host is intentionally minimal — it runs no services and hosts no data. Its only purpose is to act as a secure relay between the internet and the private RDS instance.

---

### Phase 3 — Configuring Security Groups

Two security groups work together to enforce the network perimeter:

**EC2 Bastion Security Group (`launch-wizard-2`):**

| Type | Port | Source | Reason |
|---|---|---|---|
| SSH | 22 | My IP only | Admin-only access to the bastion |

**RDS Security Group (`project3-rds-sg`):**

| Type | Port | Source | Reason |
|---|---|---|---|
| MySQL/Aurora | 3306 | `launch-wizard-2` (sg-094761b9650c7748c) | Only EC2 bastion can reach RDS |

**Key principle:** The RDS security group does not reference an IP address — it references the EC2's *security group ID*. This means only instances belonging to that security group can connect. Even if someone obtained the RDS endpoint, they cannot connect without first accessing the EC2.

---

### Phase 4 — Custom Parameter Group (SSL Fix)

RDS by default enforces SSL-only connections (`require_secure_transport = ON`). Since the connection routes through an SSH tunnel (which is already encrypted), SSL on the database layer is redundant. A custom parameter group was created to allow unencrypted connections through the tunnel:

| Setting | Value |
|---|---|
| Parameter Group Name | `project3-params` |
| `require_secure_transport` | `OFF` |

**Why is the SSH tunnel already secure?**
SSH encrypts all traffic end-to-end using asymmetric cryptography. Adding SSL on top of an SSH tunnel is double encryption — unnecessary for this architecture.

---

### Phase 5 — Opening the SSH Tunnel

Since local port 3306 was already occupied by the local MariaDB installation, the tunnel was mapped to port 3307:

```bash
# Fix key permissions (required — SSH refuses loose permissions)
chmod 400 project3-key.pem

# Open the SSH tunnel
# Maps localhost:3307 → EC2 → RDS:3306
ssh -i "project3-key.pem" \
    -L 3307:project3-db.cjysgc2gomfc.ap-south-1.rds.amazonaws.com:3306 \
    ec2-user@65.0.169.80 \
    -N -v
```

| Flag | Meaning |
|---|---|
| `-i project3-key.pem` | Authenticate with this private key |
| `-L 3307:RDS-ENDPOINT:3306` | Forward local port 3307 through EC2 to RDS port 3306 |
| `-N` | Don't execute any remote command — just keep the tunnel open |
| `-v` | Verbose output for debugging |

**Why port 3307 instead of 3306?**
The local MariaDB installation was already listening on port 3306. Running `sudo netstat -tlnp | grep 3306` confirmed the conflict. Mapping the tunnel to 3307 bypasses the local service entirely.

---

### Phase 6 — Connecting via MariaDB Client

With the tunnel running in Terminal 1, a second terminal connects through it:

```bash
mysql -h 127.0.0.1 -P 3307 -u admin -p --protocol=TCP --skip-ssl
```

| Flag | Meaning |
|---|---|
| `-h 127.0.0.1` | Connect to localhost (tunnel intercepts and forwards) |
| `-P 3307` | Use port 3307 (our tunnel port) |
| `-u admin` | RDS master username |
| `--protocol=TCP` | Force TCP (prevents falling back to local socket) |
| `--skip-ssl` | Disable SSL (already secured by SSH tunnel) |

---

### Phase 7 — Schema Engineering (DDL)

```sql
-- Create the database
CREATE DATABASE decodelabs;
USE decodelabs;

-- Create the Interns table
CREATE TABLE Interns (
    InternID  INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName  VARCHAR(50) NOT NULL,
    Email     VARCHAR(100) UNIQUE NOT NULL
);
```

**Why these constraints?**

| Constraint | Column | Purpose |
|---|---|---|
| `PRIMARY KEY` | InternID | Uniquely identifies every row — no duplicate IDs |
| `NOT NULL` | FirstName, LastName | Critical fields cannot be left empty |
| `UNIQUE` | Email | No two interns can share the same email address |
| `NOT NULL` | Email | Email is mandatory — cannot be skipped |
| `VARCHAR(n)` | All text fields | Variable-length storage — only uses space actually needed |

---

### Phase 8 — Populating the Table (DML)

```sql
-- Insert multiple records in a single batch statement
INSERT INTO Interns (InternID, FirstName, LastName, Email)
VALUES
  (1, 'FirstName', 'LastName', 'email1@decodelabs.com'),
  (2, 'FirstName', 'LastName', 'email2@decodelabs.com'),
  (3, 'FirstName', 'LastName', 'email3@decodelabs.com');
```

---

### Phase 9 — Verifying Data Persistence

```sql
SELECT * FROM Interns;
```

A successful result confirms:
- RDS instance is live and reachable
- SSH tunnel is correctly forwarding traffic
- Schema constraints are valid and enforced
- Data is permanently written to disk (not just in memory)

---

## Deployment Details

| Field | Detail |
|---|---|
| **RDS Endpoint** | `project3-db.cjysgc2gomfc.ap-south-1.rds.amazonaws.com` |
| **Database** | `decodelabs` |
| **Table** | `Interns` |
| **Engine** | MariaDB 10.11 |
| **Region** | ap-south-1 (Mumbai) |
| **EC2 Bastion IP** | `65.0.169.80` |
| **Tunnel Port** | 3307 (local) → 3306 (RDS) |
| **Cost** | ~$0.00 (Free Tier) |

---

## Obstacles & Resolutions

| Problem | Root Cause | Fix |
|---|---|---|
| `Access Denied` on connect | Forgotten RDS master password | Reset password via RDS → Modify → Apply immediately |
| `Lost connection at handshake` | RDS security group sourced from itself instead of EC2 | Deleted wrong rule, added correct rule referencing EC2 security group ID |
| `ERROR 3159` SSL required | RDS default enforces `require_secure_transport=ON` | Created custom parameter group `project3-params`, set `require_secure_transport=OFF` |
| Port 3306 conflict | Local MariaDB already listening on 3306 | Remapped SSH tunnel to port 3307 |
| `ssl-mode=DISABLED` unknown | Local client is MariaDB not MySQL (different SSL flags) | Used `--skip-ssl` flag instead |

---

## Key Concepts Learned

**DBaaS vs Self-Managed Databases**
RDS is Database-as-a-Service — AWS handles hardware, OS patching, automated backups, and replication. You manage only the schema and data. Self-managed means installing MySQL on an EC2 yourself and handling everything manually.

**Private Subnet Isolation**
A private subnet has no route to an Internet Gateway — resources inside it are unreachable from the public internet by design. This is the standard pattern for databases in production cloud architecture.

**Security Group Chaining**
Instead of hardcoding IP addresses in security group rules, referencing another security group as the source is far more robust. Any instance in that group can connect — no IP management needed as instances scale or restart with new IPs.

**SSH Tunneling**
Port forwarding through SSH allows secure access to resources in private networks. The local machine creates an encrypted channel to a public jump server (Bastion), which then proxies the connection to the private resource. The application has no idea it's going through a tunnel — it just connects to localhost.

**DDL vs DML**
DDL (Data Definition Language) defines structure — `CREATE TABLE`, `DROP TABLE`, `ALTER TABLE`. DML (Data Manipulation Language) handles data — `INSERT`, `SELECT`, `UPDATE`, `DELETE`. Both are essential layers of SQL.

**ACID Compliance**
RDS (relational) guarantees Atomicity, Consistency, Isolation, Durability. Every INSERT either fully succeeds or fully fails — no partial writes. Data written to disk survives crashes, reboots, and power failures.

---

## Files in This Directory

| File | Purpose |
|---|---|
| `sql-scripts/schema.sql` | DDL — Creates the `decodelabs` database and `Interns` table |
| `sql-scripts/seed.sql` | DML — Inserts dummy intern records |
| `sql-scripts/verify.sql` | Query to verify data persistence |

---


