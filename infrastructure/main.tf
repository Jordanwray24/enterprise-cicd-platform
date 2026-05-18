resource "aws_ecr_repository" "app" {

  name = "${var.project_name}-${var.environment}-app"

  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {

    scan_on_push = true

  }

  tags = {

    Project = var.project_name

    Environment = var.environment

    ManagedBy = "Terraform"

  }

}
resource "aws_vpc" "main" {

  cidr_block = "10.0.0.0/16"

  enable_dns_support = true

  enable_dns_hostnames = true

  tags = {

    Name = "${var.project_name}-vpc"

  }

}
resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.main.id

  tags = {

    Name = "${var.project_name}-igw"

  }

}
resource "aws_subnet" "public_1" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.1.0/24"

  availability_zone = "us-east-1a"

  map_public_ip_on_launch = true

  tags = {

    Name = "${var.project_name}-public-1"

  }

}

resource "aws_subnet" "public_2" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.2.0/24"

  availability_zone = "us-east-1b"

  map_public_ip_on_launch = true

  tags = {

    Name = "${var.project_name}-public-2"

  }

}
resource "aws_route_table" "public" {

  vpc_id = aws_vpc.main.id

  route {

    cidr_block = "0.0.0.0/0"

    gateway_id = aws_internet_gateway.igw.id

  }

  tags = {

    Name = "${var.project_name}-public-rt"

  }

}
resource "aws_route_table_association" "public_1" {

  subnet_id = aws_subnet.public_1.id

  route_table_id = aws_route_table.public.id

}

resource "aws_route_table_association" "public_2" {

  subnet_id = aws_subnet.public_2.id

  route_table_id = aws_route_table.public.id

}
resource "aws_security_group" "ecs_sg" {

  name = "${var.project_name}-ecs-sg"

  description = "Allow HTTP traffic"

  vpc_id = aws_vpc.main.id

  ingress {

    from_port = 3000

    to_port = 3000

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]

  }

  ingress {

    from_port = 80

    to_port = 80

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]

  }

  egress {

    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]

  }

}
resource "aws_cloudwatch_log_group" "ecs" {

  name = "/ecs/${var.project_name}"

  retention_in_days = 7

}
resource "aws_ecs_cluster" "main" {

  name = "${var.project_name}-cluster"

}
resource "aws_iam_role" "ecs_task_execution_role" {

  name = "${var.project_name}-ecs-task-execution-role"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Action = "sts:AssumeRole"

        Effect = "Allow"

        Principal = {

          Service = "ecs-tasks.amazonaws.com"

        }

      }

    ]

  })

}
resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {

  role = aws_iam_role.ecs_task_execution_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"

}
resource "aws_ecs_task_definition" "app" {

  family = "${var.project_name}-task"

  network_mode = "awsvpc"

  requires_compatibilities = ["FARGATE"]

  cpu = "256"

  memory = "512"

  execution_role_arn = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([

    {

      name = "app"

      image = "478860598824.dkr.ecr.us-east-1.amazonaws.com/enterprise-cicd-platform-dev-app:latest"

      essential = true

      portMappings = [

        {

          containerPort = 3000

          hostPort = 3000

        }

      ]

      logConfiguration = {

        logDriver = "awslogs"

        options = {

          awslogs-group = aws_cloudwatch_log_group.ecs.name

          awslogs-region = "us-east-1"

          awslogs-stream-prefix = "ecs"

        }

      }

    }

  ])

}
resource "aws_security_group" "alb_sg" {

  name = "${var.project_name}-alb-sg"

  description = "Allow HTTP inbound traffic to ALB"

  vpc_id = aws_vpc.main.id

  ingress {

    from_port = 80

    to_port = 80

    protocol = "tcp"

    cidr_blocks = ["0.0.0.0/0"]

  }

  egress {

    from_port = 0

    to_port = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]

  }

}
resource "aws_lb" "app" {

  name = "${var.project_name}-alb"

  internal = false

  load_balancer_type = "application"

  security_groups = [aws_security_group.alb_sg.id]

  subnets = [aws_subnet.public_1.id, aws_subnet.public_2.id]

}
resource "aws_lb_target_group" "app" {

  name = "${var.project_name}-tg"

  port = 3000

  protocol = "HTTP"

  vpc_id = aws_vpc.main.id

  target_type = "ip"

  health_check {

    path = "/health"

    protocol = "HTTP"

    matcher = "200"

    interval = 30

    timeout = 5

    healthy_threshold = 2

    unhealthy_threshold = 3

  }

}
resource "aws_lb_listener" "http" {

  load_balancer_arn = aws_lb.app.arn

  port = 80

  protocol = "HTTP"

  default_action {

    type = "forward"

    target_group_arn = aws_lb_target_group.app.arn

  }

}
resource "aws_ecs_service" "app" {

  name = "${var.project_name}-service"

  cluster = aws_ecs_cluster.main.id

  task_definition = aws_ecs_task_definition.app.arn

  desired_count = 1

  launch_type = "FARGATE"

  network_configuration {

    subnets = [aws_subnet.public_1.id, aws_subnet.public_2.id]

    security_groups = [aws_security_group.ecs_sg.id]

    assign_public_ip = true

  }

  load_balancer {

    target_group_arn = aws_lb_target_group.app.arn

    container_name = "app"

    container_port = 3000

  }

  depends_on = [aws_lb_listener.http]

}
resource "aws_iam_openid_connect_provider" "github" {

  url = "https://token.actions.githubusercontent.com"

  client_id_list = [

    "sts.amazonaws.com"

  ]

  thumbprint_list = [

    "6938fd4d98bab03faadb97b34396831e3780aea1"

  ]

}

resource "aws_iam_role" "github_actions_role" {

  name = "${var.project_name}-github-actions-role"

  assume_role_policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {

        Effect = "Allow"

        Principal = {

          Federated = aws_iam_openid_connect_provider.github.arn

        }

        Action = "sts:AssumeRoleWithWebIdentity"

        Condition = {

          StringEquals = {

            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"

          }

          StringLike = {

            "token.actions.githubusercontent.com:sub" = "repo:${var.github_repo}:ref:refs/heads/main"

          }

        }

      }

    ]

  })

}

resource "aws_iam_role_policy_attachment" "github_actions_ecs" {

  role = aws_iam_role.github_actions_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser"

}

resource "aws_iam_role_policy_attachment" "github_actions_ecs_deploy" {

  role = aws_iam_role.github_actions_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonECS_FullAccess"

}
