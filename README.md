# 🚀 High Availability AWS Architecture – ap-south-2 (Hyderabad)

This repository demonstrates a **Production-Ready Highly Available (HA) AWS Architecture** deployed in **AWS ap-south-2 (Hyderabad)** region.

The architecture follows AWS best practices for:

- High Availability (Multi-AZ)
- Secure Network Segmentation
- Private Database Layer
- Managed Secrets
- Remote Terraform Backend
- IAM-based Secure Access using SSM
- No SSH / No Bastion Host

## 🏗️ Architecture Diagram

![High Availability Architecture](architecture.png)

---

# 📍 Region Information

| Item | Value |
|------|-------|
| Region | ap-south-2 (Hyderabad) |
| VPC CIDR | 10.0.0.0/16 |
| Availability Zones | ap-south-2a, ap-south-2b |

---

# 🏗️ Network Architecture

## VPC

```
10.0.0.0/16
```

Total **6 Subnets** across **2 Availability Zones**

---

# 🌐 Public Subnets

| AZ | CIDR |
|----|------|
| ap-south-2a | 10.0.1.0/24 |
| ap-south-2b | 10.0.2.0/24 |

### Used For:
- Application Load Balancer (ALB)
- NAT Gateway
- Internet Gateway attachment

---

# 🟢 Private Application Subnets

| AZ | CIDR |
|----|------|
| ap-south-2a | 10.0.3.0/24 |
| ap-south-2b | 10.0.4.0/24 |

### Used For:
- EC2 Application Servers
- Auto Scaling Group
- No Public IP
- No Direct Internet Access

---

# 🔵 Private Database Subnets

| AZ | CIDR |
|----|------|
| ap-south-2a | 10.0.6.0/24 |
| ap-south-2b | 10.0.7.0/24 |

### Used For:
- RDS MySQL (Multi-AZ)
- Read Replica
- No Internet Access
- Accessible only from Application Layer

---

# 🌍 Internet & Routing

## Internet Gateway (IGW)

Attached to VPC.

### Public Route Table

```
0.0.0.0/0 → Internet Gateway
```

Associated with:
- 10.0.1.0/24
- 10.0.2.0/24

---

## NAT Gateway

- Deployed in Public Subnet (ap-south-2a)
- Used by Private Application Subnets

### Private App Route Table

```
0.0.0.0/0 → NAT Gateway
```

Associated with:
- 10.0.3.0/24
- 10.0.4.0/24

---

## Database Route Table

No Internet route.

```
10.0.0.0/16 → local
```

Associated with:
- 10.0.6.0/24
- 10.0.7.0/24

Database traffic allowed only from Application Security Group.

---

# ⚖️ Load Balancing Layer

## Application Load Balancer (ALB)

- Public facing
- HTTPS Enabled
- ACM Certificate attached
- Domain: **pradeepredi.xyz**

### Traffic Flow

```
User → Internet → IGW → ALB → App Servers → RDS
```

---

# 🖥️ Application Layer

- Deployed in Private Subnets
- Multi-AZ
- Auto Scaling Enabled
- IAM Role attached for:
  - Secrets Manager
  - SSM Access

### Security Group Rules

Inbound:
- 80 / 443 from ALB SG

Outbound:
- 3306 to RDS SG
- 443 via NAT (for updates, SSM if no endpoints)

---

# 🗄️ Database Layer

## Amazon RDS MySQL

Architecture:

- Primary (AZ-A)
- Standby (AZ-B) – Automatic Failover
- Read Replica – Read Scaling

### Security

- No Public Access
- No IGW route
- Only accessible from App Security Group
- Port: 3306

---

# 🔐 Secrets Management

Using AWS Secrets Manager for:

- DB Username
- DB Password
- Application secrets

Application retrieves credentials via IAM Role.

---

# 🔐 EC2 Access Using AWS SSM (No SSH)

This architecture does NOT use:

❌ SSH  
❌ Port 22  
❌ Bastion Host  

Instead, it uses:

✅ AWS Systems Manager (SSM Session Manager)  
✅ IAM-based access  
✅ Fully logged sessions  

---

## EC2 Requirements for SSM

- SSM Agent installed (default in Amazon Linux)
- IAM Role attached with:

```
AmazonSSMManagedInstanceCore
```

---

## Network Requirement

### Option A (Current)

Private Subnet Route:

```
0.0.0.0/0 → NAT Gateway
```

### Option B (Recommended – More Secure)

Use VPC Endpoints:

- com.amazonaws.ap-south-2.ssm
- com.amazonaws.ap-south-2.ec2messages
- com.amazonaws.ap-south-2.ssmmessages

This removes NAT dependency for SSM.

---

# 🧑‍💻 Connect to EC2 Using SSM

## AWS Console

1. EC2 → Select Instance
2. Click **Connect**
3. Choose **Session Manager**
4. Connect

---

## AWS CLI

```bash
aws ssm start-session --target i-xxxxxxxxxxxxx
```

---

# 🧪 MySQL Testing via SSM

## Step 1 – Start SSM Session

```bash
aws ssm start-session --target i-xxxxxxxxxxxxx
```

---

## Step 2 – Install MySQL Client

Amazon Linux:

```bash
sudo yum install mysql -y
```

Ubuntu:

```bash
sudo apt install mysql-client -y
```

---

## Step 3 – Connect to RDS Primary

```bash
mysql -h <rds-endpoint> -u <username> -p
```

Example:

```bash
mysql -h mydb.abc123.ap-south-2.rds.amazonaws.com -u admin -p
```

---

## Step 4 – Create Test Database

```sql
CREATE DATABASE testdb;
USE testdb;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100)
);

INSERT INTO users (name) VALUES ('Pradeep');
SELECT * FROM users;
```

---

## Step 5 – Test Read Replica

```bash
mysql -h <read-replica-endpoint> -u admin -p
```

```sql
USE testdb;
SELECT * FROM users;
```

✔ Data should replicate successfully.

---

# 🪣 S3 Usage

## 1️⃣ Static Content Bucket
- Application static files

## 2️⃣ Terraform Remote Backend
- Terraform state storage
- Versioning Enabled
- Recommended: DynamoDB for state locking

---

# 🔁 High Availability Strategy

| Layer | HA Strategy |
|--------|------------|
| ALB | Multi-AZ |
| App Layer | Multi-AZ + ASG |
| Database | Multi-AZ + Read Replica |
| Network | Segmented Route Tables |
| Access | IAM + SSM |
| Secrets | Secrets Manager |

---

# 🔐 Security Best Practices

- No Public Database
- No Public App Servers
- No SSH
- No Bastion
- IAM Roles Only
- SSL via ACM
- Secrets in Secrets Manager
- Segmented Subnets
- Private DB Route Table

---

# 🎯 Designed For

- Production workloads
- DevOps portfolio
- Terraform deployment
- Interview explanation
- Enterprise-ready architecture

---

# 👨‍💻 Author

Pradeep Reddy  
DevOps Engineer  
High Availability | AWS | Terraform | Multi-AZ Architectures