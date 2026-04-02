<template>
  <view class="stock-detail-container">
    <view class="top-background"></view>
    <navigator title-prop="明细详情" bg-color="transparent" :black-back="false" title-color="#FFFFFF"></navigator>
    <view class="content-wrapper" :style="{ paddingTop: custom_bar + 'px' }">
      <!-- 基础信息和统计 -->
      <view class="card info-stats-container">
        <view class="info-section">
          <view class="info-row">
            <text class="info-label">分类:</text>
            <text class="info-value">{{ productInfo.category }}</text>
          </view>
          <view class="info-row">
            <text class="info-label">名称:</text>
            <text class="info-value">{{ productInfo.name }}</text>
          </view>
          <view class="info-row">
            <text class="info-label">型号:</text>
            <text class="info-value">{{ productInfo.model }}</text>
          </view>
        </view>
        <view class="stats-section">
          <view class="stat-item">
            <text class="stat-value">{{ productInfo.stats.in_stock }}</text>
            <text class="stat-label">入库</text>
          </view>
          <view class="stat-item">
            <text class="stat-value">{{ productInfo.stats.out_stock }}</text>
            <text class="stat-label">出库</text>
          </view>
          <view class="stat-item">
            <text class="stat-value">{{ productInfo.stats.current_stock }}</text>
            <text class="stat-label">库存</text>
          </view>
        </view>
      </view>

      <!-- 筛选栏 -->
      <view class="filters-wrapper">
        <view class="filter-item" @click="showAllFilter">
          <text>全部</text>
          <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix" style="visibility:hidden"></image>
        </view>
        <view class="filter-item" @click="showDirectionPicker">
          <text>入库/出库</text>
          <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix"></image>
        </view>
        <view class="filter-item" @click="showExpireRangePicker">
          <text>{{ selectedExpireRangeText }}</text>
          <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix"></image>
        </view>
      </view>

      <!-- 明细列表 -->
      <scroll-view scroll-y class="udi-scroll"
        @scrolltolower="onLoadMore"
      >
        <view v-for="item in detailList" :key="item.id" :class="['card', 'udi-card', getUdiStatusClass(item.status)]"
          @click="handleUDIClick(item)"
        >
          <view class="udi-header">
            <text class="udi-text">编码: {{ item.udi }}</text>
            <text :class="['udi-status', getUdiStatusClass(item.status)]">{{ item.statusText }}</text>
          </view>
          <view class="udi-body">
            <view class="udi-info-col">
              <view class="udi-info-row">
                <view class="dot"></view>
                <text class="udi-info-label">注册人:</text>
                <text class="udi-info-value">{{ item.manufacturer }}</text>
              </view>
              <view class="udi-info-row">
                <view class="dot"></view>
                <text class="udi-info-label">操作时间:</text>
                <text class="udi-info-value">{{ item.time }}</text>
              </view>
              <view class="udi-info-row">
                <view class="dot"></view>
                <text class="udi-info-label">操作类型:</text>
                <text class="udi-info-value">{{ item.transaction_type_text }}</text>
              </view>
            </view>
            <view class="udi-info-col">
              <view class="udi-info-row">
                <view class="dot"></view>
                <text class="udi-info-label">生产日期:</text>
                <text class="udi-info-value">{{ item.productionDate }}</text>
              </view>
              <view class="udi-info-row">
                <view class="dot"></view>
                <text class="udi-info-label">有效日期:</text>
                <text class="udi-info-value">{{ item.expiryDate }}</text>
              </view>
              <view class="udi-info-row">
                <view class="dot"></view>
                <text class="udi-info-label">{{ item.status === 'used' ? '出库数量:' : '入库数量:'}}</text>
                <text class="udi-info-value">{{ item.quantity }}</text>
              </view>
            </view>
          </view>
          
          <!-- 备注区域 -->
          <view class="remark-section">
            <view class="remark-header">
              <text class="remark-label">备注:</text>
              <view class="remark-buttons">
                <view v-if="!item.editingRemark" class="edit-btn" @click.stop="startEditRemark(item)">
                  <text class="edit-btn-text">编辑</text>
                </view>
                <view v-else class="action-buttons">
                  <view class="cancel-btn" @click.stop="cancelEditRemark(item)">
                    <text class="cancel-btn-text">取消</text>
                  </view>
                  <view class="confirm-btn" @click.stop="saveRemark(item)">
                    <text class="confirm-btn-text">确认</text>
                  </view>
                </view>
              </view>
            </view>
            <textarea 
              class="remark-textarea" 
              :class="{ 'editing': item.editingRemark }"
              v-model="item.tempRemark" 
              :disabled="!item.editingRemark"
              :placeholder="item.editingRemark ? '请输入备注内容...' : '暂无备注'"
              placeholder-class="textarea-placeholder"
              :auto-height="true"
              :maxlength="200"
            />
          </view>
        </view>
        <view v-if="loadingMore" class="loadmore-text">加载中...</view>
        <view v-if="noMore && detailList.length > 0" class="loadmore-text">没有更多了</view>
      </scroll-view>
    </view>
  </view>
</template>

<script>
import Navigator from '@/components/Navigator/Navigator.vue';
import u_storage from '@/src/core/storage/ui-metrics.js';
import http from '@/src/core/request/index.js';
import uCommon from '@/src/core/auth/session.js';

export default {
  components: {
    Navigator
  },
  data() {
    return {
      custom_bar: u_storage.get_custombar(),
      store_id: '',
      model_id: '',
      direction: null,
      page: 1,
      limit: 10,
      summary: {
        in_stock: 0,
        out_stock: 0,
        current_stock: 0
      },
      detailList: [],
      loadingMore: false,
      noMore: false,
      productInfo: {
        category: '',
        name: '',
        model: '',
        stats: {
          in_stock: 0,
          out_stock: 0,
          current_stock: 0
        }
      },
      expireRangeList: [
        { text: '全部', value: '' },
        { text: '一个月以内', value: 'lt1m' },
        { text: '1-3个月', value: '1to3m' },
        { text: '3-6个月', value: '3to6m' },
        { text: '6-12个月', value: '6to12m' },
        { text: '一年以上', value: 'gt12m' }
      ],
      selectedExpireRangeText: '剩余效期',
      selectedExpireRangeValue: '',
      fromPage: '',
      fromType: ''
    };
  },
  onLoad(option) {
    if (!uCommon.isLoggedIn()) {
      uni.showToast({ title: '登录状态失效，请重新登录', icon: 'none' });
      setTimeout(() => {
        uni.reLaunch({ url: '/src/pages/auth/login' });
      }, 1200);
      return;
    }

    const user = uCommon.getUser() || {};
    this.model_id = option.model_id || '';
    this.store_id = option.store_id || user.store_id || (user.store_info && user.store_info.id) || '';

    if (!this.store_id || !this.model_id) {
      uni.showToast({ title: '缺少必要参数，无法加载详情', icon: 'none' });
      return;
    }

    this.productInfo.category = option.category || '';
    this.productInfo.name = option.name || '';
    this.productInfo.model = option.model || '';

    this.fromPage = option.from || '';
    this.fromType = option.type || '';

    if (this.fromPage === 'out' && this.fromType === 'contamination_dirty_out') {
      this.direction = 'out';
    }

    this.page = 1;
    this.noMore = false;
    this.fetchSummary();
    this.fetchDetailList();
  },
  methods: {
    fetchSummary() {
      http.request('stock/getStockSummary', 'GET', {
        store_id: this.store_id,
        model_id: this.model_id
      }).then((res) => {
        const data = res.data || null;
        if (!data) return;
        this.summary = data;
        this.productInfo.category = data.category_name || this.productInfo.category || '';
        this.productInfo.name = data.product_name || this.productInfo.name || '';
        this.productInfo.model = data.model_number || this.productInfo.model || '';
        this.productInfo.stats = {
          in_stock: data.total_in,
          out_stock: data.total_out,
          current_stock: data.current_stock
        };
      }).catch(() => {
        this.productInfo.stats = {
          in_stock: 0,
          out_stock: 0,
          current_stock: 0
        };
      });
    },

    fetchDetailList(isLoadMore = false) {
      if (!isLoadMore) {
        this.page = 1;
        this.noMore = false;
      }
      if (this.loadingMore) return;

      this.loadingMore = true;
      const params = {
        store_id: this.store_id,
        model_id: this.model_id,
        page: this.page,
        limit: this.limit
      };

      if (this.direction) {
        params.direction = this.direction;
      }
      if (this.selectedExpireRangeValue) {
        params.expire_range = this.selectedExpireRangeValue;
      }

      http.request('stock/getStockDetailList', 'GET', params).then((res) => {
        const rows = Array.isArray(res.data) ? res.data : [];
        const list = rows.map(item => ({
          id: item.id,
          udi: item.udicode,
          product_id: item.product_id,
          status: item.transaction_type === 'OUTBOUND' || item.transaction_type === 'EXCHANGE_OUT' ? 'used' : 'normal',
          statusText: (item.transaction_type === 'OUTBOUND' || item.transaction_type === 'EXCHANGE_OUT')
            ? '已出库'
            : this.calculateExpiryDays(item.third_info?.scrq, item.third_info?.sxrq, item.transaction_type),
          manufacturer: item.manufacturer,
          batchNo: item.third_info?.scph || '',
          productionDate: this.formatDate6(item.third_info?.scrq) || '',
          expiryDate: this.formatDate6(item.third_info?.sxrq) || '',
          quantity: Math.abs(item.change_quantity || item.quantity || 1),
          time: this.formatDateTime(item.time_created),
          transaction_type_text: item.transaction_type_text || this.getTransactionTypeText(item.transaction_type),
          store_remark: item.store_remark || '',
          editingRemark: false,
          tempRemark: item.store_remark || ''
        }));

        if (isLoadMore) {
          this.detailList = this.detailList.concat(list);
        } else {
          this.detailList = list;
        }
        this.noMore = list.length < this.limit;
      }).catch(() => {
        if (!isLoadMore) this.detailList = [];
        this.noMore = true;
      }).finally(() => {
        this.loadingMore = false;
      });
    },

    formatDateTime(dateTimeStr) {
      if (!dateTimeStr) return '-';
      try {
        let date;
        if (/^\d+$/.test(String(dateTimeStr))) {
          const timestamp = Number(dateTimeStr);
          date = timestamp.toString().length === 10 ? new Date(timestamp * 1000) : new Date(timestamp);
        } else {
          date = new Date(dateTimeStr);
        }
        if (isNaN(date.getTime())) return dateTimeStr;
        const year = date.getFullYear();
        const month = String(date.getMonth() + 1).padStart(2, '0');
        const day = String(date.getDate()).padStart(2, '0');
        return `${year}.${month}.${day}`;
      } catch (error) {
        return dateTimeStr;
      }
    },

    formatDate6(dateStr) {
      if (!dateStr || typeof dateStr !== 'string' || dateStr.length !== 6) {
        return dateStr || '-';
      }
      const year = '20' + dateStr.slice(0, 2);
      const month = dateStr.slice(2, 4);
      const day = dateStr.slice(4, 6);
      return `${year}.${month}.${day}`;
    },

    getTransactionTypeText(transactionType) {
      const typeMap = {
        INBOUND: '入库',
        OUTBOUND: '出库',
        EXCHANGE_IN: '换货入库',
        EXCHANGE_OUT: '换货出库',
        RETURN: '退货',
        TRANSFER_IN: '调拨入库',
        TRANSFER_OUT: '调拨出库',
        ADJUSTMENT: '库存调整',
        LOSS: '损耗',
        EXPIRED: '过期'
      };
      return typeMap[transactionType] || transactionType || '-';
    },

    calculateExpiryDays(scrq, sxrq, transactionType) {
      if (transactionType === 'OUTBOUND' || transactionType === 'EXCHANGE_OUT') {
        return '已出库';
      }
      if (!scrq || !sxrq) {
        return '在库';
      }

      try {
        const parseDate = (dateStr) => {
          if (dateStr.length !== 6) return null;
          const year = parseInt(dateStr.substring(0, 2));
          const month = parseInt(dateStr.substring(2, 4));
          const day = parseInt(dateStr.substring(4, 6));
          const fullYear = 2000 + year;
          return new Date(fullYear, month - 1, day);
        };

        const productionDate = parseDate(scrq);
        const expiryDate = parseDate(sxrq);
        if (!productionDate || !expiryDate) return '在库';

        const timeDiff = expiryDate.getTime() - productionDate.getTime();
        const daysDiff = Math.ceil(timeDiff / (1000 * 3600 * 24));
        return daysDiff > 0 ? `${daysDiff}天后过期` : '在库';
      } catch (error) {
        return '在库';
      }
    },

    onLoadMore() {
      if (this.noMore || this.loadingMore) return;
      this.page++;
      this.fetchDetailList(true);
    },

    getUdiStatusClass(status) {
      const statusMap = {
        expiring_soon: 'expiring-soon',
        normal: 'normal',
        used: 'used'
      };
      return statusMap[status] || '';
    },

    showAllFilter() {
      this.direction = null;
      this.page = 1;
      this.noMore = false;
      this.fetchDetailList();
    },

    showDirectionPicker() {
      uni.showActionSheet({
        itemList: ['全部', '入库', '出库'],
        success: (res) => {
          if (res.tapIndex === 0) {
            this.direction = null;
          } else if (res.tapIndex === 1) {
            this.direction = 'in';
          } else if (res.tapIndex === 2) {
            this.direction = 'out';
          }
          this.page = 1;
          this.noMore = false;
          this.fetchDetailList();
        }
      });
    },

    showExpireRangePicker() {
      const itemList = this.expireRangeList.map(i => i.text);
      uni.showActionSheet({
        itemList,
        success: (res) => {
          const item = this.expireRangeList[res.tapIndex];
          this.selectedExpireRangeText = item.text;
          this.selectedExpireRangeValue = item.value;
          this.page = 1;
          this.noMore = false;
          this.fetchDetailList();
        }
      });
    },

    handleUDIClick(item) {
      if (this.fromPage !== 'out') {
        return;
      }

      const productData = {
        product_name: this.productInfo.name,
        product_id: item.product_id,
        model_number: this.productInfo.model,
        model_id: this.model_id,
        current_stock: this.productInfo.stats.current_stock,
        qty: 1,
        udi: item.udi,
        price: 0
      };

      uni.setStorageSync('selected_product', productData);
      uni.navigateBack({ delta: 2 });
    },

    startEditRemark(item) {
      item.editingRemark = true;
      item.tempRemark = item.store_remark;
    },

    cancelEditRemark(item) {
      item.editingRemark = false;
      item.tempRemark = item.store_remark;
    },

    saveRemark(item) {
      const params = {
        id: item.id,
        remark: item.tempRemark.trim()
      };

      uni.showLoading({ title: '保存中...', mask: true });
      http.request('qualification/updateStoreRemark', 'POST', params).then(() => {
        uni.showToast({ title: '备注保存成功', icon: 'success' });
        this.page = 1;
        this.noMore = false;
        this.fetchDetailList();
      }).catch((err) => {
        uni.showToast({
          title: (err && err.message) || '保存失败',
          icon: 'none'
        });
      }).finally(() => {
        uni.hideLoading();
      });
    }
  }
}
</script>

<style lang="scss">
page {
  background: #F5F7F9;
}

.stock-detail-container {
  position: relative;
  min-height: 100vh;
}

.top-background {
	position: absolute;
	top: 0;
	left: 0;
	width: 100%;
	height: 572rpx;
	background: linear-gradient(180deg, #03508B 0%, #F5F7F9 100%);
	z-index: -1;
}

.content-wrapper {
  padding: 0 30rpx;
}

.card {
  background-color: #fff;
  border-radius: 20rpx;
  padding: 30rpx;
  margin-bottom: 20rpx;
}

.info-stats-container {
	display: flex;
	flex-direction: column;
	align-items: stretch;
	gap: 20rpx;
}

.info-section .info-row {
  display: flex;
  align-items: center;

  &:not(:last-child) {
    margin-bottom: 20rpx;
  }

  .info-label {
    font-size: 28rpx;
    color: #666;
    margin-right: 10rpx;
  }

  .info-value {
    font-size: 28rpx;
    color: #28282C;
  }
}

.stats-section {
  display: flex;
  width: 100%;
  padding: 30rpx 60rpx;
  justify-content: space-between;
  align-items: center;
  border-radius: 20rpx;
  background: #F8F9FC;
  box-sizing: border-box;
}

.stats-section .stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.stats-section .stat-item .stat-value {
  font-size: 40rpx;
  font-weight: 600;
  color: #0F4058;
}

.stats-section .stat-item .stat-label {
  font-size: 26rpx;
  color: #666;
  margin-top: 10rpx;
}

.filters-wrapper {
  display: flex;
  align-items: center;
  gap: 20rpx;
  margin-bottom: 20rpx;

  .filter-item {
    display: flex;
    padding: 15rpx 30rpx;
    justify-content: space-between;
    align-items: center;
    flex: 1 0 0;
    border-radius: 10rpx;
    background: #FFF;
    font-size: 28rpx;
    color: #666666;
  }

  .filter-arrow {
    width: 21rpx;
    height: 11rpx;
  }
}

.select-product-wrapper {
  margin-top: 20rpx;
  padding: 20rpx 30rpx;
  background: #FFF;
  border-radius: 20rpx;
  box-shadow: 0 2rpx 8rpx rgba(0, 0, 0, 0.1);

  .select-product-btn {
    background-color: #03508B;
    color: #FFF;
    font-size: 32rpx;
    font-weight: 600;
    padding: 15rpx 30rpx;
    border-radius: 10rpx;
    line-height: 1;
  }
}

.udi-scroll {
  flex: 1;
  min-height: 0;
}

.udi-card {
  border: 2rpx solid transparent;

  &.expiring-soon {
    border: 2rpx solid #FF2E32;
    background: #FBF0F0;
    .dot {
    	background-color: #FF2E32;
    }
  }

  &.used {
    background-color: #F1F1F1;
    border: 2rpx solid #999;
    .udi-text,
    .udi-info-label,
    .udi-info-value,
    .udi-status {
      font-size: 16rpx;
      color: #999;
    }
    .dot {
      width: 12rpx;
      height: 12rpx;
      flex-shrink: 0;
      border-radius: 50%;
      background-color: #03508B;
      opacity: 0.2;
      margin-right: 10rpx;
    }
  }

  .udi-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding-bottom: 20rpx;
    margin-bottom: 20rpx;
    border-bottom: 1rpx solid #f0f0f0;

    .udi-text {
      font-size: 22rpx;
      font-weight: 600;
      color: #28282C;
      word-break: break-all;
      max-width: 60vw;
      overflow: hidden;
      text-overflow: ellipsis;
      display: inline-block;
      vertical-align: middle;
      text-align: left;
    }

    .udi-status {
      font-size: 26rpx;
      font-weight: 600;
      text-align: right;
      margin-left: 20rpx;
      &.expiring-soon {
        color: #FF2E32;
      }
      &.normal {
        color: #03508B;
      }
      &.used {
        color: #999;
      }
    }
  }

  .udi-body {
    display: flex;
  }

  .udi-info-col {
    flex: 1;

    &:first-child {
      margin-right: 20rpx;
    }
  }

  .udi-info-row {
    display: flex;
    align-items: center;

    &:not(:last-child) {
      margin-bottom: 20rpx;
    }

    .dot {
      width: 12rpx;
      height: 12rpx;
      flex-shrink: 0;
      border-radius: 50%;
      background-color: #03508B;
      opacity: 0.2;
      margin-right: 10rpx;
    }

    .udi-info-label {
      font-size: 26rpx;
      color: #666;
    }

    .udi-info-value {
      font-size: 26rpx;
      color: #28282C;
      margin-left: 10rpx;
    }
  }
}

.loadmore-text {
	width: 100%;
	text-align: center;
	color: #999;
	font-size: 28rpx;
	margin: 20rpx 0;
}

// 备注区域样式
.remark-section {
  margin-top: 30rpx;
  padding-top: 20rpx;
  border-top: 1rpx solid #f0f0f0;
}

.remark-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 15rpx;
}

.remark-label {
  font-size: 26rpx;
  color: #666;
  font-weight: 500;
}

.remark-buttons {
  display: flex;
  align-items: center;
}

.edit-btn {
  padding: 8rpx 20rpx;
  background: #03508B;
  border-radius: 8rpx;
}

.edit-btn-text {
  font-size: 24rpx;
  color: #fff;
}

.action-buttons {
  display: flex;
  gap: 15rpx;
}

.cancel-btn, .confirm-btn {
  padding: 8rpx 20rpx;
  border-radius: 8rpx;
}

.cancel-btn {
  background: #f5f5f5;
}

.cancel-btn-text {
  font-size: 24rpx;
  color: #666;
}

.confirm-btn {
  background: #03508B;
}

.confirm-btn-text {
  font-size: 24rpx;
  color: #fff;
}

.remark-textarea {
  width: 100%;
  min-height: 80rpx;
  padding: 15rpx;
  font-size: 26rpx;
  color: #28282c;
  background: #f8f9fc;
  border: 1rpx solid #e5e5e5;
  border-radius: 8rpx;
  box-sizing: border-box;
  line-height: 1.4;
  
  &.editing {
    background: #fff;
    border-color: #03508B;
  }
  
  &[disabled] {
    color: #999;
    background: #f8f9fc;
  }
}

.textarea-placeholder {
  color: #ccc;
  font-size: 26rpx;
}
</style> 
