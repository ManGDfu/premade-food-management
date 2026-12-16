export interface Warehouse {
  warehouse_id: string
  warehouse_name: string
  warehouse_location: string
  warehouse_capacity: number | string
  temperature_type: string
}

export interface WarehouseCreate {
  warehouse_name: string
  warehouse_location: string
  warehouse_capacity: number
  temperature_type: string
}

export type WarehouseUpdate = Partial<WarehouseCreate>

export interface Inventory {
  inventory_id: string
  warehouse_id: string
  ingredient_id: string
  stock_qty: number | string
  production_date: string
  expiry_date: string
  safety_stock: number | string
}

export interface InventoryCreate {
  warehouse_id: string
  ingredient_id: string
  stock_qty: number
  production_date: string
  expiry_date: string
  safety_stock: number
}

export type InventoryUpdate = Partial<InventoryCreate>

export interface TransferDetail {
  transfer_detail_id?: string
  transfer_order_id?: string
  ingredient_id: string
  transfer_qty: number | string
}

export interface TransferOrder {
  transfer_order_id: string
  source_warehouse_id: string
  target_warehouse_id: string
  transfer_date: string
  transfer_type: string
  details: TransferDetail[]
}

export interface TransferDetailCreate {
  ingredient_id: string
  transfer_qty: number
}

export interface TransferOrderCreate {
  source_warehouse_id: string
  target_warehouse_id: string
  transfer_date: string
  transfer_type: string
  details: TransferDetailCreate[]
}

export interface TransferOrderUpdate {
  source_warehouse_id?: string
  target_warehouse_id?: string
  transfer_date?: string
  transfer_type?: string
  details?: TransferDetailCreate[]
}
