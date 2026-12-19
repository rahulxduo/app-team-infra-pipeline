# Development environment parameters (non-sensitive configuration only).
# NEVER place secrets, passwords, or SSH private keys in this file.

project_name = "ordersvc"
environment  = "dev"
location     = "eastus"
region_short = "eus"
owner        = "checkout-team"

vnet_address_space = ["10.10.0.0/16"]

subnets = {
  "app-subnet" = {
    address_prefixes = ["10.10.1.0/24"]
  }
}

app_subnet_name   = "app-subnet"
enable_nsg        = true
allowed_ssh_cidrs = [] # Keep empty by default; only add trusted /32 CIDRs when temporarily needed.

vm_size        = "Standard_B1s"
admin_username = "azureuser"

# Replace with your actual OpenSSH PUBLIC key (e.g., contents of ~/.ssh/id_ed25519.pub).
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIReplaceWithYourActualEd25519PublicKeyForDevOnly dev@example.com"

# Lowercase alphanumeric (3-12 chars). Combined with dev/eus/st to form a globally unique name.
# Example result: ordsvcdeveusst (change prefix if already taken globally in Azure).
storage_account_prefix   = "ordsvc"
storage_replication_type = "LRS"

tags = {
  CostCenter = "demo-dev"
  Service    = "orders"
}
