#output of vpc module
output "vpc_id" {
    value = aws_vpc.my_vpc.id
    description = "The ID of the VPC"
}

output "igw_id" {
  value = aws_internet_gateway.my_igw.id
}

output "nat_gateway_id" {
  value = aws_nat_gateway.my_nat_gw.id
}

output "public_subnet_ids" {
  value = aws_subnet.public_subnet[*].id
}

output "private_subnet_ids" {
  value = aws_subnet.private_subnet[*].id
}