
# Tech Fest Automated Website Deployment on AWS

This project automates the deployment of the university Tech Fest 2026 website using **Terraform**, **Ansible**, and **AWS**. Terraform provisions the cloud network, security groups, EC2 instances, and Application Load Balancer; Ansible installs Nginx and deploys the custom website template across both servers.

## Technologies Used
- AWS (VPC, EC2, S3, Application Load Balancer)
- Terraform
- Ansible
- Ubuntu 24.04 LTS
- Nginx
- Python 3
- GitHub & GitHub Actions

## Network Design
- **VPC CIDR:** `10.0.0.0/16`
- **Public Subnets:** `10.0.1.0/24` and `10.0.2.0/24` across two different Availability Zones (`ap-southeast-1a`, `ap-southeast-1b`)
- One Internet Gateway and one public route table associated with both subnets
- Both subnets are public so the internet-facing ALB and EC2 servers can be reached and configured without a NAT Gateway.

## Web Server & Deployment
- **Web Server:** Nginx (lightweight and ideal for static websites)
- **Deployment:** Ansible copies `templates/index.html.j2` to both EC2 instances and dynamically displays each server's hostname (`inventory_hostname` and `ansible_hostname`).

## Security & Cost Management
- SSH (port 22) restricted to the administrator's `/32` public IP
- HTTP (port 80) open publicly only on the Application Load Balancer
- EC2 HTTP traffic accepted only from the ALB security group
- Private SSH keys, `terraform.tfvars`, and state files excluded via `.gitignore`
- Remote Terraform state stored in a private, versioned, encrypted S3 bucket
- Free-tier `t3.micro` instances, encrypted gp3 EBS volumes, IMDSv2 enforced
- Resources tagged with `Project`, `Environment`, `Owner`, and `ManagedBy`
- Unused infrastructure removed with `terraform destroy`

## Extra Feature
1. **Dynamic Inventory Script (`ansible/generate_inventory.py`):** Automatically reads EC2 public IPs from Terraform outputs and writes `ansible/inventory.ini`.
2. **GitHub Actions Workflow (`.github/workflows/terraform-check.yml`):** Automatically runs `terraform fmt -check` and `terraform validate` on pushes and pull requests.

## Deployment Instructions
### Initialize, validate, and deploy infrastructure
```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply