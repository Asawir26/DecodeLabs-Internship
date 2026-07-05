# Project 2 — The Server Commander
**AWS EC2 + Linux + Apache Web Server Deployment**

## Scenario

A startup needs a dedicated server environment with full OS-level control to install custom software and security patches. Unlike managed services, this requires provisioning and administering a real virtual machine from scratch.

## Mission

Act as a SysAdmin — provision a Linux virtual machine on AWS EC2, secure it with proper firewall rules, connect via SSH, install Apache, and deploy a live custom webpage.

---

## Architecture

```
Browser → HTTP Request (Port 80)
                ↓
        AWS Security Group (Firewall)
          [Port 22:  SSH   — My IP Only]
          [Port 80:  HTTP  — Anywhere  ]
          [Port 443: HTTPS — Anywhere  ]
                ↓
        EC2 Instance (Amazon Linux 2023)
          └── Apache Web Server (httpd)
                └── /var/www/html/index.html
```

---

## Implementation

### AWS Services Used
- **Amazon EC2** — Virtual machine (IaaS compute)
- **Security Groups** — Firewall / network access control
- **Key Pairs** — Cryptographic SSH authentication

---

### Phase 1 — Provisioning the Instance

**EC2 Configuration:**

| Setting | Value |
|---|---|
| Instance Name | `Server-Commander-01` |
| AMI (OS) | Amazon Linux 2023 |
| Instance Type | t3.micro (Free Tier) |
| Key Pair | `server-commander-key.pem` (RSA, .pem format) |
| Region | ap-south-1 (Mumbai) |

**How EC2 Works:**
AWS runs a hypervisor (Nitro System) on physical hardware that partitions it into isolated Virtual Machines. When you launch an instance, you're allocated a slice of that physical machine with dedicated vCPU, RAM, and storage — fully isolated from other tenants.

---

### Phase 2 — Securing the Perimeter

**Security Group Inbound Rules:**

| Type | Port | Source | Reason |
|---|---|---|---|
| SSH | 22 | My IP only | Restrict remote access to admin only |
| HTTP | 80 | 0.0.0.0/0 | Allow public web traffic |
| HTTPS | 443 | 0.0.0.0/0 | Allow secure web traffic |

**Why restrict SSH to My IP?**
Port 22 open to the world is one of the most common attack vectors — bots continuously scan the internet for open SSH ports. Restricting to your IP closes this attack surface entirely.

---

### Phase 3 — SSH Connection

**Securing the private key (mandatory before connecting):**
```bash
chmod 400 server-commander-key.pem
```
SSH refuses to use a key file with loose permissions. `chmod 400` sets the file to owner-read-only.

**Connecting to the server:**
```bash
ssh -i server-commander-key.pem ec2-user@<PUBLIC_IP>
```

| Flag | Meaning |
|---|---|
| `-i server-commander-key.pem` | Use this private key for authentication |
| `ec2-user` | Default username for Amazon Linux AMIs |
| `@<PUBLIC_IP>` | The server's public IPv4 address |

---

### Phase 4 — Installing Apache

All commands run inside the EC2 instance via SSH:

```bash
# Update package repository
sudo dnf update -y

# Install Apache (httpd)
sudo dnf install httpd -y

# Start the web server
sudo systemctl start httpd

# Enable auto-start on reboot
sudo systemctl enable httpd

# Verify it's running
sudo systemctl status httpd
```

**Apache on Amazon Linux:**
Apache's package name is `httpd` on Amazon Linux (not `apache2` like on Ubuntu). The web root where files are served from is `/var/www/html/`.

---

### Phase 5 — Deploying the Custom Webpage

Apache serves files from `/var/www/html/` by default.

```bash
# Navigate to web root
cd /var/www/html

# Edit the default index page
sudo nano index.html
```

Replaced the default Apache page with a custom "Welcome to DecodeLabs" page. Then reloaded Apache to apply changes:

```bash
sudo systemctl restart httpd
```

---

## Live Deployment

| Field | Detail |
|---|---|
| **Public IP** | `<43.205.211.214>` |
| **OS** | Amazon Linux 2023 |
| **Web Server** | Apache (httpd) |
| **Instance Type** | t3.micro |

---

## Key Concepts Learned

**IaaS vs Serverless**
EC2 is Infrastructure as a Service — you manage the OS, software, and security. S3 static hosting is serverless — AWS manages everything below your files. IaaS gives full control; serverless gives zero maintenance.

**Shared Responsibility Model**
AWS secures the physical data center, hardware, and hypervisor. You are responsible for the guest OS, firewall rules, access management, and data. "AWS secures the concrete. You secure the logic."

**SSH Key Authentication**
Public-key cryptography replaces passwords for server access. The public key lives on the server; the private key (.pem) stays on your machine and is never shared. Losing the private key means losing access permanently.

**Hypervisor Logic**
AWS Nitro System partitions physical hardware into isolated VMs. Each EC2 instance is a guest that shares physical resources but is completely isolated from other tenants.

---

## Files in This Directory

| File | Purpose |
|---|---|
| `apache-config/index.html` | Custom DecodeLabs welcome page deployed to Apache web root |

> **Note:** The `.pem` private key is NOT included in this repository. Private keys must never be committed to version control.

---

## Screenshots

### EC2 instance
![ec2 Running](./screenshots/ec2-running.png)

### Apache running status
![Apache Status](./screenshots/apache-status.png)

### Live Site in Browser
![Live Site](./screenshots/live-webpage.png)
