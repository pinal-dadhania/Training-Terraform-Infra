resource "aws_vpc" "main" {
  cidr_block = var.cidr_block

  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.name}-vpc"
  }
  
}

#-----------------------------------Internet Gateway-----------------------------------

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.name}-igw"
  }
}

#-----------------------------------Route Table-----------------------------------





#------------------------------------Public Subnet-----------------------------------

resource "aws_subnet" "public_snet" {
  count = length(var.public_subnets)

  vpc_id = aws_vpc.main.id
  cidr_block = var.public_subnets[count.index]
  availability_zone = var.azs[count.index]

  map_public_ip_on_launch = true

  tags = {
    Name = "${var.name}-public-snet-${count.index + 1}"
  }
}

#------------------------------------Private APP Subnet-----------------------------------

resource "aws_subnet" "private_snet_app" {
  count = length(var.private_app_subnets)

  vpc_id = aws_vpc.main.id
  cidr_block = var.private_app_subnets[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.name}-private-snet-app-${count.index + 1}"
  }
}

#------------------------------------Private DB Subnet-----------------------------------

resource "aws_subnet" "private_snet_db" {
  count = length(var.private_db_subnets)

  vpc_id = aws_vpc.main.id
  cidr_block = var.private_db_subnets[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.name}-private-snet-db-${count.index + 1}"
  }
  
}

#------------------------------------Public Route Table-----------------------------------

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  
  tags = {
    Name = "${var.name}-public-rt"
  }
  
}

#------------------------------------Public Route Table Association-----------------------------------

resource "aws_route_table_association" "public_rt_assoc" {
  count = length(var.public_subnets)

  subnet_id = aws_subnet.public_snet[count.index].id
  route_table_id = aws_route_table.public_rt.id
}

#------------------------------------NAT Gateway Per AZ-----------------------------------

resource "aws_eip" "nat" {
  domain = "vpc"
  tags = {
    Name = "${var.name}-nat-eip"
  }
}

resource "aws_nat_gateway" "nat_gw" {
  count = length(var.public_subnets)

  allocation_id = aws_eip.nat.id
  subnet_id = aws_subnet.public_snet[0].id

  tags = {
    Name = "${var.name}-nat-gw"
  }

  depends_on = [aws_internet_gateway.igw]
}

#------------------------------------Private Route Table Per AZ-----------------------------------

resource "aws_route_table" "private_rt" {
  count = length(var.private_app_subnets)

  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw[count.index].id    
    }
  
  tags = {
     Name = "${var.name}-private-rt-${count.index + 1}"
   }

}

#------------------------------------Private Route Table Association-----------------------------------

resource "aws_route_table_association" "private_rt_assoc_app" {
  count = length(var.private_app_subnets)

  subnet_id = aws_subnet.private_snet_app[count.index].id
  route_table_id = aws_route_table.private_rt[count.index].id
}

resource "aws_route_table_association" "private_rt_assoc_db" {
  count = length(var.private_db_subnets)

  subnet_id = aws_subnet.private_snet_db[count.index].id
  route_table_id = aws_route_table.private_rt[count.index].id
}
