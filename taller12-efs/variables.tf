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