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
# Create public subnet 1
resource "aws_subnet" "trendify_public_subnet" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = true

  tags = {
    Name                                 = "Trendify-Public-Subnet"
    "kubernetes.io/cluster/trendify-eks" = "shared"
    "kubernetes.io/role/elb"             = "1"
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

# Associate first public subnet with public route table
resource "aws_route_table_association" "trendify_public_rta" {
  subnet_id      = aws_subnet.trendify_public_subnet.id
  route_table_id = aws_route_table.trendify_public_rt.id
}

# Create public subnet 2
resource "aws_subnet" "trendify_public_subnet_2" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-southeast-2b"
  map_public_ip_on_launch = true

  tags = {
    Name                                 = "Trendify-Public-Subnet-2"
    "kubernetes.io/cluster/trendify-eks" = "shared"
    "kubernetes.io/role/elb"             = "1"
  }
}

# Associate second public subnet with public route table
resource "aws_route_table_association" "trendify_public_rta_2" {
  subnet_id      = aws_subnet.trendify_public_subnet_2.id
  route_table_id = aws_route_table.trendify_public_rt.id
}

# EKS cluster IAM role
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

# EKS node IAM role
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

# EKS security group
resource "aws_security_group" "trendify_eks_sg" {
  name        = "Trendify-EKS-SG"
  description = "Security group for Trendify EKS cluster"
  vpc_id      = aws_vpc.trendify_vpc.id

  tags = {
    Name        = "Trendify-EKS-SG"
    Environment = "Project-2"
  }
}

# Create private subnet 1
resource "aws_subnet" "trendify_private_subnet_1" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.11.0/24"
  availability_zone       = "ap-southeast-2a"
  map_public_ip_on_launch = false
tags = {
    Name                                 = "Trendify-Private-Subnet-1"
    "kubernetes.io/cluster/trendify-eks" = "shared"
    "kubernetes.io/role/internal-elb"    = "1"
  }
}

# Create private subnet 2
resource "aws_subnet" "trendify_private_subnet_2" {
  vpc_id                  = aws_vpc.trendify_vpc.id
  cidr_block              = "10.0.12.0/24"
  availability_zone       = "ap-southeast-2b"
  map_public_ip_on_launch = false

  tags = {
    Name                                 = "Trendify-Private-Subnet-2"
    "kubernetes.io/cluster/trendify-eks" = "shared"
    "kubernetes.io/role/internal-elb"    = "1"
  }
}

# Create private route table
resource "aws_route_table" "trendify_private_rt" {
  vpc_id = aws_vpc.trendify_vpc.id

  tags = {
    Name        = "Trendify-Private-Route-Table"
    Environment = "Project-2"
  }
}

# Associate private subnet 1 with private route table
resource "aws_route_table_association" "trendify_private_rta_1" {
  subnet_id      = aws_subnet.trendify_private_subnet_1.id
  route_table_id = aws_route_table.trendify_private_rt.id
}

# Associate private subnet 2 with private route table
resource "aws_route_table_association" "trendify_private_rta_2" {
  subnet_id      = aws_subnet.trendify_private_subnet_2.id
  route_table_id = aws_route_table.trendify_private_rt.id
}