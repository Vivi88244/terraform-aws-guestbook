// Configure the AWS Cloud provider
provider "aws" {
  region = "us-east-1"
}

// Security group for HTTP and SSH
resource "aws_security_group" "sg-guestbook" {
  name = "Guestbook-SG"

  // Allow SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  // Allow HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }
}

// SSH keypair
resource "aws_key_pair" "kp" {
  key_name   = "guestbook-key"
  public_key = file("/home/cloudshell-user/.ssh/id_ed25519_guestbook.pub")
}

// EC2 instance
resource "aws_instance" "guestbook" {
  ami           = "ami-03deb8c961063af8c"
  instance_type = "t2.micro"

  vpc_security_group_ids = [
    aws_security_group.sg-guestbook.id
  ]

  key_name = aws_key_pair.kp.key_name

  user_data = file("install.sh")
}

// Output public IP address
output "ec2instance" {
  value = aws_instance.guestbook.public_ip
}
