# Project 4 — The Serverless Logic
**AWS Lambda + Event-Driven Compute (Optional Mastery Phase)**

## Scenario

The company wants a simple "Cost Calculator" API. Running a traditional server 24/7 just to handle a small, occasional calculation is wastefully expensive — traffic is unpredictable (10 requests today, 10,000 tomorrow), and a constantly-running EC2 instance bills by the hour whether it's used or not. They want a solution that only runs code when triggered, and costs nothing while idle.

## Mission

Act as a Cloud Infrastructure Engineer — deploy a functional Cost Calculator API backend without provisioning, touching, or managing a single piece of infrastructure. Build an AWS Lambda function that accepts two numbers, returns their sum, and prove — via test invocations and CloudWatch logs — that it executes in milliseconds and costs $0 while idle.

---

## Architecture

```
Trigger (Test Event / API Call)
        │
        │  JSON payload: {"num1": 15, "num2": 25}
        ▼
AWS Lambda Function          ← costCalculator
  └── IAM Execution Role       (auto-created, least-privilege)
  └── lambda_handler(event, context)
        │
        │  Cold start → executes → returns
        ▼
Response: {"Sum": 40}
        │
        ▼
Amazon CloudWatch Logs (execution proof + billed duration)
```

**Why no server?**
Amazon EC2 is like renting an apartment — you pay rent 24/7 whether you're home or not. AWS Lambda is like a taxi — the meter only runs while the ride (execution) is actually happening. If the API sits idle, the cost drops to exactly $0.

---

## Implementation

### AWS Services Used
- **AWS Lambda** — Serverless compute (Function-as-a-Service)
- **IAM Execution Role** — Auto-generated least-privilege role granting the function permission to run and log
- **Amazon CloudWatch** — Automatic execution logging and billed-duration tracking

---

### Phase 1 — Creating the Function

**Lambda Configuration:**

| Setting | Value |
|---|---|
| Function Name | `costCalculator` |
| Creation Method | Author from scratch |
| Runtime | Python 3.12 |
| Architecture | x86_64 |
| Permissions | New role with basic Lambda permissions (auto-created) |
| Region | ap-south-1 (Mumbai) |

**Why does a new function have zero permissions by default?**
This is the Principle of Least Privilege — a freshly created Lambda function cannot even write a log line until an IAM Execution Role is attached. AWS auto-generates this role at creation time, granting only the specific permissions needed (e.g. writing to CloudWatch Logs) rather than broad, unnecessary access.

---

### Phase 2 — Writing the Function Logic

```python
def lambda_handler(event, context):
    num1 = event.get('num1')
    num2 = event.get('num2')
    total = num1 + num2
    return {"Sum": total}
```

| Component | Purpose |
|---|---|
| `lambda_handler(event, context)` | Entry point — AWS always invokes this method first |
| `event` | Dictionary containing the raw JSON payload sent to the function |
| `context` | Runtime information from AWS (e.g. timeout limits) — not used in this task |
| `return {...}` | Must be a JSON-serializable dictionary — this becomes the API response |

After pasting the code into the inline editor, clicked **Deploy** to activate the change.

---

### Phase 3 — Simulating a Live Request (Mock Test Event)

Lambda functions don't run on their own — they require a trigger. Rather than building a full front-end or API Gateway integration just to test the logic, the AWS Console's built-in **Test** tab was used to simulate a live invocation.

**Steps:**
1. Opened the **Test** tab next to the code editor.
2. Created a new Private Test Event named `sumTest`.
3. Entered the JSON payload (see `test-events/sum-test-1.json`).
4. Clicked **Test** to invoke the function.

**Test Case 1:**
```json
Input:  {"num1": 15, "num2": 25}
Output: {"Sum": 40}
```

**Test Case 2** (to confirm the math isn't hardcoded):
```json
Input:  {"num1": 100, "num2": 200}
Output: {"Sum": 300}
```

---

### Phase 4 — Verifying Execution via CloudWatch

Every invocation automatically leaves a log entry in Amazon CloudWatch, proving both correctness and billing efficiency:

```
START RequestId: 8f9b-4c2a Version: $LATEST
Init Duration: 120 ms
Billed Duration: 2 ms
Memory Size: 128 MB   Max Memory Used: 36 MB
Output: {"Sum": 40}
END RequestId: 8f9b-4c2a
```

| Field | Meaning |
|---|---|
| Init Duration | The one-time "cold start" delay when AWS spins up a fresh execution environment |
| Billed Duration | The actual time charged — a few milliseconds, not a full server-hour |
| Max Memory Used | Actual memory consumed vs. the 128 MB allocated |

---

## Deployment Details

| Field | Detail |
|---|---|
| **Function Name** | `costCalculator` |
| **Runtime** | Python 3.12 |
| **Trigger** | Manual test event (simulating API Gateway / HTTP request) |
| **Execution Role** | Auto-generated (basic Lambda permissions) |
| **Region** | ap-south-1 (Mumbai) |
| **Billed Duration** | ~2 ms per invocation |
| **Idle Cost** | $0.00 (no charge when not invoked) |

---

## Key Concepts Learned

**Serverless vs. IaaS**
EC2 (Project 2) requires provisioning, patching, and paying for a VM 24/7. Lambda requires none of that — AWS manages the entire execution environment, and billing is metered to the exact millisecond of actual compute used.

**The IPO Execution Model**
Every Lambda invocation follows Input (trigger) → Process (execution) → Output (response). The environment spins up on demand and tears back down immediately after returning a result.

**IAM Execution Roles**
Lambda functions have zero permissions by default. An Execution Role grants temporary, tightly-scoped credentials — enough to run and log, nothing more. This mirrors the least-privilege principle used for the EC2/RDS security group chaining in Project 3.

**Cold Start vs. Billed Duration**
"Init Duration" is the one-time cost of spinning up a fresh runtime environment; "Billed Duration" is what's actually charged and reflects only the time your code was executing.

**Millisecond Billing & Auto-Scaling**
Lambda scales automatically from 1 request to thousands without any manual intervention, and bills only for execution time — making it ideal for unpredictable, bursty workloads like this Cost Calculator API.

---

## Files in This Directory

| File | Purpose |
|---|---|
| `src/lambda_function.py` | The deployed Lambda handler — parses input, calculates sum, returns JSON |
| `test-events/sum-test-1.json` | Sample test event: `{"num1": 15, "num2": 25}` → `{"Sum": 40}` |
| `test-events/sum-test-2.json` | Second test event: `{"num1": 100, "num2": 200}` → `{"Sum": 300}` |

---

## Screenshots

> Add your screenshots to the `screenshots/` folder and reference them below, e.g.:

### Lambda function code (post-deploy)
![Lambda Code](./screenshots/lambda-code.png)

### CloudWatch logs (billed duration)
![CloudWatch Logs](./screenshots/cloudwatch-logs.png)
