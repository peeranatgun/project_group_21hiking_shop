// แสดงราคาเป็นบาท เช่น 1,290 ฿
export function formatPrice(n) {
  return Number(n).toLocaleString('th-TH', { maximumFractionDigits: 2 }) + ' ฿'
}

// แปลงค่า image (JSON array string / array / string เดี่ยว / null) ให้เป็น array ของ path/url เสมอ
export function parseImages(raw) {
  if (!raw) return []
  if (Array.isArray(raw)) {
    return raw.map((v) => String(v || '').trim()).filter(Boolean)
  }
  if (typeof raw === 'string') {
    const trimmed = raw.trim()
    if (!trimmed) return []
    if (trimmed.startsWith('[')) {
      try {
        const parsed = JSON.parse(trimmed)
        if (Array.isArray(parsed)) {
          return parsed.map((v) => String(v || '').trim()).filter(Boolean)
        }
      } catch (_) {
        // หากไม่ใช่ JSON ที่ถูกต้อง ให้ถือว่าเป็น path เดี่ยว
      }
    }
    return [trimmed]
  }
  return []
}

// ดึงรายการรูปภาพทั้งหมดของออบเจกต์สินค้า
export function productImages(product) {
  if (!product || typeof product !== 'object') return []
  if (Array.isArray(product.images) && product.images.length) {
    return parseImages(product.images)
  }
  return parseImages(product.image)
}

// ถ้าใน DB เก็บเป็นลิงก์เต็ม (http...) จะใช้รูปนั้น ถ้าไม่มีจะคืนค่า null เพื่อแสดงกล่องว่างแทน
// รองรับทั้งลิงก์เต็ม (http...) และ path จากโฟลเดอร์ uploads/
export function imageUrl(image) {
  const list = parseImages(image)
  const target = list[0]
  if (!target) return null
  if (/^https?:\/\//.test(target)) return target
  const cleanPath = target.replace(/^\/+/, '')
  return `http://localhost/project_group_21hiking_shop/php_api/${cleanPath}`
}

// สถานะคำสั่งซื้อ
const STATUS = {
  pending: { label: 'รอชำระเงิน', cls: 'bg-warning text-dark' },
  paid: { label: 'ชำระเงินแล้ว', cls: 'bg-info text-dark' },
  shipped: { label: 'จัดส่งแล้ว', cls: 'bg-primary' },
  completed: { label: 'สำเร็จ', cls: 'bg-success' },
  cancelled: { label: 'ยกเลิก', cls: 'bg-secondary' },
}
export const statusList = Object.keys(STATUS)
export const statusLabel = (s) => STATUS[s]?.label || s
export const statusClass = (s) => STATUS[s]?.cls || 'bg-secondary'

// วันที่จาก MySQL (2026-11-14 13:00:00) -> วันที่แบบไทย
export function formatDate(d) {
  if (!d) return ''
  return new Date(d.replace(' ', 'T')).toLocaleString('th-TH', { dateStyle: 'medium', timeStyle: 'short' })
}