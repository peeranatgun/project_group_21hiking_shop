<template>
  <section class="container py-5">
    <h3 class="fw-semibold mb-4">สินค้าทั้งหมด</h3>

    <div class="row g-2 mb-4">
      <div class="col-md-6">
        <input v-model.trim="q" class="form-control" placeholder="ค้นหาสินค้า..." />
      </div>
      <div class="col-md-3">
        <select v-model="category" class="form-select">
          <option value="">ทุกหมวดหมู่</option>
          <option v-for="c in categories" :key="c" :value="c">{{ c }}</option>
        </select>
      </div>
    </div>

    <div v-if="loading" class="text-center text-muted py-5">กำลังโหลด...</div>
    <div v-else-if="error" class="alert alert-danger">{{ error }}</div>
    <div v-else-if="!filtered.length" class="text-center text-muted py-5">ไม่พบสินค้า</div>

    <div v-else class="row g-4">
      <div class="col-6 col-md-4 col-lg-3" v-for="p in filtered" :key="p.id">
        <router-link :to="`/products/${p.id}`" class="text-decoration-none text-dark">
          <div
            class="card product-card h-100"
            @mouseenter="startSlideshow(p)"
            @mouseleave="stopSlideshow(p.id)"
          >
            <div class="ratio ratio-1x1 position-relative overflow-hidden">
              <img
                v-if="currentImg(p) && !brokenIds[p.id]"
                :src="currentImg(p)"
                :alt="p.name"
                @error="onImgError(p.id)"
              />
              <div v-else class="d-flex align-items-center justify-content-center text-muted small">
                ไม่มีรูป
              </div>
            </div>
            <div class="pt-3">
              <div class="text-muted small">{{ p.category }}</div>
              <div class="fw-semibold">{{ p.name }}</div>
              <div class="mt-1">
                {{ price(p.price) }}
                <span v-if="p.stock <= 0" class="badge bg-secondary ms-1">หมด</span>
              </div>
            </div>
          </div>
        </router-link>
      </div>
    </div>
  </section>
</template>

<script>
import api from '../api'
import { formatPrice, imageUrl, productImages } from '../utils'

export default {
  name: 'ProductsView',
  data() {
    return {
      products: [],
      q: '',
      category: '',
      loading: true,
      error: '',
      slideIndex: {},
      slideTimers: {},
      brokenIds: {},
    }
  },
  computed: {
    categories() {
      return [...new Set(this.products.map((p) => p.category).filter(Boolean))]
    },
    filtered() {
      const q = this.q.toLowerCase()
      return this.products.filter(
        (p) =>
          (!this.category || p.category === this.category) &&
          (!q || p.name.toLowerCase().includes(q))
      )
    },
  },
  async created() {
    try {
      const { data } = await api.get('/products/index.php')
      this.products = data
    } catch (e) {
      this.error = 'โหลดสินค้าไม่สำเร็จ กรุณาตรวจสอบว่า Apache/MySQL เปิดอยู่'
    } finally {
      this.loading = false
    }
  },
  beforeUnmount() {
    this.clearAllTimers()
  },
  destroyed() {
    this.clearAllTimers()
  },
  methods: {
    price: formatPrice,
    img: imageUrl,
    gallery: productImages,
    currentImg(p) {
      const imgs = this.gallery(p)
      if (!imgs.length) return this.img(p.image)
      const idx = this.slideIndex[p.id] || 0
      return this.img(imgs[idx % imgs.length])
    },
    startSlideshow(p) {
      const imgs = this.gallery(p)
      if (imgs.length <= 1) return
      this.stopSlideshow(p.id)
      let idx = 1
      this.slideIndex = { ...this.slideIndex, [p.id]: idx }
      this.slideTimers[p.id] = setInterval(() => {
        idx = (idx + 1) % imgs.length
        this.slideIndex = { ...this.slideIndex, [p.id]: idx }
      }, 900)
    },
    stopSlideshow(id) {
      if (this.slideTimers[id]) {
        clearInterval(this.slideTimers[id])
        delete this.slideTimers[id]
      }
      if (this.slideIndex[id]) {
        this.slideIndex = { ...this.slideIndex, [id]: 0 }
      }
    },
    clearAllTimers() {
      Object.keys(this.slideTimers).forEach((id) => {
        clearInterval(this.slideTimers[id])
      })
      this.slideTimers = {}
    },
    onImgError(id) {
      this.brokenIds = { ...this.brokenIds, [id]: true }
    },
  },
}
</script>