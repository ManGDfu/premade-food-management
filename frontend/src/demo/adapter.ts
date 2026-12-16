import { AxiosError, AxiosHeaders, type AxiosAdapter } from 'axios'
import dayjs from 'dayjs'
import { demoRoles, demoUser, fixtures } from './fixtures'

type Row = Record<string, unknown>
const tables = fixtures

const isLowStock = (row: Row) => Number(row.stock_qty) < Number(row.safety_stock)
const daysUntilExpiry = (row: Row) => dayjs(String(row.expiry_date)).diff(dayjs().startOf('day'), 'day')
const sum = (rows: Row[], field: string) => rows.reduce((total, row) => total + Number(row[field]), 0)

function overview() {
  const purchases = tables['purchase-orders'].rows
  const sales = tables['sales-orders'].rows
  const products = tables.products.rows
  const inventory = tables.inventory.rows
  const recent = (row: Row) => dayjs(String(row.order_date)).isAfter(dayjs().subtract(30, 'day'))

  return {
    pending_purchase_orders: purchases.filter((row) => row.order_status === 'PENDING').length,
    low_stock_count: inventory.filter(isLowStock).length,
    expiring_inventory_count: inventory.filter((row) => daysUntilExpiry(row) >= 0 && daysUntilExpiry(row) <= 7).length,
    in_transit_sales_orders: sales.filter((row) => row.order_status === 'SHIPPED').length,
    recent_purchase_amount: sum(purchases.filter(recent), 'order_total_amount'),
    recent_sales_amount: sum(sales.filter(recent), 'order_total_amount'),
    top_products: products.map((product) => {
      const lines = sales.filter((row) => row.order_status !== 'CANCELLED')
        .flatMap((order) => order.details as Row[])
        .filter((line) => line.product_id === product.product_id)
      return {
        product_id: product.product_id,
        product_name: product.product_name,
        total_qty: sum(lines, 'sales_qty'),
        total_amount: lines.reduce((total, line) => total + Number(line.sales_qty) * Number(line.sales_unit_price), 0),
      }
    }).sort((a, b) => b.total_qty - a.total_qty).slice(0, 5),
  }
}

function listRows(rows: Row[], params: Row) {
  const { page = 1, page_size = 20, keyword, low_stock, expiring_in_days, ...filters } = params
  const term = String(keyword ?? '').trim().toLowerCase()
  const result = rows.filter((row) =>
    (!term || Object.values(row).some((value) => typeof value === 'string' && value.toLowerCase().includes(term))) &&
    (!low_stock || isLowStock(row)) &&
    (!expiring_in_days || (daysUntilExpiry(row) >= 0 && daysUntilExpiry(row) <= Number(expiring_in_days))) &&
    Object.entries(filters).every(([field, value]) => value == null || value === '' || row[field] === value),
  )
  const offset = (Number(page) - 1) * Number(page_size)
  return { items: result.slice(offset, offset + Number(page_size)), total: result.length, page, page_size }
}

function materialRequirement(order: Row) {
  const recipe = tables.recipes.rows.find((row) => row.recipe_id === order.recipe_id)
  const items = (recipe?.ingredients as Row[] | undefined ?? []).map((line) => {
    const ingredient = tables.ingredients.rows.find((row) => row.ingredient_id === line.ingredient_id)
    return {
      ingredient_id: line.ingredient_id, ingredient_name: ingredient?.ingredient_name,
      unit: ingredient?.unit, required_qty: +(Number(line.ingredient_qty) * Number(order.production_qty)).toFixed(3),
    }
  })
  return { work_order_id: order.work_order_id, production_qty: order.production_qty, items }
}

export const demoAdapter: AxiosAdapter = async (config) => {
  const [resource, id, action] = (config.url ?? '').split('/').filter(Boolean)
  const method = config.method ?? 'get'
  const respond = (data: unknown, status = 200) => ({
    data: structuredClone(data), status, statusText: String(status), headers: new AxiosHeaders(), config,
  })
  const reject = (detail: string, status: number) => {
    throw new AxiosError(detail, 'ERR_BAD_REQUEST', config, undefined, respond({ detail }, status))
  }

  if (resource === 'auth' && id === 'login' && method === 'post') {
    const credentials = JSON.parse(config.data ?? '{}')
    return credentials.username === demoUser.username && credentials.password === 'Pass@123'
      ? respond({ user: demoUser, role: demoRoles[0] })
      : reject('请使用演示账号登录', 401)
  }
  if (method !== 'get') return reject('离线演示仅供浏览。请启动完整项目后进行数据编辑或订单流转。', 403)

  if (resource === 'auth' && id === 'me') return respond(demoUser)
  if (resource === 'roles') return respond(demoRoles)
  if (resource === 'health') return respond(id === 'db' ? { status: 'ok', database: '离线样例数据' } : { status: 'ok' })
  if (resource === 'dashboard' && id === 'overview') return respond(overview())

  const table = tables[resource]
  if (!table) return reject('演示接口不存在', 404)
  if (!id) return respond(listRows(table.rows, config.params ?? {}))
  const row = table.rows.find((item) => item[table.idField] === id)
  if (!row) return reject('演示记录不存在', 404)
  if (resource === 'work-orders' && action === 'material-requirement') return respond(materialRequirement(row))
  if (!action) return respond(row)
  return reject('演示接口不存在', 404)
}
