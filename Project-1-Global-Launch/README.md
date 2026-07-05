# Project 1 — The Global Launch
**AWS S3 Static Website Hosting**

## Scenario

A client needs a personal portfolio website accessible globally with zero server maintenance and minimal cost. The solution must load instantly from anywhere in the world without provisioning or managing any servers.

## Mission

Deploy a static portfolio website using AWS S3 object storage — no EC2, no server, no OS management. Pure serverless hosting with global accessibility.

---

## Architecture

```
User → HTTPS Request → Internet → AWS S3 Bucket → index.html / style.css / 404.html
                                  (Static Website Hosting Enabled)
```

No compute layer. No server to patch. No downtime from crashes.

---

## Implementation

### AWS Services Used
- **Amazon S3** — Object storage and static website hosting

### Steps Taken

**1. Created S3 Bucket**
- Bucket name: `asawir-portfolio` (globally unique)
- Region: `ap-south-1` (Mumbai — closest to target audience)
- Bucket type: General Purpose
- Object ownership: ACLs disabled (modern best practice)

**2. Disabled Block Public Access**
- Disabled at both bucket level and account level
- Required to allow public read access for website visitors

**3. Enabled Static Website Hosting**
- Enabled in bucket Properties tab
- Index document: `index.html`
- Error document: `404.html`

**4. Applied Bucket Policy**
```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "PublicReadGetObject",
            "Effect": "Allow",
            "Principal": "*",
            "Action": "s3:GetObject",
            "Resource": "arn:aws:s3:::asawir-portfolio/*"
        }
    ]
}
```
- `Principal: "*"` grants read access to all internet users
- `s3:GetObject` — read-only, no write/delete permissions granted

**5. Uploaded Files**
- `index.html` — main portfolio page
- `style.css` — styling (baby pink and beige soft theme)
- `404.html` — custom error page

---

## Live Deployment

| Field | Detail |
|---|---|
| **S3 Endpoint** | `http://asawir-portfolio.s3-website.ap-south-1.amazonaws.com` |
| **Region** | ap-south-1 (Mumbai) |
| **Cost** | ~$0.00 (within free tier) |
| **Uptime** | 99.99999999999% durability (11 nines) |

---

## Key Concepts Learned

**Object Storage vs Traditional Server**
S3 stores files as objects with metadata, served directly over HTTP. No OS, no patching, no process management — just files and URLs.

**Bucket Policy vs ACL**
Modern AWS recommends bucket policies (JSON-based, resource-level) over ACLs (legacy, object-level). Policies are cleaner, more auditable, and align with IAM principles.

**Principle of Least Privilege**
The bucket policy grants only `s3:GetObject` — the minimum permission needed. Users cannot list bucket contents, upload, or delete files.

**Static vs Dynamic Websites**
Static sites (HTML/CSS/JS only) need no server-side processing — perfect for portfolios, docs, and landing pages. Dynamic sites (with databases, user auth, APIs) require compute like EC2.

---

## Files in This Directory

| File | Purpose |
|---|---|
| `index.html` | Main portfolio homepage |
| `style.css` | Full stylesheet — soft pink/beige theme with Playfair Display font |
| `404.html` | Custom error page shown for invalid URLs |

---

## Screenshots

### S3 Bucket
![S3 Bucket](./screenshots/s3-bucket.png)

### Static Website Hosting Enabled
![Static Hosting](./screenshots/static-hosting.png)

### Live Site in Browser
![Live Site](./screenshots/live-site.png)

### Bucket Policy
![Bucket Policy](./screenshots/bucket-policy.png)
