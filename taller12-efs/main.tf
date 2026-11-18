# Proveedor AWS
provider "aws" {
  region = var.region
}

# 1. Security Group para EFS (sin reglas cruzadas internas)
resource "aws_security_group" "mi-sg-efs" {
  name        = "mi-security-group-terraform-efs"
  description = "Security group para instancia de Terraform con efs"
  vpc_id      = "vpc-098881630d1255eba"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 2. Security Group para las Instancias
resource "aws_security_group" "mi-sg-efs-instancias" {
  name        = "mi-security-group-terraform-efs-instancias"
  description = "Security group para instancia de Terraform con efs"
  vpc_id      = "vpc-098881630d1255eba"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


resource "aws_security_group_rule" "efs_ingress_from_instances" {
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  security_group_id        = aws_security_group.mi-sg-efs.id
  source_security_group_id = aws_security_group.mi-sg-efs-instancias.id
}

resource "aws_security_group_rule" "instances_egress_to_efs" {
  type                     = "egress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  security_group_id        = aws_security_group.mi-sg-efs-instancias.id
  source_security_group_id = aws_security_group.mi-sg-efs.id
}

#declaracion de recursos aws, todo lo que quiera aprovisionar desde tf se llama recurso
resource "aws_instance" "mi_instancia_efs" {
  ami = var.ami_id
  #familia
  instance_type = var.tipo_instancia
  key_name      = var.nombre_llave
  security_groups = [aws_security_group.mi-sg-efs-instancias.name]
  count = var.cantidad_instancias
  tags = {
    Name = "MiInstanciaEFS - ${count.index + 1} "
  }
  vpc_security_group_ids = [ aws_security_group.mi-sg-efs-instancias.id ] #Asignamos el security group a la instancia
  
}   
