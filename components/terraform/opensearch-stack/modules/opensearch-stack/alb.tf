resource "aws_lb" "internal" {
  name               = "opx-eus1-alb-internal-dev"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_internal.id]
  subnets            = aws_subnet.private[*].id

  enable_deletion_protection = false
  enable_http2               = true

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-alb-internal-dev"
    }
  )
}

resource "aws_lb_target_group" "search_api" {
  name        = "opx-eus1-tg-searchapi-dev"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
  protocol_version = "HTTP1"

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

  stickiness {
    enabled         = true
    type            = "lb_cookie"
    cookie_duration = 86400
  }

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-tg-searchapi-dev"
    }
  )
}

resource "aws_lb_listener" "internal_http" {
  load_balancer_arn = aws_lb.internal.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.search_api.arn
  }

  tags = var.tags
}
