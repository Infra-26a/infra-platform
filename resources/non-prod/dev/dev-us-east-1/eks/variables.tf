variable "environment" {
  type = string
}

variable "region" {
  type = string
}

variable "kubernetes_version" {
  type = string
}
variable "instance_type" {
  type = string
}

variable "min_size" {
  type = number
}

variable "desired_size" {
  type = number
}

variable "max_size" {
  type = number
}