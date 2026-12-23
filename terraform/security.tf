# Security group for the load balancer
resource "aws_security_group" "alb" {
  name        = "techfest-alb-sg"
  description = "Allow public HTTP traffic"
  vpc_id      = aws_vpc.techfest.id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "TechFest-ALB-SG"
  }
}

# Security group for EC2 web servers
resource "aws_security_group" "web" {
  name        = "techfest-web-sg"
  description = "Allow SSH from admin and HTTP from ALB"
  vpc_id      = aws_vpc.techfest.id

  ingress {
    description = "SSH from admin IP only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description     = "HTTP from load balancer"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "TechFest-Web-SG"
  }
}