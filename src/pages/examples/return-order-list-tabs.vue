<template>
  <view class="return-container">
    <!-- 顶部tab -->
    <view class="main-tabs-row">
      <view class="main-tab-item" :class="{active: activeTab==='old'}" @click="onTabChange('old')">旧型号换货申请单</view>
      <view class="main-tab-item" :class="{active: activeTab==='contamination'}" @click="onTabChange('contamination')">污染换货申请单</view>
    </view>
    <!-- 退货单卡片列表 -->
    <view v-for="(order, idx) in filteredList" :key="order.id" class="order-card" @click="goToDetail(order)">
      <view class="order-header">
        <view class="order-title-row">
          <text class="order-title">| {{ order.title }}</text>
          <image class="arrow-icon" src="/static/arrow_right.png" />
        </view>
        <view class="order-status-time-row">
          <view class="order-status">
            <text v-if="order.status==='cancelled'" class="status-cancelled">已取消</text>
            <text v-else-if="order.status==='rejected'" class="status-rejected">已关闭</text>
            <text v-else-if="order.status==='draft'" class="status-draft">临时保存</text>
            <text v-else-if="order.status==='submitted'" class="status-submitted">已提交(待审核)</text>
            <text v-else-if="order.status==='approved'" class="status-approved">审核通过(待发货)</text>
            <text v-else-if="order.status==='completed'" class="status-completed">完成(已发货)</text>
            <text v-else class="status-unknown">未知状态</text>
          </view>
          <text class="order-time">{{ order.time }}</text>
        </view>
      </view>
      <view class="order-table">
        <view class="table-header">
          <text class="col-model">型号</text>
          <text class="col-price">单价(¥)</text>
          <text class="col-qty">换货数量</text>
        </view>
        <view class="table-row" v-for="item in order.items" :key="item.model">
          <text class="col-model">{{ item.model }}</text>
          <text class="col-price">{{ item.price }}</text>
          <text class="col-qty">{{ Math.abs(item.qty) }}</text>
        </view>
      </view>
    </view>
    <view v-if="loading" style="text-align:center;color:#999;padding:30rpx;">加载中...</view>
    <view v-if="finished && returnList.length > 0" class="loadmore-text">没有更多了</view>
    <view v-if="!loading && returnList.length === 0" class="empty-product-view full-height">
      <image src="/static/store/empty_box.png" class="empty-icon" mode="widthFix" />
      <text class="empty-text">暂无退货单</text>
    </view>
  </view>
</template>

<script>
import http from '@/src/core/request/index.js'
import common from '@/src/core/auth/session.js'
export default {
  data() {
    return {
      activeTab: 'old',
      returnList: [],
      page: 1,
      limit: 10,
      loading: false,
      finished: false,
      store_id: null
    }
  },
  computed: {
    exchangeType() {
      return this.activeTab === 'old' ? 0 : 1
    },
    filteredList() {
      return this.returnList
    }
  },
  onLoad(options) {
    const user = common.getUser() || {}
    this.store_id = user.store_id || (user.store_info && user.store_info.id) || ''
    if (!this.store_id) {
      uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' })
      return
    }
    
    // 支持通过URL参数设置初始tab
    if (options && options.tab) {
      if (options.tab === 'old' || options.tab === 'contamination') {
        this.activeTab = options.tab;
      }
    }
    
    this.page = 1
    this.returnList = []
    this.finished = false
    this.getList()
  },
  onShow() {
    if (!this.store_id) return
    this.page = 1;
    this.returnList = [];
    this.finished = false;
    this.getList();
  },
  methods: {
    async getList(isLoadMore = false) {
      if (this.loading || this.finished) return
      this.loading = true
      http.request('exchange/list', 'GET', {
        store_id: this.store_id,
        exchange_type: this.exchangeType,
        page: this.page,
        limit: this.limit
      }).then((res) => {
        this.loading = false
        if (Array.isArray(res.data)) {
          const list = res.data.map(item => ({
            id: item.id,
            type: this.activeTab === 'old' ? 'old' : 'contamination',
            title: item.product_name,
            status: item.status === -2 ? 'cancelled' : (item.status === -1 ? 'rejected' : (item.status === 1 ? 'draft' : (item.status === 2 ? 'submitted' : (item.status === 3 ? 'approved' : (item.status === 4 ? 'completed' : 'unknown'))))),
            rawStatus: item.status,
            time: item.time_created,
            items: (item.records || []).map(d => ({
              model: d.model_number,
              price: d.price,
              qty: d.quantity
            }))
          }))
          if (isLoadMore) {
            this.returnList = this.returnList.concat(list)
          } else {
            this.returnList = list
          }
          if (list.length < this.limit) {
            this.finished = true
          } else {
            this.finished = false
          }
        } else {
          if (!isLoadMore) this.returnList = []
          this.finished = true
        }
      }).catch(() => {
        this.loading = false
        if (!isLoadMore) this.returnList = []
        this.finished = true
      })
    },
    onTabChange(tab) {
      if (this.activeTab === tab) return
      this.activeTab = tab
      this.page = 1
      this.returnList = []
      this.finished = false
      this.getList()
    },
    onReachBottom() {
      if (this.finished || this.loading) return
      this.page += 1
      this.getList(true)
    },
    goToDetail(order) {
      if (order.rawStatus === 1 || order.rawStatus === 2) {
        // 临时保存(1)或已提交待审核(2)状态，跳转到换货申请页面进行编辑
        const exchangeType = this.exchangeType;
        uni.navigateTo({
          url: `/pages/store/stock/exchange-apply?id=${order.id}&type=${exchangeType}`
        });
      } else if (order.rawStatus === -2 || order.rawStatus === -1 || order.rawStatus === 3 || order.rawStatus === 4) {
        // 已取消(-2)、审核拒绝(-1)、审核通过(3)、完成(4)状态，跳转到详情页面查看
        uni.navigateTo({
          url: `/pages/store/stock/return-detail?id=${order.id}`
        });
      }
    }
  }
}
</script>

<style scoped>
.return-container {
  width: 100vw;
  min-height: 100vh;
  background: #F5F7F9;
  display: flex;
  flex-direction: column;
  padding-bottom: 40rpx;
}
.main-tabs-row {
  display: flex;
  gap: 20rpx;
  padding: 20rpx 30rpx 0 30rpx;
}
.main-tab-item {
  width: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
  border-radius: 10rpx;
  font-weight: 400;
  font-size: 30rpx;
  padding: 23rpx 0;
  color: #0f4058;
  background: #E3EBF5;
  transition: all 0.3s;
}
.main-tab-item.active {
  background: #03508b;
  color: #FFFFFF;
  font-weight: 600;
}
.order-card {
  /* background: #fff; */
  border-radius: 20rpx;
  margin: 30rpx;
  margin-bottom: 0;
  /* box-shadow: 0 2rpx 10rpx rgba(0,0,0,0.03); */
  padding-bottom: 20rpx;
}
.order-header {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  padding: 30rpx 20rpx 10rpx 20rpx;
  position: relative;
}
.order-title-row {
  display: flex;
  align-items: center;
  width: 100%;
  justify-content: space-between;
}
.order-title {
  color: #03508B;
  font-size: 32rpx;
  font-weight: 600;
  margin-right: 10rpx;
}
.order-status-time-row {
  display: flex;
  align-items: center;
  width: 100%;
  justify-content: space-between;
  margin-top: 20rpx;
}
.order-status {
  margin-right: 20rpx;
}
.status-cancelled {
  background: #E3EBF5;
  color: #999;
  border-radius: 8rpx;
  padding: 4rpx 16rpx;
  font-size: 24rpx;
  margin-right: 10rpx;
}
.status-rejected {
  background: #E3EBF5;
  color: #FF2E32;
  border-radius: 8rpx;
  padding: 4rpx 16rpx;
  font-size: 24rpx;
  margin-right: 10rpx;
}
.status-draft {
  background: #E3EBF5;
  color: #f39c12;
  border-radius: 8rpx;
  padding: 4rpx 16rpx;
  font-size: 24rpx;
  margin-right: 10rpx;
}
.status-submitted {
  background: #E3EBF5;
  color: #03508B;
  border-radius: 8rpx;
  padding: 4rpx 16rpx;
  font-size: 24rpx;
  margin-right: 10rpx;
}
.status-approved {
  background: #E3EBF5;
  color: #00AC8D;
  border-radius: 8rpx;
  padding: 4rpx 16rpx;
  font-size: 24rpx;
  margin-right: 10rpx;
}
.status-completed {
  background: #E3EBF5;
  color: #999;
  border-radius: 8rpx;
  padding: 4rpx 16rpx;
  font-size: 24rpx;
  margin-right: 10rpx;
}
.status-unknown {
  background: #E3EBF5;
  color: #999;
  border-radius: 8rpx;
  padding: 4rpx 16rpx;
  font-size: 24rpx;
  margin-right: 10rpx;
}
.order-time {
  color: #999;
  font-size: 24rpx;
}
.order-table {
  margin: 0 20rpx;
  margin-top: 10rpx;
  background: #fff;
  border-radius: 20rpx;
}
.table-header {
  display: flex;
  padding: 20rpx;
  background: #E3EBF5;
  border-top-left-radius: 20rpx;
  border-top-right-radius: 20rpx;
  box-sizing: border-box;
}
.table-header .col-model,
.table-header .col-price,
.table-header .col-qty {
  color: #0F4058;
  font-size: 28rpx;
  font-weight: 400;
}
.table-row {
  display: flex;
  padding: 20rpx;
  border-bottom: 1rpx solid #f0f0f0;
  box-sizing: border-box;
}
.table-row:last-child {
  border-bottom: none;
}
.table-row .col-model,
.table-row .col-price,
.table-row .col-qty {
  color: #28282C;
  font-size: 26rpx;
  font-weight: 400;
}
.col-model {
  width: 260rpx;
  text-align: center;
  font-size: 26rpx;
}
.col-price {
  width: 180rpx;
  text-align: center;
  font-size: 26rpx;
}
.col-qty {
  width: 120rpx;
  text-align: center;
  font-size: 26rpx;
}
.arrow-icon {
  width: 28rpx;
  height: 28rpx;
  margin-left: 10rpx;
}
.empty-product-view {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 400rpx;
  margin-top: 100rpx;
}

.empty-icon {
  width: 180rpx;
  height: 180rpx;
  margin-bottom: 30rpx;
}

.empty-text {
  color: #999;
  font-size: 28rpx;
  margin-top: 10rpx;
}

.full-height {
  height: 100%;
}

.loadmore-text {
  text-align: center;
  color: #999;
  padding: 30rpx;
}
</style> 
