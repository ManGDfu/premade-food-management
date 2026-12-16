import dayjs from 'dayjs'

export function formatMoney(value: number | string | null | undefined): string {
  if (value === null || value === undefined || value === '') {
    return '¥0.00'
  }
  const num = typeof value === 'string' ? Number(value) : value
  if (Number.isNaN(num)) {
    return String(value)
  }
  return `¥${num.toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`
}

export function formatNumber(value: number | string | null | undefined): string {
  if (value === null || value === undefined || value === '') {
    return '0'
  }
  const num = typeof value === 'string' ? Number(value) : value
  if (Number.isNaN(num)) {
    return String(value)
  }
  return num.toLocaleString('zh-CN')
}

export function formatDate(value: string | Date | null | undefined): string {
  if (!value) {
    return '-'
  }
  return dayjs(value).format('YYYY-MM-DD')
}
