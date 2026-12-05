locals {
  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = "dev"
  })
}

module "network" {
  source = "../../modules/network"

  project_name        = var.project_name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  tags                = local.common_tags
}

module "security" {
  source = "../../modules/security"

  project_name      = var.project_name
  vpc_id            = module.network.vpc_id
  ssh_allowed_cidrs = var.ssh_allowed_cidrs
  tags              = local.common_tags
}

resource "aws_iam_role" "ec2" {
  name = "${var.project_name}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "ecr_read" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2.name

  tags = local.common_tags
}

module "compute" {
  source = "../../modules/compute"

  project_name         = var.project_name
  instance_type        = var.instance_type
  subnet_id            = module.network.public_subnet_ids[0]
  security_group_ids   = [module.security.security_group_id]
  key_name             = var.key_name
  iam_instance_profile = aws_iam_instance_profile.ec2.name
  tags                 = local.common_tags
}

module "ecr" {
  source = "../../modules/ecr"

  repository_name = "${var.project_name}-api"
  tags            = local.common_tags
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_name = var.project_name
  instance_id  = module.compute.instance_id
  aws_region   = var.aws_region
  tags         = local.common_tags
}
