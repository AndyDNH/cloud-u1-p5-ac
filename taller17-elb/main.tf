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
