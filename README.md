# WarehouseTracker - Decentralized Inventory Management

A Clarity smart contract for managing warehouse inventory on the Stacks blockchain, providing transparent and immutable tracking of stock levels and movements.

## Features

- **Warehouse Management**: Create and manage multiple warehouses
- **Inventory Tracking**: Add and remove inventory with automatic movement logging
- **Stock Alerts**: Check for low stock conditions based on minimum thresholds
- **Movement History**: Immutable record of all inventory movements
- **Role-based Access**: Warehouse managers can manage their assigned locations

## Contract Functions

### Public Functions
- `create-warehouse(name, location, manager)` - Create a new warehouse
- `add-inventory(warehouse-id, product-sku, quantity, min-threshold)` - Add stock
- `remove-inventory(warehouse-id, product-sku, quantity)` - Remove stock

### Read-only Functions
- `get-warehouse(warehouse-id)` - Get warehouse details
- `get-inventory(warehouse-id, product-sku)` - Get current stock levels
- `check-low-stock(warehouse-id, product-sku)` - Check if stock is below threshold

## Usage

Deploy the contract and start by creating warehouses, then manage inventory through the add/remove functions. All movements are automatically logged for audit purposes.

## Development

Built with Clarity for the Stacks blockchain. Use Clarinet for local development and testing.