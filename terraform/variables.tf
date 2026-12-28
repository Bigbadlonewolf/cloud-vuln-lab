variable "project_id" {
  description = "The lab project."
  type        = string
}

variable "admin_email" {
  description = "The only account allowed to connect through IAP."
  type        = string
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "zone" {
  type    = string
  default = "us-central1-a"
}

variable "scanner_subnet_cidr" {
  type    = string
  default = "10.20.1.0/24"
}

variable "target_subnet_cidr" {
  type    = string
  default = "10.20.2.0/24"
}

variable "patch_window" {
  description = "true only while targets are being built or patched. Opens web access out for the targets."
  type        = bool
  default     = false
}

variable "isolation_test" {
  description = "true creates three small temporary servers for the isolation test. false removes them."
  type        = bool
  default     = false
}

variable "servers" {
  description = "Which target servers exist. Kept in lab.auto.tfvars. Removing a name deletes that server."
  type        = set(string)
  default     = []

  validation {
    condition     = length(setsubtract(var.servers, ["mail", "web", "database", "file", "payroll"])) == 0
    error_message = "Allowed names: mail, web, database, file, payroll."
  }
}

variable "build_mode" {
  description = "true only while servers are being built. Lets the targets read the scansvc password."
  type        = bool
  default     = false
}

variable "scansvc_password_version" {
  description = "Raise by 1 to generate a new password."
  type        = number
  default     = 1
}

variable "nightly_stop" {
  description = "When all target servers are stopped each night, New York time. Cron format."
  type        = string
  default     = "0 1 * * *"
}

variable "debian9_image" {
  description = "Exact image name. Written to images.auto.tfvars by scripts/pick-images.sh."
  type        = string
  default     = ""
}

variable "debian11_image" {
  type    = string
  default = ""
}

variable "windows_image" {
  type    = string
  default = ""
}
