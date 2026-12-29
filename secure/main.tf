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

# FIX 5: turn on every "block public access" safety switch.
# The public-read policy from the insecure version is gone too.
resource "aws_s3_bucket_public_access_block" "demo" {
  bucket                  = aws_s3_bucket.demo.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# FIX 6: ask for encryption in writing instead of relying on the AWS default.
# Accepted risk: your own (customer managed) key costs money, so we use the
# free AES256 option. The next line tells Trivy that we chose this on purpose.
# trivy:ignore:AWS-0132
resource "aws_s3_bucket_server_side_encryption_configuration" "demo" {
  bucket = aws_s3_bucket.demo.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# FIX 7: only private 10.0.x.x addresses may use SSH, not the whole internet.
# This firewall is not attached to any server.
resource "aws_security_group" "demo" {
  name        = "devsecops-demo"
  description = "Demo firewall for the DevSecOps project"

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }
}