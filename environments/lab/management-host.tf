resource "aws_security_group" "management_host" {
  name        = "lab-management-host"
  description = "Security group for the private EKS management host"
  vpc_id      = module.my-app-vpc.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "management_https" {
  security_group_id = aws_security_group.management_host.id
  description       = "HTTPS for Systems Manager and the EKS API"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
resource "aws_iam_role" "management_host" {
  name = "lab-management-host"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "management_host_ssm" {
  role       = aws_iam_role.management_host.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "management_host" {
  name = "lab-management-host"
  role = aws_iam_role.management_host.name
}
data "aws_ssm_parameter" "management_host_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "management_host" {
  ami           = data.aws_ssm_parameter.management_host_ami.value
  instance_type = "t3.micro"
  subnet_id     = "subnet-0ae567af7bf870d48"

  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.management_host.id]
  iam_instance_profile        = aws_iam_instance_profile.management_host.name

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  tags = {
    Name = "lab-management-host"
  }
}