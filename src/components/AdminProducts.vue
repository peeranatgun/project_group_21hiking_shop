<template>
  <div>
    <div class="d-flex justify-content-between align-items-center mb-3">
      <span class="text-muted small">{{ products.length }} รายการ</span>
      <button class="btn btn-dark btn-sm px-3" @click="newProduct">+ เพิ่มสินค้า</button>
    </div>

    <div v-if="msg" class="alert alert-success py-2 small">{{ msg }}</div>
    <div v-if="error" class="alert alert-danger py-2 small">{{ error }}</div>

    <!-- ฟอร์มเพิ่ม/แก้ไข -->
    <form v-if="form" @submit.prevent="save" class="card p-4 mb-4">
      <h6 class="mb-3">{{ editingId ? 'แก้ไขสินค้า' : 'เพิ่มสินค้าใหม่' }}</h6>
      <div class="row g-3">
        <div class="col-md-8">
          <label class="form-label small">ชื่อสินค้า</label>
          <input v-model.trim="form.name" class="form-control" required />
        </div>
        <div class="col-md-4">
          <label class="form-label small">หมวดหมู่</label>
          <input
            v-model.trim="form.category"
            list="category-options"
            class="form-control"
            placeholder="เลือกหรือพิมพ์หมวดหมู่..."
          />
          <datalist id="category-options">
            <option v-for="c in existingCategories" :key="c" :value="c"></option>
          </datalist>
        </div>
        <div class="col-12">
          <label class="form-label small">รายละเอียด</label>
          <textarea v-model.trim="form.description" class="form-control" rows="2"></textarea>
        </div>
        <div class="col-md-4">
          <label class="form-label small">ราคา (บาท)</label>
          <input v-model.number="form.price" type="number" min="0" step="0.01" class="form-control" required />
        </div>
        <div class="col-md-4">
          <label class="form-label small">สต็อก</label>
          <input v-model.number="form.stock" type="number" min="0" class="form-control" required />
        </div>
        <div class="col-md-4">
          <label class="form-label small">ไซส์ (คั่นด้วยคอมมา)</label>
          <input v-model.trim="form.sizes" class="form-control" placeholder="S,M,L,XL" />
        </div>
        <div class="col-12">
          <label class="form-label small">รูปสินค้า (เลือกได้หลายรูป · JPG, PNG, WEBP ไม่เกิน 3MB ต่อไฟล์)</label>
          <input
            ref="fileInput"
            type="file"
            accept="image/jpeg,image/png,image/webp"
            multiple
            class="form-control"
            @change="onFile"
          />
          <div v-if="uploading" class="small text-muted mt-1">กำลังอัปโหลดรูปภาพ...</div>

          <div v-if="form.images && form.images.length" class="d-flex flex-wrap gap-2 mt-3">
            <div
              v-for="(item, idx) in form.images"
              :key="idx"
              class="position-relative border rounded bg-light"
              style="width: 96px; height: 96px; overflow: hidden"
            >
              <img
                :src="img(item)"
                alt=""
                class="w-100 h-100"
                style="object-fit: cover"
              />
              <span
                v-if="idx === 0"
                class="badge bg-dark position-absolute bottom-0 start-0 rounded-0"
                style="font-size: 10px"
              >
                รูปหลัก
              </span>
              <button
                type="button"
                class="btn btn-danger btn-sm position-absolute top-0 end-0 p-0 d-flex align-items-center justify-content-center"
                style="width: 20px; height: 20px; font-size: 12px; line-height: 1"
                title="ลบรูปนี้"
                @click="removeImage(idx)"
              >
                &times;
              </button>
            </div>
          </div>
        </div>
      </div>
      <div class="mt-4 d-flex gap-2">
        <button class="btn btn-dark px-4" :disabled="saving || uploading">{{ saving ? 'กำลังบันทึก...' : 'บันทึก' }}</button>
        <button type="button" class="btn btn-outline-dark px-4" @click="form = null">ยกเลิก</button>
      </div>
    </form>

    <div v-if="loading" class="text-center text-muted py-5">กำลังโหลด...</div>

    <div v-else class="card">
      <div class="table-responsive">
        <table class="table align-middle mb-0">
          <thead class="small text-muted">
            <tr><th></th><th>สินค้า</th><th class="text-end">ราคา</th><th class="text-end">สต็อก</th><th></th></tr>
          </thead>
          <tbody>
            <tr v-for="p in products" :key="p.id">
              <td style="width: 68px">
                <div class="position-relative bg-light rounded" style="width: 48px; height: 48px; overflow: hidden">
                  <img v-if="coverImg(p)" :src="img(coverImg(p))" alt="" class="w-100 h-100" style="object-fit: cover" />
                </div>
              </td>
              <td>
                <div class="fw-semibold">{{ p.name }}</div>
                <div class="text-muted small">{{ p.category }} &middot; {{ p.sizes }}</div>
              </td>
              <td class="text-end">{{ price(p.price) }}</td>
              <td class="text-end">{{ p.stock }}</td>
              <td class="text-end text-nowrap">
                <button class="btn btn-sm btn-outline-dark me-1" @click="edit(p)">แก้ไข</button>
                <button class="btn btn-sm btn-outline-danger" @click="remove(p)">ลบ</button>
              </td>
            </tr>
            <tr v-if="!products.length">
              <td colspan="5" class="text-center text-muted py-4">ยังไม่มีสินค้า</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</template>

<script>
import api from '../api'
import { formatPrice, imageUrl } from '../utils'

const empty = () => ({
  name: '',
  description: '',
  price: '',
  stock: 0,
  sizes: 'S,M,L,XL',
  category: '',
  image: '',
  images: [],
})

function parseImages(raw) {
  if (!raw) return []
  if (Array.isArray(raw)) return raw.filter(Boolean)
  if (typeof raw === 'string') {
    const trimmed = raw.trim()
    if (!trimmed) return []
    if (trimmed.startsWith('[')) {
      try {
        const parsed = JSON.parse(trimmed)
        if (Array.isArray(parsed)) return parsed.filter(Boolean)
      } catch (_) {
        // หาก parse ไม่สำเร็จ ให้ถือว่าเป็น path เดี่ยว
      }
    }
    return [trimmed]
  }
  return []
}

export default {
  name: 'AdminProducts',
  data() {
    return {
      products: [], form: null, editingId: null,
      loading: true, saving: false, uploading: false, error: '', msg: '',
    }
  },
  computed: {
    existingCategories() {
      const defaults = ['แจ็คเก็ต', 'เสื้อแขนยาว', 'เสื้อแขนสั้น', 'กางเกงเดินป่า', 'อุปกรณ์เดินป่า']
      const fromDb = this.products.map((p) => (p.category || '').trim()).filter(Boolean)
      return [...new Set([...fromDb, ...defaults])]
    },
  },
  created() { this.load() },
  methods: {
    price: formatPrice,
    img: imageUrl,
    productImages(p) {
      if (Array.isArray(p.images) && p.images.length) return p.images
      return parseImages(p.image)
    },
    coverImg(p) {
      const imgs = this.productImages(p)
      return imgs[0] || ''
    },
    syncCover() {
      if (!this.form) return
      this.form.image = (this.form.images && this.form.images[0]) || ''
    },
    async load() {
      try {
        const { data } = await api.get('/products/index.php')
        this.products = data
      } catch (e) {
        this.error = 'โหลดสินค้าไม่สำเร็จ'
      } finally {
        this.loading = false
      }
    },
    newProduct() {
      this.editingId = null
      this.form = empty()
      this.error = this.msg = ''
    },
    edit(p) {
      const imgs = this.productImages(p)
      this.editingId = p.id
      this.form = {
        ...p,
        images: [...imgs],
        image: imgs[0] || '',
      }
      this.error = this.msg = ''
      window.scrollTo({ top: 0, behavior: 'smooth' })
    },
    removeImage(index) {
      if (!this.form || !Array.isArray(this.form.images)) return
      this.form.images.splice(index, 1)
      this.syncCover()
    },
    async onFile(e) {
      const files = Array.from(e.target.files || [])
      if (!files.length) return
      this.error = ''
      this.uploading = true
      try {
        const fd = new FormData()
        files.forEach((file) => fd.append('images[]', file))
        const { data } = await api.post('/upload.php', fd)
        const uploaded = Array.isArray(data.paths) && data.paths.length
          ? data.paths
          : (Array.isArray(data.urls) && data.urls.length ? data.urls : (data.url ? [data.url] : []))
        this.form.images = [...(this.form.images || []), ...uploaded]
        this.syncCover()
      } catch (err) {
        this.error = err.response?.data?.error || 'อัปโหลดรูปไม่สำเร็จ'
      } finally {
        this.uploading = false
        if (this.$refs.fileInput) this.$refs.fileInput.value = ''
      }
    },
    async save() {
      this.error = this.msg = ''
      this.saving = true
      try {
        const imgs = this.form.images || []
        const payload = {
          ...this.form,
          images: imgs,
          image: imgs[0] || null,
        }
        if (this.editingId) {
          await api.put('/products/index.php', payload, { params: { id: this.editingId } })
        } else {
          await api.post('/products/index.php', payload)
        }
        this.msg = this.editingId ? 'แก้ไขสินค้าแล้ว' : 'เพิ่มสินค้าแล้ว'
        this.form = null
        await this.load()
      } catch (e) {
        this.error = e.response?.data?.error || 'บันทึกไม่สำเร็จ'
      } finally {
        this.saving = false
      }
    },
    async remove(p) {
      if (!confirm(`ลบสินค้า "${p.name}" ?`)) return
      this.error = this.msg = ''
      try {
        await api.delete('/products/index.php', { params: { id: p.id } })
        this.msg = 'ลบสินค้าแล้ว'
        await this.load()
      } catch (e) {
        this.error = e.response?.data?.error || 'ลบไม่สำเร็จ'
      }
    },
  },
}
</script>