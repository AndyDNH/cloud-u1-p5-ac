provider "aws" {
  region = "us-east-1"
}

#Creacion de security group
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-sg-ec2"
  description = "Security group para mi instancia EC2"  
  vpc_id      = "vpc-098881630d1255eba"
}


resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-sg-elb"
  description = "Security group para mi instancia ELB"  
  vpc_id      = "vpc-098881630d1255eba"
}


resource "aws_vpc_security_group_egress_rule" "regla-elb-salida" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
}

resource "aws_vpc_security_group_ingress_rule" "regla-ec2-entrada" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
}

resource "aws_instance" "mi-instancia-con-elb" {
  ami = "ami-03131b864b200af53"
  instance_type = "t2.medium"
  vpc_security_group_ids = [ aws_security_group.mi-sg-ec2.id ]
  key_name = "mi-primera-llave-ac"
  count = 3
  tags = {
    Name = "Mi-instancia-elb - ${count.index + 1}"
  }
  
}
