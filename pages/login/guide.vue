<template>
  <view class="guide-container">
    <swiper v-if="guideImages.length > 1" :indicator-dots="true" class="guide-swiper">
      <swiper-item v-for="(img, idx) in guideImages" :key="idx">
        <image :src="img" class="guide-bg" mode="aspectFill" />
      </swiper-item>
    </swiper>
    <image v-else :src="guideImages[0]" class="guide-bg" mode="aspectFill" />
    <button class="guide-btn" @click="goLogin">开始使用</button>
  </view>
</template>

<script>
import http from '@/common/http.js'
export default {
  data() {
    return {
      guideImages: [require('@/static/guide_bg.png')], // 默认图片
    }
  },
  onLoad() {
    this.fetchGuideImages()
  },
  methods: {
    fetchGuideImages() {
      http.send('banner/getList', 'GET', {}, (res) => {
        if (res.code === 0 && Array.isArray(res.data) && res.data.length) {
          this.guideImages = res.data.map(item => item.image_url)
        }
      }, () => {
        // 失败时可选处理
      })
    },
    goLogin() {
      uni.reLaunch({ url: '/pages/login/login' })
    }
  }
}
</script>

<style scoped>
.guide-container {
  width: 100vw;
  height: 100vh;
  position: fixed;
  top: 0;
  left: 0;
  background: #085a94;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  overflow: hidden;
}
.guide-bg {
  width: 100vw;
  height: 100vh;
  position: absolute;
  top: 0;
  left: 0;
  z-index: 0;
}
.guide-btn {
  display: flex;
  width: 570rpx;
  height: 90rpx;
  padding: 10rpx 30rpx;
  justify-content: center;
  align-items: center;
  gap: 10rpx;
  flex-shrink: 0;
  border-radius: 10rpx;
  background: #FFF;
  color: #085a94;
  font-size: 32rpx;
  position: absolute;
  left: 0;
  right: 0;
  bottom: 120rpx;
  margin: 0 auto;
  z-index: 1;
}
.guide-swiper {
  width: 100vw;
  height: 100vh;
  position: absolute;
  top: 0;
  left: 0;
  z-index: 0;
}
</style> 