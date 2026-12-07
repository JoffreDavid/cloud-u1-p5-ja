provider "aws" {
    region = var.region
}

#Crear el sg de Ec2
resource "aws_security_group" "mi-sg-ec2" {
    name       = "mi-sg-terraform-ec2"                      #nombre del security group
    description = "SG para mi instancia ec2 desde terraform"#descripcion del security group
    vpc_id     = "vpc-0f159688cebf48cdc"                      #ID del VPC donde se creará el security group
}

#Crear el sg de ELB
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"                   
  description = "Security group para mi load balancer de Terraform" 
  vpc_id      = "vpc-0f159688cebf48cdc"                             
}

#Reglas Sg instancias ec2

#Regla de entrada ssh
resource "aws_vpc_security_group_ingress_rule" "ingress-ssh-rule" {
    security_group_id = aws_security_group.mi-sg-ec2.id
    ip_protocol        = "tcp"
    from_port         = 22
    to_port           = 22
    cidr_ipv4         = "0.0.0.0/0"
 }

 #Regla de entrada http desde el ELB
 resource "aws_vpc_security_group_ingress_rule" "ingress-http-rule" {
    security_group_id = aws_security_group.mi-sg-ec2.id
    ip_protocol        = "tcp"
    from_port         = 80
    to_port           = 80
    cidr_ipv4         = "0.0.0.0/0"
    }

#Regla de salida a intertnet all traffic

resource "aws_vpc_security_group_egress_rule" "egress-all-rule" {
    security_group_id = aws_security_group.mi-sg-ec2.id
    ip_protocol        = "-1"
    cidr_ipv4         = "0.0.0.0/0"
}

#Reglas SG ELB

#Regla de entrada http desde internet

resource "aws_vpc_security_group_ingress_rule" "ingress-http-rule-elb" {
    security_group_id = aws_security_group.mi-sg-elb.id
    ip_protocol        = "tcp"
    from_port         = 80
    to_port           = 80
    cidr_ipv4         = "0.0.0.0/0"
}

#Salida http hacia las instancias ec2
resource "aws_vpc_security_group_egress_rule" "egress-http-rule-elb" {
    security_group_id = aws_security_group.mi-sg-elb.id
    ip_protocol        = "tcp"
    from_port         = 80
    to_port           = 80
    referenced_security_group_id = aws_security_group.mi-sg-ec2.id
 }

#Crear 3 instancias ec2
resource "aws_instance" "mi_instancia_elb" {
    count         = var.canitidad_instancias
    ami           = var.ami_id
    instance_type = var.tipo_instancia
    key_name      = var.nombre_llave
    vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]

    tags = {
    Name = "Mi-instancia-ELB-${count.index + 1}"
}
}

