<template>
  <view class="dashboard-page">
    <view class="header">
      <text class="title">业务模板工作台</text>
      <text class="subtitle">请选择一个示例能力开始开发</text>
    </view>

    <view class="card-list">
      <view class="card" v-for="item in menuItems" :key="item.path" @click="go(item.path)">
        <text class="card-title">{{ item.title }}</text>
        <text class="card-desc">{{ item.desc }}</text>
      </view>
    </view>

    <view class="footer-actions">
      <button class="logout-btn" @click="logout">退出登录</button>
    </view>
  </view>
</template>

<script>
import auth from '@/src/core/auth/session.js'

export default {
  data() {
    return {
      menuItems: [
        { title: '列表示例', desc: '搜索/筛选/分组/跳详情', path: '/src/pages/examples/list-advanced' },
        { title: '详情示例', desc: '详情 + 明细 + 操作流', path: '/src/pages/examples/detail-with-actions' },
        { title: '表单示例', desc: '新增/编辑双模式', path: '/src/pages/examples/form-editable' },
        { title: '统计示例', desc: '日期与多级筛选', path: '/src/pages/examples/usage-stat-advanced' },
        { title: '扫码示例', desc: '扫码 + 列表 + 提交', path: '/src/pages/examples/inout-scan-list' },
        { title: '设置示例', desc: '基础设置与入口组织', path: '/src/pages/examples/settings-basic' }
      ]
    }
  },
  onLoad() {
    if (!auth.isLoggedIn()) {
      uni.reLaunch({ url: '/src/pages/auth/login' })
    }
  },
  methods: {
    go(path) {
      uni.navigateTo({ url: path })
    },
    logout() {
      auth.clearSession()
      uni.reLaunch({ url: '/src/pages/auth/login' })
    }
  }
}
</script>

<style scoped>
.dashboard-page {
  min-height: 100vh;
  background: #f5f7f9;
  padding: 30rpx;
  box-sizing: border-box;
}

.header {
  margin-bottom: 24rpx;
}

.title {
  display: block;
  font-size: 38rpx;
  font-weight: 600;
  color: #1f2d3d;
}

.subtitle {
  display: block;
  margin-top: 8rpx;
  font-size: 26rpx;
  color: #6b7785;
}

.card-list {
  display: flex;
  flex-direction: column;
  gap: 16rpx;
}

.card {
  background: #ffffff;
  border-radius: 16rpx;
  padding: 24rpx;
}

.card-title {
  display: block;
  font-size: 30rpx;
  color: #1f2d3d;
  font-weight: 600;
}

.card-desc {
  display: block;
  margin-top: 8rpx;
  font-size: 24rpx;
  color: #6b7785;
}

.footer-actions {
  margin-top: 32rpx;
}

.logout-btn {
  background: #0f62fe;
  color: #fff;
  border-radius: 10rpx;
  font-size: 28rpx;
}
</style>
