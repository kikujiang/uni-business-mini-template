<template>
  <view class="detail-list-container">
    <view class="model-row">
      <view class="model-bar"></view>
      <text class="model-label">型号：</text>
      <text class="model-value">{{ modelNumber }}</text>
    </view>
    <view v-for="(udi, idx) in udiList" :key="idx" class="udi-card" @click="goToProductDetail(udi)">
      <view class="udi-row">
        <text class="udi-label">UDI码：</text>
        <text class="udi-value ellipsis">{{ udi }}</text>
      </view>
      <view class="date-row">
        <text class="date-value">{{ validDate }}</text>
      </view>
      <image src="/static/store/arrow_detail_list.png" class="arrow-icon" />
    </view>
  </view>
</template>

<script>
export default {
  data() {
    return {
      modelNumber: '',
      udiList: [],
      validDate: ''
    }
  },
  onLoad(option) {
    console.log('onLoad option:', option)
    this.modelNumber = decodeURIComponent(option.model_number || '')
    if (option.udi) {
      const udiStr = decodeURIComponent(option.udi)
      console.log('option.udi:', udiStr)
      this.udiList = udiStr.split(',')
    }
    this.validDate = '2025.01.10 – 2026.01.10'
  },
  onShow() {
    console.log('onShow')
  },
  methods: {
    goToProductDetail(udi) {
      const url = '/src/pages/examples/scan-detail?udi=' + encodeURIComponent(udi)
      uni.navigateTo({ url })
    }
  }
}
</script>

<style scoped>
.detail-list-container {
  background: #f5f7f9;
  min-height: 100vh;
  padding: 0 0 40rpx 0;
}

.header {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 100rpx;
  font-size: 36rpx;
  font-weight: bold;
  background: #f5f7f9;
}

.model-row {
  display: flex;
  align-items: center;
  padding: 30rpx 30rpx 0 30rpx;
}

.model-bar {
  width: 12rpx;
  height: 60rpx;
  border-radius: 6rpx;
  background: #03508B;
  margin-right: 16rpx;
}

.model-label {
  color: #0f4058;
  font-family: "PingFang SC";
  font-size: 34rpx;
  font-style: normal;
  font-weight: 600;
  line-height: normal;
}

.model-value {
  color: #0f4058;
  font-family: "PingFang SC";
  font-size: 34rpx;
  font-style: normal;
  font-weight: 600;
  line-height: normal;
  margin-left: 10rpx;
}

.udi-card {
  background: #fff;
  border-radius: 20rpx;
  margin: 20rpx 20rpx 0 20rpx;
  padding: 26rpx 30rpx;
  box-shadow: 0 2rpx 8rpx rgba(0, 0, 0, 0.03);
  position: relative;
}

.udi-row {
  font-size: 30rpx;
  color: #28282C;
  margin-bottom: 10rpx;
  display: flex;
  align-items: center;
  font-style: normal;
  font-weight: 400;
  line-height: normal;
}

.udi-label {
  color: #28282C;
}

.udi-value {
  color: #28282C;
  font-weight: 500;
  margin-left: 4rpx;
  max-width: 440rpx;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  display: inline-block;
}

.ellipsis {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  display: inline-block;
}

.arrow-icon {
  width: 28rpx;
  height: 28rpx;
  position: absolute;
  right: 30rpx;
  top: 50%;
  transform: translateY(-50%);
}

.date-row {
  font-size: 26rpx;
  color: #999999;
  font-style: normal;
  font-weight: 400;
  line-height: normal;
}

.date-value {
  color: #999999;
}
</style>
