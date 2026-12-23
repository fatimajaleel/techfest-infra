# Find the latest Ubuntu 24.04 LTS AMI
data "aws_ssm_parameter" "ubuntu_ami" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

# Register our public SSH key with AWS
resource "aws_key_pair" "techfest" {
  key_name   = "techfest-lab15-key"
  public_key = file(pathexpand(var.public_key_path))

  tags = {
    Name = "TechFest-SSH-Key"
  }
}

# Create EC2 web servers
resource "aws_instance" "web" {
  count = var.server_count

  ami                         = data.aws_ssm_parameter.ubuntu_ami.value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[count.index % 2].id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web.id]
  key_name                    = aws_key_pair.techfest.key_name

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "TechFest-Web-${count.index + 1}"
  }
}