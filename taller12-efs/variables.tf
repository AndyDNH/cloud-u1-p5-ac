variable "region" {
    #Region donde se desplegaran los recursos
    description = "Aws region"
    type = string
    default = "us-east-1" 
}

variable "ami_id" {
    description = "Id de la Ami"
    type = string
    default = "ami-00f43ee0e98d52529"
  
}

variable "tipo_instancia" {
    description = "Tipo de instancia"
    type = string
    default = "t2.micro"  
}

variable "nombre_llave" {
    description = "Nombre par de llaves"
    type = string
    default = "mi-primera-llave-ac"  
}

variable "cantidad_instancias" {
    description = "Cantidad de instancias"
    type = number
    default = 2 
}

variable "subnet_ids" {
  description = "Valor subnets"
  type = list(string)
  default = ["subnet-0fffda1d75b97124f", "subnet-05e1bf305c05567d2", "subnet-04d7c76a69fa4e76b", "subnet-0795008a43e301b5b", "subnet-0e8b5ec0faaa02457"]
}