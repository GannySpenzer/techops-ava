resource "aws_lb" "internal" {
  name               = var.alb_name
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_internal.id]
  subnets            = aws_subnet.private[*].id

  enable_deletion_protection = var.alb_enable_deletion_protection
  enable_http2               = var.alb_enable_http2

  tags = merge(
    var.tags,
    {
      Name = var.alb_name
    }
  )
}

resource "aws_lb_target_group" "search_api" {
  name        = var.alb_target_group_search_api_name
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
  protocol_version = "HTTP1"

  health_check {
    enabled             = var.alb_health_check_enabled
    healthy_threshold   = var.alb_health_check_healthy_threshold
    unhealthy_threshold = var.alb_health_check_unhealthy_threshold
    timeout             = var.alb_health_check_timeout
    interval            = var.alb_health_check_interval
    path                = var.alb_health_check_path
    protocol            = "HTTP"
    matcher             = var.alb_health_check_matcher
  }

  deregistration_delay = var.alb_target_group_deregistration_delay

  stickiness {
    enabled         = var.alb_stickiness_enabled
    type            = "lb_cookie"
    cookie_duration = var.alb_stickiness_cookie_duration
  }

  tags = merge(
    var.tags,
    {
      Name = var.alb_target_group_search_api_name
    }
  )
}

resource "aws_lb_target_group" "background_job" {
  name        = var.alb_target_group_background_job_name
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
  protocol_version = "HTTP1"

  health_check {
    enabled             = var.alb_health_check_enabled
    healthy_threshold   = var.alb_health_check_healthy_threshold
    unhealthy_threshold = var.alb_health_check_unhealthy_threshold
    timeout             = var.alb_health_check_timeout
    interval            = var.alb_health_check_interval
    path                = var.background_job_health_check_path
    protocol            = "HTTP"
    matcher             = var.alb_health_check_matcher
  }

  deregistration_delay = var.alb_target_group_deregistration_delay

  stickiness {
    enabled         = var.alb_stickiness_enabled
    type            = "lb_cookie"
    cookie_duration = var.alb_stickiness_cookie_duration
  }

  tags = merge(
    var.tags,
    {
      Name = var.alb_target_group_background_job_name
    }
  )
}

resource "aws_lb_listener" "internal_http" {
  load_balancer_arn = aws_lb.internal.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }

  tags = var.tags
}

resource "aws_lb_listener" "internal_https" {
  count = var.enable_https ? 1 : 0

  load_balancer_arn = aws_lb.internal.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS-1-2-2017-01"
  certificate_arn   = var.acm_certificate_arn

  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "Not Found"
      status_code  = "404"
    }
  }

  tags = var.tags
}

resource "aws_lb_listener_rule" "search_api" {
  listener_arn = var.enable_https ? aws_lb_listener.internal_https[0].arn : aws_lb_listener.internal_http.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.search_api.arn
  }

  condition {
    path_pattern {
      values = ["/v1/search", "/v1/search/*"]
    }
  }

  tags = var.tags
}

resource "aws_lb_listener_rule" "export_websocket" {
  listener_arn = var.enable_https ? aws_lb_listener.internal_https[0].arn : aws_lb_listener.internal_http.arn
  priority     = 200

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.background_job.arn
  }

  condition {
    path_pattern {
      values = ["/v1/export", "/v1/export/*"]
    }
  }

  condition {
    http_header {
      http_header_name = "Upgrade"
      values           = ["websocket"]
    }
  }

  tags = var.tags
}

resource "aws_lb_listener_rule" "export_http" {
  listener_arn = var.enable_https ? aws_lb_listener.internal_https[0].arn : aws_lb_listener.internal_http.arn
  priority     = 201

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.background_job.arn
  }

  condition {
    path_pattern {
      values = ["/v1/export", "/v1/export/*"]
    }
  }

  tags = var.tags
}
