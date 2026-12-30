
data "azurerm_resource_group" "existing" {
  name = var.resource_group_name
}

locals {
  name_prefix = "founddesk-${var.team_name}"

  common_tags = {
    Project     = "FoundDesk"
    Team        = var.team_name
    Environment = "Training"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_virtual_network" "founddesk" {
  name                = "${local.name_prefix}-vnet"
  address_space       = ["10.16.0.0/16"]
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name

  tags = local.common_tags
}

resource "azurerm_subnet" "founddesk" {
  name                 = "${local.name_prefix}-subnet"
  resource_group_name  = data.azurerm_resource_group.existing.name
  virtual_network_name = azurerm_virtual_network.founddesk.name
  address_prefixes     = ["10.16.1.0/24"]
}

resource "azurerm_network_security_group" "founddesk" {
  name                = "${local.name_prefix}-nsg"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name

  security_rule {
    name                       = "Allow-SSH-Approved-IP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.allowed_ssh_cidr
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

resource "azurerm_subnet_network_security_group_association" "founddesk" {
  subnet_id                 = azurerm_subnet.founddesk.id
  network_security_group_id = azurerm_network_security_group.founddesk.id
}

resource "azurerm_public_ip" "founddesk" {
  name                = "${local.name_prefix}-pip"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.common_tags
}

resource "azurerm_network_interface" "founddesk" {
  name                = "${local.name_prefix}-nic"
  location            = data.azurerm_resource_group.existing.location
  resource_group_name = data.azurerm_resource_group.existing.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.founddesk.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.founddesk.id
  }

  tags = local.common_tags
}

resource "azurerm_linux_virtual_machine" "founddesk" {
  name                = "${local.name_prefix}-vm"
  computer_name       = "founddesk-vm"
  resource_group_name = data.azurerm_resource_group.existing.name
  location            = data.azurerm_resource_group.existing.location
  size                = var.vm_size
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.founddesk.id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }

  identity {
    type = "UserAssigned"

    identity_ids = [
      var.managed_identity_id
    ]
  }

  os_disk {
    name                 = "${local.name_prefix}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(file("${path.module}/../scripts/bootstrap.sh"))

  lifecycle {
    ignore_changes = [vm_agent_platform_updates_enabled, identity]
  }

  boot_diagnostics {}

  tags = local.common_tags
}
