<template>
  <view class="scan-detail-page">
    <view class="card">
      <view class="row">
        <text class="label">编码</text>
        <text class="value">{{ udi || '-' }}</text>
      </view>
      <view class="row">
        <text class="label">来源</text>
        <text class="value">{{ fromPage || '-' }}</text>
      </view>
      <view class="row textarea-row">
        <text class="label">备注</text>
        <textarea
          class="remark-input"
          v-model="remark"
          maxlength="200"
          placeholder="请输入备注"
          placeholder-class="placeholder"
        />
      </view>
    </view>

    <view class="footer">
      <button class="save-btn" @click="save">保存备注</button>
    </view>
  </view>
</template>

<script>
export default {
  data() {
    return {
      udi: '',
      fromPage: '',
      index: '',
      remark: ''
    }
  },
  onLoad(options) {
    this.udi = options.udi ? decodeURIComponent(options.udi) : ''
    this.fromPage = options.from || ''
    this.index = options.index || ''
    this.remark = options.remark ? decodeURIComponent(options.remark) : ''
  },
  methods: {
    save() {
      uni.setStorageSync('product_remark_data', {
        fromPage: this.fromPage,
        index: this.index,
        remark: this.remark
      })
      uni.showToast({
        title: '保存成功',
        icon: 'success',
        success: () => {
          setTimeout(() => uni.navigateBack(), 500)
        }
      })
    }
  }
}
</script>

<style scoped>
.scan-detail-page {
  min-height: 100vh;
  background: #f5f7f9;
  padding: 30rpx;
  box-sizing: border-box;
}

.card {
  background: #fff;
  border-radius: 16rpx;
  padding: 24rpx;
}

.row {
  margin-bottom: 20rpx;
}

.textarea-row {
  margin-bottom: 0;
}

.label {
  display: block;
  font-size: 24rpx;
  color: #6b7785;
  margin-bottom: 8rpx;
}

.value {
  font-size: 28rpx;
  color: #1f2d3d;
  word-break: break-all;
}

.remark-input {
  width: 100%;
  min-height: 200rpx;
  background: #f5f7f9;
  border-radius: 10rpx;
  padding: 16rpx;
  box-sizing: border-box;
  font-size: 28rpx;
  color: #1f2d3d;
}

.placeholder {
  color: #9aa5b1;
}

.footer {
  margin-top: 24rpx;
}

.save-btn {
  background: #0f62fe;
  color: #fff;
  border-radius: 10rpx;
  font-size: 28rpx;
}
</style>
