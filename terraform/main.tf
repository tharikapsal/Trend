terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

# Create VPC
resource "aws_vpc" "trendify_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "Trendify-VPC"
    Environment = "Project-2"
  }
}

# Create public subnet
resource "aws_subnet" "trendify_public_subnet" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name = "Trendify-Public-Subnet"
  }
}
# Create Internet Gateway
resource "aws_internet_gateway" "trendify_igw" {
  vpc_id = aws_vpc.trendify_vpc.id

  tags = {
    Name = "Trendify-Internet-Gateway"
  }
}
# Create public route table
resource "aws_route_table" "trendify_public_rt" {
  vpc_id = aws_vpc.trendify_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.trendify_igw.id
  }

  tags = {
    Name = "Trendify-Public-Route-Table"
  }
}
resource "aws_route_table_association" "trendify_public_rta" {
  subnet_id      = aws_subnet.trendify_public_subnet.id
  route_table_id = aws_route_table.trendify_public_rt.id
}
resource "aws_subnet" "trendify_public_subnet_2" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-southeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "Trendify-Public-Subnet-2"
  }
}
resource "aws_route_table_association" "trendify_public_rta_2" {
  subnet_id      = aws_subnet.trendify_public_subnet_2.id
  route_table_id = aws_route_table.trendify_public_rt.id
}
resource "aws_iam_role" "trendify_eks_cluster_role" {
  name = "Trendify-EKS-Cluster-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name        = "Trendify-EKS-Cluster-Role"
    Environment = "Project-2"
  }
}
resource "aws_iam_role_policy_attachment" "trendify_eks_cluster_policy" {
  role       = aws_iam_role.trendify_eks_cluster_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}
resource "aws_iam_role" "trendify_eks_node_role" {
  name = "Trendify-EKS-Node-Role"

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

  tags = {
    Name        = "Trendify-EKS-Node-Role"
    Environment = "Project-2"
  }
}
resource "aws_iam_role_policy_attachment" "trendify_worker_node_policy" {
  role       = aws_iam_role.trendify_eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "trendify_cni_policy" {
  role       = aws_iam_role.trendify_eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "trendify_ecr_policy" {
  role       = aws_iam_role.trendify_eks_node_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}
resource "aws_security_group" "trendify_eks_sg" {
  name        = "Trendify-EKS-SG"
  description = "Security group for Trendify EKS cluster"
  vpc_id      = aws_vpc.trendify_vpc.id

  tags = {
    Name        = "Trendify-EKS-SG"
    Environment = "Project-2"
  }
}
resource "aws_subnet" "trendify_private_subnet_1" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.11.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = false

  tags = {
    Name                              = "Trendify-Private-Subnet-1"
    "kubernetes.io/role/internal-elb" = "1"
  }
}
resource "aws_subnet" "trendify_private_subnet_2" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.12.0/24"
  availability_zone       = "ap-southeast-2b"
  map_public_ip_on_launch = false

  tags = {
    Name                              = "Trendify-Private-Subnet-2"
    "kubernetes.io/role/internal-elb" = "1"
  }
}
resource "aws_route_table" "trendify_private_rt" {
  vpc_id = aws_vpc.trendify_vpc.id

  tags = {
    Name        = "Trendify-Private-Route-Table"
    Environment = "Project-2"
  }
}
resource "aws_route_table_association" "trendify_private_rta_1" {
  subnet_id      = aws_subnet.trendify_private_subnet_1.id
  route_table_id = aws_route_table.trendify_private_rt.id
}
resource "aws_route_table_association" "trendify_private_rta_2" {
  subnet_id      = aws_subnet.trendify_private_subnet_2.id
  route_table_id = aws_route_table.trendify_private_rt.id
}
# Jenkins EC2 Security Group
resource "aws_security_group" "jenkins_sg" {
  name        = "Trendify-Jenkins-SG"
  description = "Security group for Jenkins EC2"
  vpc_id      = aws_vpc.trendify_vpc.id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["106.195.34.228/32"]
  }

  ingress {
    description = "Jenkins web interface"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["106.195.34.228/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "Trendify-Jenkins-SG"
    Environment = "Project-2"
  }
}
# Jenkins EC2 IAM Role
resource "aws_iam_role" "jenkins_ec2_role" {
  name = "Trendify-Jenkins-EC2-Role"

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

  tags = {
    Name        = "Trendify-Jenkins-EC2-Role"
    Environment = "Project-2"
  }
}

# Allow Jenkins EC2 to use AWS Systems Manager
resource "aws_iam_role_policy_attachment" "jenkins_ssm_policy" {
  role       = aws_iam_role.jenkins_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
# Jenkins EC2 Instance Profile
resource "aws_iam_instance_profile" "jenkins_instance_profile" {
  name = "Trendify-Jenkins-Instance-Profile"
  role = aws_iam_role.jenkins_ec2_role.name

  tags = {
    Name        = "Trendify-Jenkins-Instance-Profile"
    Environment = "Project-2"
  }
}
# Find the latest Ubuntu 24.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
# Jenkins EC2 Instance
resource "aws_instance" "jenkins_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.medium"
  subnet_id              = aws_subnet.trendify_public_subnet.id
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.jenkins_instance_profile.name

  associate_public_ip_address = true
  user_data                   = <<-EOF
  #!/bin/bash
  apt-get update -y
  apt-get install -y fontconfig openjdk-21-jre

  install -d -m 0755 /etc/apt/keyrings
  wget -O /etc/apt/keyrings/jenkins-keyring.asc \
    https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key

  echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
    > /etc/apt/sources.list.d/jenkins.list

  apt-get update -y
  apt-get install -y jenkins
  systemctl enable jenkins
  systemctl start jenkins
EOF

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name        = "Trendify-Jenkins-Server"
    Environment = "Project-2"
  }
}
# EKS Cluster
resource "aws_eks_cluster" "trendify_eks" {
  name     = "trendify-eks"
  role_arn = aws_iam_role.trendify_eks_cluster_role.arn

  vpc_config {
    subnet_ids = [
      aws_subnet.trendify_public_subnet.id,
      aws_subnet.trendify_public_subnet_2.id,
      aws_subnet.trendify_private_subnet_1.id,
      aws_subnet.trendify_private_subnet_2.id
    ]

    endpoint_public_access  = true
    endpoint_private_access = true
  }

  depends_on = [
    aws_iam_role_policy_attachment.trendify_eks_cluster_policy
  ]

  tags = {
    Environment = "Project-2"
  }
}
# EKS Managed Node Group
resource "aws_eks_node_group" "trendify_nodes" {
  cluster_name    = aws_eks_cluster.trendify_eks.name
  node_group_name = "trendify-node-group"
  node_role_arn   = aws_iam_role.trendify_eks_node_role.arn

  subnet_ids = [
    aws_subnet.trendify_public_subnet.id,
    aws_subnet.trendify_public_subnet_2.id
  ]

  instance_types = ["t3.small"]

  scaling_config {
    desired_size = 2
    max_size     = 2
    min_size     = 1
  }

  depends_on = [
    aws_iam_role_policy_attachment.trendify_worker_node_policy,
    aws_iam_role_policy_attachment.trendify_cni_policy,
    aws_iam_role_policy_attachment.trendify_ecr_policy
  ]

  tags = {
    Environment = "Project-2"
  }
}
