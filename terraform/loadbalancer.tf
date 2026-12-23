# Create Application Load Balancer
resource "aws_lb" "techfest" {
  name                       = "techfest-alb"
  internal                   = false
  load_balancer_type         = "application"
  security_groups            = [aws_security_group.alb.id]
  subnets                    = aws_subnet.public[*].id
  enable_deletion_protection = false

  tags = {
    Name = "TechFest-ALB"
  }
}

# Create target group
resource "aws_lb_target_group" "web" {
  name        = "techfest-web-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.techfest.id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "TechFest-Web-TG"
  }
}

# Attach EC2 instances to target group
resource "aws_lb_target_group_attachment" "web" {
  count            = var.server_count
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web[count.index].id
  port             = 80
}

# Create HTTP listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.techfest.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}