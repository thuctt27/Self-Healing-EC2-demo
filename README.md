# Terraform-Based Self-Healing AWS Web Architecture

## Project Overview

This project demonstrates how to use **Terraform** to design and deploy a **highly available AWS web architecture**. The system is built so that if one EC2 instance fails, the website can continue running through an **Application Load Balancer (ALB)** while an **Auto Scaling Group (ASG)** automatically launches a replacement server.

The main focus of this project is not the website itself, but the **cloud architecture** and the use of **Infrastructure as Code (IaC)** with Terraform.

---

## Project Goal

The goal of this project is to show:

- how Terraform can provision AWS infrastructure from code
- how a web application can be made more resilient using cloud architecture
- how an Application Load Balancer and Auto Scaling Group work together
- how a failed EC2 instance can be replaced automatically without rebuilding the server manually

---

## Main Technologies Used

- **Terraform**
- **AWS EC2**
- **AWS VPC**
- **AWS Subnets**
- **AWS Internet Gateway**
- **AWS Route Tables**
- **AWS Security Groups**
- **AWS Application Load Balancer**
- **AWS Target Group**
- **AWS Launch Template**
- **AWS Auto Scaling Group**
- **Amazon Linux 2**
- **Apache (httpd)**

---

## What Terraform Is

Terraform is an **Infrastructure as Code tool**. It is not an AWS service. Instead of manually clicking through the AWS console to create networking, security groups, load balancers, and EC2 instances, Terraform lets us define all of that infrastructure in code using `.tf` files.

Terraform workflow:

1. Write infrastructure in code
2. Run `terraform plan` to preview changes
3. Run `terraform apply` to create infrastructure
4. Run `terraform destroy` to tear everything down

This makes the infrastructure:
- repeatable
- easier to manage
- easier to explain
- easier to rebuild

---

## High-Level Architecture

### Architecture Flow

Internet User  
↓  
Application Load Balancer  
↓  
Target Group  
↓  
Auto Scaling Group  
↓  
EC2 Instances in 2 Public Subnets

### Components

#### 1. VPC
The VPC is the main private network for the project.  
We used the CIDR block `10.0.0.0/16` so that we had enough address space to create multiple subnets later.

#### 2. Public Subnets
Two public subnets were created in different Availability Zones:
- Public Subnet A
- Public Subnet B

This supports high availability by spreading resources across multiple zones.

#### 3. Internet Gateway
The Internet Gateway allows resources in the VPC to communicate with the public internet.

#### 4. Route Table
A public route table was created with a default route:
`0.0.0.0/0 -> Internet Gateway`

This means internet-bound traffic from associated public subnets is sent to the Internet Gateway.

#### 5. Security Groups
Two security groups were used:

**ALB Security Group**
- allows inbound HTTP traffic on port 80 from anywhere
- allows outbound traffic to anywhere

**EC2 Security Group**
- allows inbound HTTP traffic on port 80 only from the ALB security group
- allows outbound traffic to anywhere

This design means the EC2 instances are not directly exposed to the public internet. The ALB is the public entry point.

#### 6. Target Group
The target group is the pool of backend servers the ALB forwards traffic to.

It also performs health checks on the EC2 instances using:
- protocol: HTTP
- path: `/`
- expected response: `200`

If an instance fails health checks, the ALB stops routing traffic to it.

#### 7. Application Load Balancer
The ALB receives public web traffic and distributes it across healthy EC2 instances in both public subnets.

Its job is to:
- receive browser requests
- send traffic only to healthy targets
- improve availability

#### 8. Launch Template
The launch template is the blueprint for EC2 instances. It defines:
- AMI
- instance type
- security group
- user data startup script

Whenever the Auto Scaling Group launches a new instance, it uses this template.

#### 9. Auto Scaling Group
The Auto Scaling Group maintains the desired number of EC2 instances.

In this project:
- desired capacity = 2
- min size = 2
- max size = 2

If one instance is terminated or becomes unhealthy, the ASG launches a replacement automatically.

---

## Why This Is Called “Self-Healing”

The architecture is considered self-healing because:

1. One EC2 instance fails
2. The ALB continues routing traffic to the healthy instance
3. The Auto Scaling Group detects that capacity dropped below the desired number
4. A replacement EC2 instance is launched automatically
5. The new instance runs the user data script and configures itself
6. The replacement joins the target group and becomes healthy

This means the system can recover from instance failure without manually rebuilding the server.

---

## User Data Script Explanation

The EC2 instances use a startup script called `user_data.sh`.

This script runs automatically when a new EC2 instance boots.

### What the script does

- updates the system
- installs Apache (`httpd`)
- gets EC2 metadata such as:
  - instance ID
  - availability zone
  - hostname
- creates a simple `index.html` page showing this information
- enables and starts Apache

### Why this matters

This is important because when the Auto Scaling Group launches a replacement instance, the new server automatically installs and configures the web server by itself.

So we do not need to SSH into the server and set it up manually.

---

## Terraform File Structure

### `main.tf`
Contains the main infrastructure resources:
- VPC
- subnets
- internet gateway
- route table
- route table associations
- security groups
- target group
- ALB
- listener
- launch template
- auto scaling group

### `variables.tf`
Declares reusable input variables such as:
- AWS region
- project name

### `terraform.tfvars`
Stores the actual values for the variables.

Example:
- `aws_region = "us-west-2"`
- `project_name = "self-healing-demo"`

### `outputs.tf`
Prints useful outputs after deployment, such as:
- ALB DNS name
- ASG name

### `user_data.sh`
The startup script run on each EC2 instance at boot.

---

## Demo Explanation

### What was demonstrated

1. Terraform created the AWS infrastructure
2. The ALB served traffic to EC2 instances
3. The webpage showed instance-specific information
4. One EC2 instance was manually terminated
5. The website remained available
6. The Auto Scaling Group launched a replacement instance automatically
7. The new instance became healthy and joined the target group

### Why this demo matters

This proves that:
- the architecture is resilient
- the infrastructure was created through Terraform
- server recovery is automated

---

## Step-by-Step Demo Flow

### Before the demo
- run `terraform plan`
- run `terraform apply`
- wait for the EC2 instances to become healthy
- open the ALB DNS name in a browser
- confirm the website loads

### During the demo
- refresh the page to show instance information
- open AWS Console
- go to EC2 instances
- terminate one instance launched by the Auto Scaling Group
- show that the website still works through the load balancer
- go to the Auto Scaling Group and Target Group pages
- show that a replacement instance is being launched
- wait for the replacement to become healthy

### After the demo
- run `terraform destroy`
- confirm that all resources are removed

---

## How to Run This Project

### Prerequisites

- Terraform installed
- AWS CLI installed
- AWS CLI configured with IAM user credentials
- AWS region set to `us-west-2`

### Commands

Initialize Terraform:

```bash
terraform init