module "backend" {
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = "${var.project_name}-${var.environment}-backend"

  instance_type = "t3.micro"
  vpc_security_group_ids = [data.aws_ssm_parameter.backend_sg_id.value]
  subnet_id     = local.private_subnet_id
  ami = data.aws_ami.ami_info.id
  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-backend"
    }
  )
}

module "frontend" {
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = "${var.project_name}-${var.environment}-frontend"

  instance_type = "t3.micro"
  vpc_security_group_ids = [data.aws_ssm_parameter.frontend_sg_id.value]
  subnet_id     = local.public_subnet_id
  ami = data.aws_ami.ami_info.id
  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-frontend"
    }
  )
}

module "ansible" {
  source  = "terraform-aws-modules/ec2-instance/aws"

  name = "${var.project_name}-${var.environment}-ansible"

  instance_type = "t3.micro"
  vpc_security_group_ids = [data.aws_ssm_parameter.ansible_sg_id.value]
  subnet_id     = local.public_subnet_id
  ami = data.aws_ami.ami_info.id
  user_data = file("expense.sh")
  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-ansible"
    }
  )
}

resource "aws_route53_record" "backend" {
    zone_id = "Z0775134HZ7F8RJMR6R6"
    name    = "backend.sainath.online"
    type    = "A"
    ttl     = 1
    records = [ module.backend.private_ip]
}

resource "aws_route53_record" "frontend" {
    zone_id = "Z0775134HZ7F8RJMR6R6"
    name    = "frontend.sainath.online"
    type    = "A"
    ttl     = 1
    records = [ module.frontend.private_ip]
}

resource "aws_route53_record" "front" {
    zone_id = "Z0775134HZ7F8RJMR6R6"
    name    = "sainath.online"
    type    = "A"
    ttl     = 1
    records = [ module.frontend.public_ip]
}


