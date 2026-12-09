provider "aws" {
  region = "us-east-1"
}

# Creacion de security group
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

# Reglas para EC2 Instances
resource "aws_vpc_security_group_ingress_rule" "regla-ec2-entrada-http" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
}

resource "aws_vpc_security_group_egress_rule" "regla-ec2-salida-all" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Reglas para ELB
resource "aws_vpc_security_group_ingress_rule" "regla-elb-entrada-http" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "regla-elb-salida-http" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
}

# Creacion de las instancias EC2
resource "aws_instance" "mi-instancia-con-elb" {
  ami           = "ami-03131b864b200af53"
  instance_type = "t2.medium"
  # subnet_id            = "subnet-xxxxxxxx" # Descomenta y agrega una subred de tu VPC si no es la default
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
  key_name               = "mi-primera-llave-ac"
  count                  = 3

  tags = {
    Name = "Mi-instancia-elb - ${count.index + 1}"
  }

  user_data = <<-EOF
#!/bin/bash
dnf update -y
dnf install -y httpd
systemctl enable --now httpd

# Declarar las variables
IP=$(hostname -I)
USUARIO=$(whoami)
HOSTNAME=$(hostname)
FECHA=$(date)

# Pagina HTML
cat > /var/www/html/index.html <<HTML
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<title>Mi primera instancia EC2</title>
</head>
<body>
<h1>Bienvenidos a AWS</h1>
<h1>IP: $IP</h1>
<h1>Usuario: $USUARIO</h1>
<h1>Hostname: $HOSTNAME</h1>
<h1>Fecha: $FECHA</h1>
</body>
</html>
HTML
EOF
}


# Crear el aplication load balancing
resource "aws_alb" "mi-ab-terraform" {
  name = "mi-alb-terraform"
  # balanceador false: publico true:interno/privado
  internal = false
  load_balancer_type = "application"
  ip_address_type = "ipv4"
  security_groups = [ aws_security_group.mi-sg-elb.id ]
  subnets = [ "subnet-0fffda1d75b97124f", "subnet-05e1bf305c05567d2", 
  "subnet-04d7c76a69fa4e76b","subnet-0795008a43e301b5b",
  "subnet-0e8b5ec0faaa02457" ] 
  tags = {
    Name = "mi-elb-terraform"
  }
}

resource "aws_lb_target_group" "mi-target-group" {
  name = "mi-target-group-terraform"
  port = 80
  protocol = "HTTP"
  protocol_version = "HTTP1"
  target_type = "instance"
  vpc_id = "vpc-098881630d1255eba"
  load_balancing_algorithm_type = "round_robin"
  health_check {
    # habilitar las comprobaciones de salud 
    enabled = true
    # Protocolo de health check
    protocol = "HTTP"
    port = 80
    path = "/"
    # tiempo entre peticiones
    interval = 30
    # tiempo que espera cuando hace la peticion
    timeout = 5
    healthy_threshold = 2 //numero de respuestas exitosas para considerarlo saludable (normal 1)
    unhealthy_threshold = 2 //numero de respuestas erroneas para considerarlo no saludable (normal 1)
    matcher = "200"
  }
  tags = {
    Name = "mi-target-group-balanceador"
  }  
}

# Asociar las instancias al target group
resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  count = 3
  # funciona como asociacion por el id, el arn es un nombre unico por recurso
  target_group_arn = aws_lb_target_group.mi-target-group.arn
  target_id = aws_instance.mi-instancia-con-elb[count.index].id
  port = 80

}

# Creacion del listener del alb
resource "aws_alb_listener" "mi-listener" {
  load_balancer_arn = aws_alb.mi-ab-terraform.arn
  port = 80
  protocol = "HTTP"
  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.mi-target-group.arn
  }
  
}

