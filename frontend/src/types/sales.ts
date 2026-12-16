export interface Store {
  store_id: string
  store_name: string
  store_address: string
  store_manager: string
  contact_phone: string
}

export interface StoreCreate {
  store_name: string
  store_address: string
  store_manager: string
  contact_phone: string
}

export type StoreUpdate = Partial<StoreCreate>

export interface SalesDetail {
  sales_detail_id?: string
  sales_order_id?: string
  product_id: string
  sales_qty: number | string
  sales_unit_price: number | string
}

export interface SalesOrder {
  sales_order_id: string
  store_id: string
  order_date: string
  order_status: string
  order_total_amount: number | string
  details: SalesDetail[]
}

export interface SalesDetailCreate {
  product_id: string
  sales_qty: number
  sales_unit_price: number
}

export interface SalesOrderCreate {
  store_id: string
  order_date: string
  order_status?: string
  details: SalesDetailCreate[]
}

export interface SalesOrderUpdate {
  store_id?: string
  order_date?: string
  order_status?: string
  details?: SalesDetailCreate[]
}
