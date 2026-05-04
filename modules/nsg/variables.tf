variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}

variable "allowed_http_cidrs" {
  type    = list(string)
  default = []
}

variable "allowed_ssh_cidrs" {
  type    = list(string)
  default = []
}

variable "app_port" {
  type    = number
  default = null
}
