<template>
  <view class="inout-container">
    <view class="content-wrapper">
      <!-- 顶部Tab -->
      <view class="tabs-row">
        <view class="tab-item" :class="{ 'active': activeTab === 'outbound' }" @click="switchTab('outbound')">
          领用出库
        </view>
        <view class="tab-item" :class="{ 'active': activeTab === 'inbound' }" @click="switchTab('inbound')">
          领用退库
        </view>
      </view>

      <!-- 扫码区域 -->
      <view class="scan-section">
        <image :src="scanIcon" class="scan-icon" @click="scanCode"></image>
        <text class="scan-text">扫码</text>
      </view>

      <!-- 产品列表 -->
      <scroll-view class="product-scroll" scroll-y scroll-x>
        <view v-if="productList.length > 0" class="product-table">
          <!-- 表头 -->
          <view class="table-header">
            <text class="col-item col-op">操作</text>
            <text class="col-item col-name">产品名</text>
            <text class="col-item col-model">型号</text>
            <text class="col-item col-qty">{{ qtyColumnHeader }}</text>
            <text class="col-item col-stock">库存数量</text>
          </view>
          <!-- 表格内容 -->
          <view class="table-row" v-for="(item, index) in productList" :key="index" @click="goToDetail(item, index)">
            <view class="col-item col-op">
              <image src="/static/store/delete.png" class="delete-icon" @click.stop="deleteItem(index)"></image>
            </view>
            <text class="col-item col-name">{{ item.product_name || '' }}</text>
            <text class="col-item col-model link-text">{{ item.model_number || '' }}</text>
            <text class="col-item col-qty">{{ item.qty || 1 }}</text>
            <text class="col-item col-stock">{{ item.current_stock || 0 }}</text>
          </view>
        </view>
        <!-- 空状态 -->
        <view v-if="productList.length === 0" class="empty-product-view full-height">
          <image src="/static/store/empty_box.png" class="empty-icon" mode="widthFix" />
          <text class="empty-text">暂无产品信息，请扫码～</text>
        </view>
      </scroll-view>
    </view>

    <!-- 底部按钮 -->
    <view class="bottom-bar">
      <button class="confirm-btn" @click="confirmAction">{{ confirmButtonText }}</button>
    </view>

    <u-toast ref="utoast" />
  </view>
</template>

<script>
import http from '@/src/core/request/index.js'
import common from '@/src/core/auth/session.js'
import uToast from 'uni_modules/uview-ui/components/u-toast/u-toast.vue'
export default {
  components: { uToast },
  data() {
    return {
      activeTab: 'outbound',
      productList: [],
      store_id: ''
    }
  },
  computed: {
    scanIcon() {
      return this.activeTab === 'outbound' ? '/static/store/scan_red.png' : '/static/store/scan_green.png';
    },
    qtyColumnHeader() {
      return this.activeTab === 'outbound' ? '出库数量' : '入库数量';
    },
    confirmButtonText() {
      return this.activeTab === 'outbound' ? '确认出库' : '确认入库';
    }
  },
  onLoad() {
    uni.setNavigationBarTitle({ title: '院内出入库' });
    const user = common.getUser() || {};
    this.store_id = user.store_id || (user.store_info && user.store_info.id) || '';
    if (!this.store_id) {
      this.$nextTick(() => {
        this.$refs.utoast && this.$refs.utoast.show({ type: 'warning', message: '缺少组织信息，请重新登录' });
      });
    }
  },
  onShow() {
    // 检查是否有从产品详情页面返回的备注数据
    const remarkData = uni.getStorageSync('product_remark_data');
    if (remarkData && remarkData.fromPage === 'in') {
      const index = parseInt(remarkData.index);
      if (index >= 0 && index < this.productList.length) {
        // 更新对应产品的备注
        this.productList[index].remark = remarkData.remark;
        uni.showToast({ title: '备注已添加', icon: 'success' });
      }
      // 清除缓存数据
      uni.removeStorageSync('product_remark_data');
    }
  },
  methods: {
    switchTab(tab) {
      this.activeTab = tab;
      this.productList = [];
    },
    scanCode() {
      if (!this.store_id) {
        this.$refs.utoast.show({ type: 'warning', message: '缺少组织信息，请重新登录' });
        return;
      }
      // 领用退库和领用出库都允许扫码
      uni.scanCode({
        scanType: ['barCode', 'datamatrix'],
        success: (res) => {
          let udi = res.result;
          console.log('udi-in:======>', udi);
          // 判断是否已存在该udi
          if (this.productList.some(item => item.udi && item.udi.split(',').includes(udi))) {
            this.$refs.utoast.show({ type: 'warning', message: '重复扫码' });
            return;
          }
          http.request('scan/processUdiScan', 'GET', { udi, store_id: this.store_id }).then((apiRes) => {
            if (apiRes.data) {
              // 只允许唯一UDI
              this.productList.push({
                product_name: apiRes.data.product_name,
                product_id: apiRes.data.product_id,
                model_number: apiRes.data.model_number,
                model_id: apiRes.data.model_id,
                current_stock: apiRes.data.current_stock,
                price: apiRes.data.price,
                qty: 1,
                udi: udi
              });
              this.$refs.utoast.show({ type: 'success', message: '扫码成功' });
            } else {
              this.$refs.utoast.show({ type: 'error', message: '未查找到该编码' });
            }
          }).catch((err) => {
            this.$refs.utoast.show({ type: 'error', message: (err && err.message) || '扫码接口异常' });
          });
        },
        fail: (err) => {
          console.log('scanCode fail', err);
          this.$refs.utoast.show({ type: 'error', message: '扫码失败: ' + (err.errMsg || '') });
        }
      });
    },
    deleteItem(index) {
      const modelId = this.productList[index].model_id;
      this.productList = this.productList.filter(item => item.model_id !== modelId);
    },
    confirmAction() {
      if (!this.productList.length) {
        this.$refs.utoast.show({ type: 'warning', message: '请先扫码添加产品' });
        return;
      }
      if (!this.store_id) {
        this.$refs.utoast.show({ type: 'warning', message: '缺少组织信息，请重新登录' });
        return;
      }
      // items_json需组装：每项包含所有扫码返回字段和备注
      const items = this.productList.map(item => ({
        model_id: item.model_id,
        quantity: item.qty,
        udi: item.udi,
        product_name: item.product_name,
        product_id: item.product_id,
        model_number: item.model_number,
        price: item.price,
        current_stock: item.current_stock,
        remark: item.remark || '' // 添加备注字段
      }));
      // 根据tab类型决定接口和type参数
      if (this.activeTab === 'outbound') {
        http.request('scan/receiveOutbound', 'POST', {
          store_id: this.store_id,
          items_json: JSON.stringify(items),
          type: 'INBOUND'
        }).then(() => {
          this.$refs.utoast.show({ type: 'success', message: '出库成功' });
          this.productList = [];
        }).catch((err) => {
          this.$refs.utoast.show({ type: 'error', message: (err && err.message) || '网络异常' });
        });
      } else {
        http.request('scan/purchaseInbound', 'POST', {
          store_id: this.store_id,
          items_json: JSON.stringify(items),
          type: 'ADJUSTMENT_ADD'
        }).then(() => {
          this.$refs.utoast.show({ type: 'success', message: '入库成功' });
          this.productList = [];
        }).catch((err) => {
          this.$refs.utoast.show({ type: 'error', message: (err && err.message) || '网络异常' });
        });
      }
    },
    goToDetail(item, index) {
      // 跳转到扫码详情页，传递来源页面和索引信息
      const params = [];
      if (item.udi) params.push('udi=' + encodeURIComponent(item.udi));
      if (item.remark) params.push('remark=' + encodeURIComponent(item.remark));
      params.push('from=in'); // 标识来源页面
      params.push('index=' + index); // 传递产品索引
      
      const url = '/src/pages/examples/scan-detail' + (params.length ? ('?' + params.join('&')) : '');
      console.log('url:======>', url);
      uni.navigateTo({ url: url });
    }
  }
}
</script>

<style scoped>
.inout-container {
  width: 100vw;
  height: 100vh;
  background: #F5F7F9;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.content-wrapper {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.tabs-row {
  display: flex;
  padding: 20rpx 30rpx;
  gap: 20rpx;
}

.tab-item {
  flex: 1;
  display: flex;
  justify-content: center;
  align-items: center;
  border-radius: 10rpx;
  font-size: 30rpx;
  padding: 23rpx 0;
  color: #0f4058;
  font-style: normal;
  font-weight: 400;
  line-height: normal;
  background: #E3EBF5;
  transition: all 0.3s;
}

.tab-item.active {
  background: #03508b;
  color: #FFFFFF;
  font-weight: 600;
}

.scan-section {
  background: #fff;
  margin: 20rpx 30rpx;
  border-radius: 20rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 30rpx 0;
}

.scan-icon {
  width: 200rpx;
  height: 200rpx;
  margin-bottom: 20rpx;
}

.scan-text {
  color: #28282c;
  font-size: 30rpx;
  font-style: normal;
  font-weight: 400;
  line-height: normal;
}

.product-scroll {
  flex: 1;
  min-height: 0;
  padding: 0 30rpx;
  box-sizing: border-box;
}

.product-table {
  display: inline-block;
  min-width: 100%;
  background: #fff;
  border-radius: 20rpx;
}

.table-header {
  display: flex;
  padding: 20rpx 20rpx;
  background: #E3EBF5;
  border-top-left-radius: 20rpx;
  border-top-right-radius: 20rpx;
  width: 900rpx;
  box-sizing: border-box;
}

.table-row {
  display: flex;
  padding: 20rpx 20rpx;
  border-bottom: 1rpx solid #f0f0f0;
  width: 900rpx;
  box-sizing: border-box;
}

.table-row:last-child {
  border-bottom: none;
}

.col-item {
  font-size: 26rpx;
  color: #333;
  text-align: center;
}

.table-header .col-item {
  color: #0f4058;
  font-family: "PingFang SC";
  font-size: 28rpx;
  font-style: normal;
  font-weight: 400;
  line-height: normal;
}

.col-op {
  width: 100rpx;
}

.col-name {
  width: 220rpx;
  text-align: center;
}

.col-model {
  width: 260rpx;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.col-qty {
  width: 180rpx;
}

.col-stock {
  width: 180rpx;
}

.link-text {
  color: #0f4058;
  text-decoration: underline;
}

.delete-icon {
  width: 36rpx;
  height: 36rpx;
}

.empty-product-view {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding-top: 100rpx;
}

.empty-icon {
  width: 300rpx;
  height: 300rpx;
  margin-bottom: 30rpx;
}

.empty-text {
  text-align: center;
  color: #999;
  font-size: 28rpx;
  margin: 40rpx 0;
  padding: 20rpx 0;
}

.bottom-bar {
  padding: 10rpx 30rpx 60rpx;
  background: #fff;
  box-shadow: 0 -2rpx 10rpx rgba(0, 0, 0, 0.05);
}

.confirm-btn {
  width: 100%;
  height: 90rpx;
  background: #03508b;
  color: #fff;
  display: flex;
  justify-content: center;
  align-items: center;
  font-size: 30rpx;
  padding: 34rpx 0;
  gap: 10rpx;
  border-radius: 10rpx;
}
</style>
