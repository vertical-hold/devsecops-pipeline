# WARNING: This file is misconfigured ON PURPOSE for a security demo.
# Never copy it into a real project.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Both the insecure and secure folders share this one memory file.
  # The state folder is blocked by .gitignore.
  backend "local" {
    path = "../state/terraform.tfstate"
  }
}

provider "aws" {
  region = "us-east-1"
}

# An S3 bucket is an online storage folder. This one stays empty.
resource "aws_s3_bucket" "demo" {
  bucket_prefix = "devsecops-demo-"
  force_destroy = true
}

# VULNERABILITY 4: every "block public access" safety switch is off.
resource "aws_s3_bucket_public_access_block" "demo" {
  bucket                  = aws_s3_bucket.demo.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# This policy lets anyone on the internet read files in the bucket.
resource "aws_s3_bucket_policy" "public_read" {
  bucket     = aws_s3_bucket.demo.id
  depends_on = [aws_s3_bucket_public_access_block.demo]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicRead"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.demo.arn}/*"
    }]
  })
}

# VULNERABILITY 5: the whole internet may knock on the SSH login door.
# This firewall is not attached to any server.
resource "aws_security_group" "demo" {
  name        = "devsecops-demo"
  description = "Demo firewall for the DevSecOps project"

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}