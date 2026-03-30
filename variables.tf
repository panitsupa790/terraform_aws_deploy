variable "region" {
  description = "AWS Region"
  type        = string
  default     = "ap-southeast-1" # Singapore
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "wellness-app"
}

# -----------------
# Sensitive Values
# -----------------
variable "database_url" {
  description = "PostgreSQL Connection String (Supabase/Neon)"
  type        = string
  sensitive   = true
}

variable "nextauth_secret" {
  description = "NextAuth Secret string"
  type        = string
  sensitive   = true
}
