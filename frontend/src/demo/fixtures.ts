import dayjs from 'dayjs'

const date = (offset: number) => dayjs().add(offset, 'day').format('YYYY-MM-DD')
const purchaseDetails = [
  { ingredient_id: 'ING0001', purchase_qty: 50, purchase_unit_price: 18 },
  { ingredient_id: 'ING0002', purchase_qty: 20, purchase_unit_price: 16 },
]
const salesDetails = [
  { product_id: 'PRO0001', sales_qty: 35, sales_unit_price: 24.8 },
  { product_id: 'PRO0002', sales_qty: 20, sales_unit_price: 19.8 },
]

export const demoRoles = [
  { role_id: 'ROL001', role_name: 'Admin', permission_desc: '管理全部业务模块' },
  { role_id: 'ROL002', role_name: 'Purchaser', permission_desc: '管理采购业务' },
  { role_id: 'ROL003', role_name: 'WarehouseKeeper', permission_desc: '管理仓储业务' },
  { role_id: 'ROL004', role_name: 'SalesClerk', permission_desc: '管理销售业务' },
]

export const demoUser = {
  user_id: 'USR0001', role_id: 'ROL001', username: 'user0001',
  real_name: '演示管理员', contact_phone: '00000000001', role: demoRoles[0],
}

export const fixtures: Record<string, { idField: string; rows: Record<string, unknown>[] }> = {
  users: { idField: 'user_id', rows: [demoUser] },
  suppliers: { idField: 'supplier_id', rows: [
    { supplier_id: 'SUP0001', supplier_name: '青禾食材（示例）', contact_person: '采购联系人 A', contact_phone: '00000000002', address: '示例园区 A 栋' },
    { supplier_id: 'SUP0002', supplier_name: '丰味农产（示例）', contact_person: '采购联系人 B', contact_phone: '00000000003', address: '示例园区 B 栋' },
  ] },
  ingredients: { idField: 'ingredient_id', rows: [
    { ingredient_id: 'ING0001', ingredient_name: '鸡腿肉', unit: 'kg', category: '肉类', shelf_life_days: 12 },
    { ingredient_id: 'ING0002', ingredient_name: '香菇', unit: 'kg', category: '菌菇', shelf_life_days: 7 },
    { ingredient_id: 'ING0003', ingredient_name: '糙米', unit: 'kg', category: '谷物', shelf_life_days: 90 },
  ] },
  warehouses: { idField: 'warehouse_id', rows: [
    { warehouse_id: 'WAR0001', warehouse_name: '中央冷链仓', warehouse_location: '示例冷链园 A 区', warehouse_capacity: 12000, temperature_type: 'FROZEN' },
    { warehouse_id: 'WAR0002', warehouse_name: '城市周转仓', warehouse_location: '示例冷链园 B 区', warehouse_capacity: 6000, temperature_type: 'CHILLED' },
  ] },
  inventory: { idField: 'inventory_id', rows: [
    { inventory_id: 'INV000001', warehouse_id: 'WAR0001', ingredient_id: 'ING0001', stock_qty: 18, safety_stock: 25, production_date: date(-5), expiry_date: date(7) },
    { inventory_id: 'INV000002', warehouse_id: 'WAR0002', ingredient_id: 'ING0002', stock_qty: 45, safety_stock: 10, production_date: date(-5), expiry_date: date(2) },
    { inventory_id: 'INV000003', warehouse_id: 'WAR0001', ingredient_id: 'ING0003', stock_qty: 160, safety_stock: 30, production_date: date(-30), expiry_date: date(60) },
  ] },
  factories: { idField: 'factory_id', rows: [
    { factory_id: 'FAC0001', factory_name: '中央生产工厂', factory_location: '示例产业园', manager_name: '生产主管 A', contact_phone: '00000000004' },
  ] },
  products: { idField: 'product_id', rows: [
    { product_id: 'PRO0001', product_name: '香菇鸡腿饭', product_category: '米饭套餐', sales_price: 24.8, shelf_life_days: 30 },
    { product_id: 'PRO0002', product_name: '香菇糙米饭', product_category: '米饭套餐', sales_price: 19.8, shelf_life_days: 20 },
  ] },
  recipes: { idField: 'recipe_id', rows: [
    { recipe_id: 'REC0001', product_id: 'PRO0001', recipe_name: '香菇鸡腿饭配方', recipe_version: '1.0', ingredients: [
      { ingredient_id: 'ING0001', ingredient_qty: 0.18 },
      { ingredient_id: 'ING0002', ingredient_qty: 0.05 },
      { ingredient_id: 'ING0003', ingredient_qty: 0.12 },
    ] },
  ] },
  'work-orders': { idField: 'work_order_id', rows: [
    { work_order_id: 'WO000001', factory_id: 'FAC0001', product_id: 'PRO0001', recipe_id: 'REC0001', production_date: date(0), production_qty: 100 },
  ] },
  stores: { idField: 'store_id', rows: [
    { store_id: 'STO0001', store_name: '示例社区门店', store_address: '示例商业街 1 号', store_manager: '门店主管 A', contact_phone: '00000000005' },
  ] },
  'purchase-orders': { idField: 'purchase_order_id', rows: [
    { purchase_order_id: 'PO000001', supplier_id: 'SUP0001', order_date: date(-2), order_status: 'PENDING', order_total_amount: 1220, details: purchaseDetails },
    { purchase_order_id: 'PO000002', supplier_id: 'SUP0002', order_date: date(-5), order_status: 'COMPLETED', order_total_amount: 320, details: purchaseDetails.slice(1) },
  ] },
  'transfer-orders': { idField: 'transfer_order_id', rows: [
    { transfer_order_id: 'TO000001', source_warehouse_id: 'WAR0001', target_warehouse_id: 'WAR0002', transfer_date: date(-1), transfer_type: 'BALANCE', details: [
      { ingredient_id: 'ING0001', transfer_qty: 8 },
    ] },
  ] },
  'sales-orders': { idField: 'sales_order_id', rows: [
    { sales_order_id: 'SO000001', store_id: 'STO0001', order_date: date(-2), order_status: 'SHIPPED', order_total_amount: 1264, details: salesDetails },
    { sales_order_id: 'SO000002', store_id: 'STO0001', order_date: date(-6), order_status: 'COMPLETED', order_total_amount: 396, details: salesDetails.slice(1) },
  ] },
}
