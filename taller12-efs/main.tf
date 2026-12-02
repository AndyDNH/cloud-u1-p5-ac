# Proveedor AWS
provider "aws" {
  region = var.region
}

# 1. Security Group para EFS (sin reglas cruzadas internas)
resource "aws_security_group" "mi-sg-efs-14" {
  name        = "mi-security-group-terraform-efs-14"
  description = "Security group para instancia de Terraform con efs"
  vpc_id      = "vpc-098881630d1255eba"

  # Trafico SSH (Opcional ?)
  # ingress {
  #   from_port   = 22
  #   to_port     = 22
  #   protocol    = "tcp"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }

}

# 2. Security Group para las Instancias
resource "aws_security_group" "mi-sg-efs-instancias-14" {
  name        = "mi-security-group-terraform-efs-instancias-14"
  description = "Security group para instancia de Terraform con efs"
  vpc_id      = "vpc-098881630d1255eba"

  # ingress {
  #   from_port   = 22
  #   to_port     = 22
  #   protocol    = "tcp"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }

  #   # trafico salida http stateful permite entrada con la primera solicitud
  # egress {
  #   from_port   = 80
  #   to_port     = 80
  #   protocol    = "tcp"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }
  # # trafico salida https stateful permite entrada con la primera solicitud
  # egress {
  #   from_port   = 443
  #   to_port     = 443
  #   protocol    = "tcp"
  #   cidr_blocks = ["0.0.0.0/0"]
  # }
}

# Otra manera de asignar sg_groups
# resource "aws_security_group_rule" "efs_ingress_para_instancias" {
#   type                     = "ingress"
#   from_port                = 2049
#   to_port                  = 2049
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.mi-sg-efs.id
#   source_security_group_id = aws_security_group.mi-sg-efs-instancias.id
# }

# resource "aws_security_group_rule" "instances_egress_para_efs" {
#   type                     = "egress"
#   from_port                = 2049
#   to_port                  = 2049
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.mi-sg-efs-instancias.id
#   source_security_group_id = aws_security_group.mi-sg-efs.id
# }

# Reglas de entrada sg instancia 
# Entrada ssh
resource "aws_vpc_security_group_ingress_rule" "reglas-entrada-ssh-instancias-14" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  cidr_ipv4 = "0.0.0.0/0"
}

# Reglas de salida instancias

resource "aws_vpc_security_group_egress_rule" "reglas_salida_http_instancias-14" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "reglas-salida-https-instancias-14" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 443
  to_port = 443
  cidr_ipv4 = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "reglas-salida-nfs_instancias-14" {
  security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  referenced_security_group_id = aws_security_group.mi-sg-efs-14.id
}

# -------------------------------------
# Reglas para EFS
resource "aws_vpc_security_group_ingress_rule" "regla-entrada-nfs-14" {
  security_group_id = aws_security_group.mi-sg-efs-14.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  referenced_security_group_id = aws_security_group.mi-sg-efs-instancias-14.id
}

# declaracion de recursos aws, todo lo que quiera aprovisionar desde tf se llama recurso
resource "aws_instance" "mi_instancia_efs" {
  ami = var.ami_id
  #familia
  instance_type = var.tipo_instancia
  key_name      = var.nombre_llave

  count = var.cantidad_instancias
  tags = {
    Name = "MiInstanciaEFS-14 - ${count.index + 1}"
  }
  vpc_security_group_ids = [ aws_security_group.mi-sg-efs-instancias-14.id ] #Asignamos el security group a la instancia
  
}   

resource "aws_efs_file_system" "mi_disco_efs" {
  creation_token = "mi-proyecto-efs"
  encrypted = true
  tags = {
    Name = "Mi-efs-compartido"
  }
}


resource "aws_efs_mount_target" "mount_targets" {
  
  for_each = toset(var.subnet_ids)
  file_system_id = aws_efs_file_system.mi_disco_efs.id
  subnet_id = each.value
  security_groups = [aws_security_group.mi-sg-efs-14.id]
  
}



