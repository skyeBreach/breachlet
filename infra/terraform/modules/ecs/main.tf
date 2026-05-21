# ==================================================================================================================== #
# Module - ECS Fargate
#
# ECS cluster, ECR repository, task definition, and service. The task runs
# breachlet-server on the smallest Fargate allocation. Environment variables
# are injected from RDS outputs and root variables.
# ==================================================================================================================== #
# Cluster

resource "aws_ecs_cluster" "main" {
  name = "${var.name_prefix}-cluster"

  tags = {
    Name = "${var.name_prefix}-cluster"
  }
}

# ==================================================================================================================== #
# ECR Repository

resource "aws_ecr_repository" "app" {
  name                 = "breachlet-server"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "breachlet-server"
  }
}

# ==================================================================================================================== #
# IAM Execution Role

data "aws_iam_policy_document" "ecs_task_exec_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ecs_task_exec" {
  name               = "${var.name_prefix}-ecs-task-exec"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_exec_assume.json
}

resource "aws_iam_role_policy_attachment" "ecs_task_exec" {
  role       = aws_iam_role.ecs_task_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ==================================================================================================================== #
# CloudWatch Log Group

resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.name_prefix}"
  retention_in_days = 7

  tags = {
    Name = "${var.name_prefix}-ecs-logs"
  }
}

# ==================================================================================================================== #
# Task Definition

resource "aws_ecs_task_definition" "app" {
  family                   = "${var.name_prefix}-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.ecs_task_exec.arn

  container_definitions = jsonencode([
    {
      name      = "breachlet-server"
      image     = "${aws_ecr_repository.app.repository_url}:latest"
      essential = true
      portMappings = [
        {
          containerPort = 3000
          protocol      = "tcp"
        }
      ]

      environment = [
        { name = "BREACHLET__SERVER__HOST", value = "0.0.0.0" },
        { name = "BREACHLET__SERVER__PORT", value = "3000" },
        { name = "BREACHLET__DATABASE__ADDRESS", value = var.db_address },
        { name = "BREACHLET__DATABASE__PORT", value = "5432" },
        { name = "BREACHLET__DATABASE__DATABASE", value = var.db_name },
        { name = "BREACHLET__DATABASE__USER", value = var.db_username },
        { name = "BREACHLET__DATABASE__MAX_CONNECTIONS", value = tostring(var.db_max_connections) },
        { name = "BREACHLET__DATABASE__MIN_CONNECTIONS", value = tostring(var.db_min_connections) }
      ]

      secrets = [
        { name = "BREACHLET__DATABASE__PASSWORD", valueFrom = var.db_password }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"          = aws_cloudwatch_log_group.ecs.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "breachlet-server"
        }
      }
    }
  ])

  tags = {
    Name = "${var.name_prefix}-task-def"
  }
}

# ==================================================================================================================== #
# ECS Service

resource "aws_ecs_service" "app" {
  name            = "${var.name_prefix}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition  = aws_ecs_task_definition.app.arn
  desired_count    = 1
  launch_type      = "FARGATE"

  network_configuration {
    subnets         = var.private_subnet_ids
    security_groups = [var.ecs_sg_id]
  }

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name    = "breachlet-server"
    container_port    = 3000
  }

  depends_on = [var.http_listener_arn]

  tags = {
    Name = "${var.name_prefix}-service"
  }
}