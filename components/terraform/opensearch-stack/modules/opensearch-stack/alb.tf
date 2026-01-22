# Application Load Balancer (Internal)
resource "aws_lb" "main" {
  name               = "opx-eus1-alb-dev"
  internal           = var.alb_internal
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.private[*].id

  enable_deletion_protection = false
  enable_http2              = true

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-alb-dev"
    }
  )
}

# Target Group for Search API
resource "aws_lb_target_group" "search_api" {
  name        = "opx-eus1-tg-searchapi-dev"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = var.alb_health_check_path
    protocol            = "HTTP"
    matcher             = "200"
  }

  deregistration_delay = 30

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-tg-searchapi-dev"
    }
  )
}

# ALB Listener (HTTPS)
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"
  certificate_arn   = aws_acm_certificate.main.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.search_api.arn
  }

  tags = var.tags
}

# ACM Certificate for ALB
resource "aws_acm_certificate" "main" {
  domain_name       = "opx-eus1-opensearch-dev.internal"
  validation_method = "DNS"

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-cert-dev"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}
