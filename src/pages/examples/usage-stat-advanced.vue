<template>
  <view class="stat-container">
    <image class="bg-image" src="/static/store/stat_bg.png" mode="widthFix"></image>
    <navigator title-prop="使用统计" bg-color="transparent" :black-back="true" title-color="#28282C"></navigator>

    <view class="content-wrapper" :style="{ paddingTop: custom_bar + 'px' }">
      <!-- 头部信息 -->
      <view class="header-section">
        <text class="hospital-name">{{ user.store_info.store_name }}</text>
        <view class="usage-stats">
          <text class="usage-value">{{ total_outbound }}</text>
          <text class="usage-label">使用</text>
        </view>
      </view>

      <!-- 筛选区域 -->
      <view class="filters-container">
        <!-- 日期筛选 -->
        <view class="date-filter-wrapper">
          <view :class="['filter-item', startYear && startMonth && startDay ? 'selected' : '']" @click="showStartPicker = true">
            <view>{{ startYear && startMonth && startDay ? `${startYear}.${startMonth}.${startDay}` : '开始日期' }}</view>
            <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix"></image>
          </view>
          <text class="date-separator">-</text>
          <view :class="['filter-item', endYear && endMonth && endDay ? 'selected' : '']" @click="showEndPicker = true">
            <view>{{ endYear && endMonth && endDay ? `${endYear}.${endMonth}.${endDay}` : '结束日期' }}</view>
            <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix"></image>
          </view>
        </view>
        <u-picker
          v-if="showStartPicker"
          :show="showStartPicker"
          :columns="[yearOptions, monthOptions, dayOptions]"
          :defaultIndex="[yearOptions.indexOf(startYear+''), monthOptions.indexOf(startMonth), dayOptions.indexOf(startDay)]"
          @confirm="onStartConfirm"
          @cancel="showStartPicker = false"
        />
        <u-picker
          v-if="showEndPicker"
          :show="showEndPicker"
          :columns="[yearOptions, monthOptions, dayOptions]"
          :defaultIndex="[yearOptions.indexOf(endYear+''), monthOptions.indexOf(endMonth), dayOptions.indexOf(endDay)]"
          @confirm="onEndConfirm"
          @cancel="showEndPicker = false"
        />
        <!-- 分类筛选 -->
        <view class="filters-wrapper">
          <view :class="['filter-item', selectedCategoryId ? 'selected' : '']" @click="onSelectCategory">
            <view>{{ selectedCategoryName || '分类' }}</view>
            <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix"></image>
          </view>
          <view :class="['filter-item', selectedProductId ? 'selected' : '']" @click="onSelectProduct">
            <view>{{ selectedProductName || '产品' }}</view>
            <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix"></image>
          </view>
          <view :class="['filter-item', selectedModelId ? 'selected' : '']" @click="onSelectModel">
            <view>{{ selectedModelName || '型号' }}</view>
            <image src="/static/arrow_down.png" class="filter-arrow" mode="widthFix"></image>
          </view>
        </view>
      </view>


      <!-- 统计表格 -->
      <scroll-view class="product-scroll" scroll-y scroll-x>
        <view v-if="groupedStatList.length > 0" class="product-table">
          <!-- 表头 -->
          <view class="table-header">
            <text class="col-item col-name">产品名</text>
            <text class="col-item col-model">型号</text>
            <text class="col-item col-in-qty">领用退库</text>
            <text class="col-item col-out-qty">领用出库</text>
            <text class="col-item col-usage-qty">使用数量</text>
          </view>
          <!-- 表格内容 - 按分组显示 -->
          <view v-for="group in groupedStatList" :key="group.name" class="stat-group">
            <!-- 分组头部 -->
            <view class="table-row group-header" @click="toggleGroup(group.name)">
              <text class="col-item col-name">{{ group.name }}</text>
              <text class="col-item col-model">{{ group.firstModel }}</text>
              <text class="col-item col-in-qty">-</text>
              <text class="col-item col-out-qty">-</text>
              <view class="col-item col-usage-qty">
                <image 
                  class="expand-icon" 
                  :src="isGroupExpanded(group.name) ? '/static/arrow_down.png' : '/static/arrow_right.png'"
                ></image>
              </view>
            </view>
            <!-- 分组内容 -->
            <view v-if="isGroupExpanded(group.name)" class="group-content">
              <view class="table-row" v-for="(item, index) in group.items" :key="item.model_id">
                <text class="col-item col-name">{{ item.product_name }}</text>
                <text class="col-item col-model link-text" @click="goToDetail(item)">{{ item.model_number }}</text>
                <text class="col-item col-in-qty">{{ item.total_out }}</text>
                <text class="col-item col-out-qty">{{ item.total_in }}</text>
                <text class="col-item col-usage-qty">{{ item.usage_quantity }}</text>
              </view>
            </view>
          </view>
        </view>
        <!-- 空状态 -->
        <view v-if="groupedStatList.length === 0" class="empty-product-view full-height">
          <image src="/static/store/empty_box.png" class="empty-icon" mode="widthFix" />
          <text class="empty-text">暂无统计信息</text>
        </view>
      </scroll-view>

    </view>

    <!-- 月份选择弹窗 -->
    <u-picker
      v-if="showStartPicker"
      :show="showStartPicker"
      :columns="[yearOptions, monthOptions, dayOptions]"
      :defaultIndex="[yearOptions.indexOf(startYear+''), monthOptions.indexOf(startMonth), dayOptions.indexOf(startDay)]"
      @confirm="onStartConfirm"
      @cancel="showStartPicker = false"
    />
    <u-picker
      v-if="showEndPicker"
      :show="showEndPicker"
      :columns="[yearOptions, monthOptions, dayOptions]"
      :defaultIndex="[yearOptions.indexOf(endYear+''), monthOptions.indexOf(endMonth), dayOptions.indexOf(endDay)]"
      @confirm="onEndConfirm"
      @cancel="showEndPicker = false"
    />
    <!-- 分类三级筛选弹窗 -->
    <u-picker
      v-if="showCategoryPicker"
      :show="showCategoryPicker"
      :columns="categoryColumns"
      keyName="label"
      :defaultIndex="categoryPickerIndex"
      @confirm="onCategoryConfirm"
      @cancel="showCategoryPicker = false"
      @change="onCategoryPickerChange"
    />
    <u-picker
      v-if="showProductPicker"
      :show="showProductPicker"
      :columns="[productOptions]"
      keyName="label"
      @confirm="onProductConfirm"
      @cancel="showProductPicker = false"
    />
    <u-picker
      v-if="showModelPicker"
      :show="showModelPicker"
      :columns="[modelOptions]"
      keyName="label"
      @confirm="onModelConfirm"
      @cancel="showModelPicker = false"
    />
  </view>
</template>

<script>
import Navigator from '@/components/Navigator/Navigator.vue';
import u_storage from '@/src/core/storage/ui-metrics.js';
import http from '@/src/core/request/index.js';
import common from '@/src/core/auth/session.js';
export default {
  components: {
    Navigator
  },
  data() {
    const now = new Date();
    const thisYear = now.getFullYear();
    const thisMonth = (now.getMonth() + 1).toString().padStart(2, '0');
    const thisDay = now.getDate().toString().padStart(2, '0');
    return {
      custom_bar: u_storage.get_custombar(),
      statList: [],
      expandedGroups: [], // 记录展开的产品组
      total_outbound: 0,
      user: {
        store_info: {
          store_name: ''
        }
      },
      // 日期筛选
      startYear: thisYear,
      startMonth: thisMonth,
      startDay: thisDay,
      endYear: thisYear,
      endMonth: thisMonth,
      endDay: thisDay,
      showStartPicker: false,
      showEndPicker: false,
      yearOptions: Array.from({length: 5}, (_, i) => (thisYear - 4 + i) + ''),
      monthOptions: Array.from({length: 12}, (_, i) => (i+1).toString().padStart(2, '0')),
      dayOptions: Array.from({length: 31}, (_, i) => (i+1).toString().padStart(2, '0')),
      // 分类三级联动
      categoryList: [],
      categoryColumns: [[], [], []],
      categoryPickerIndex: [0, 0, 0],
      selectedCategoryObj: null,
      selectedCategoryId: '',
      selectedCategoryName: '',
      productOptions: [],
      productMap: [],
      selectedProductId: '',
      selectedProductName: '',
      modelOptions: [],
      modelMap: [],
      selectedModelId: '',
      selectedModelName: '',
      showCategoryPicker: false,
      showProductPicker: false,
      showModelPicker: false,
      // 分页
      page: 1,
      limit: 1000,
      total: 0,
      store_id: '',
      uid: '',
      token: '',
      selectedModelIsAll: false // 新增：标记是否选择了"全部"
    }
  },
  computed: {
    startDate() {
      return `${this.startYear}-${this.startMonth}-${this.startDay}`;
    },
    endDate() {
      return `${this.endYear}-${this.endMonth}-${this.endDay}`;
    },
    groupedStatList() {
      const groups = {};
      this.statList.forEach(item => {
        const groupKey = item.product_name; // 使用产品名作为分组key
        if (!groups[groupKey]) {
          groups[groupKey] = {
            name: groupKey,
            items: [],
            firstModel: ''
          };
        }
        groups[groupKey].items.push(item);
      });
      
      // 为每个分组设置第一个型号
      Object.values(groups).forEach(group => {
        if (group.items.length > 0) {
          group.firstModel = group.items[0].model_number;
        }
      });
      
      return Object.values(groups);
    }
  },
  onLoad() {
    const user = common.getUser() || {};
    this.user = user;
    this.store_id = user.store_id || (user.store_info && user.store_info.id) || '';
    this.uid = user.id || user.uid || '';
    this.token = user.token || '';
    if (!this.store_id) {
      uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' });
      return;
    }
    this.fetchCategories();
    this.fetchStatList();
  },
  methods: {
    onStartConfirm(e) {
      const [year, month, day] = e.value;
      this.startYear = Number(year);
      this.startMonth = month;
      this.startDay = day;
      this.showStartPicker = false;
      this.page = 1;
      this.fetchStatList();
    },
    onEndConfirm(e) {
      const [year, month, day] = e.value;
      this.endYear = Number(year);
      this.endMonth = month;
      this.endDay = day;
      this.showEndPicker = false;
      this.page = 1;
      this.fetchStatList();
    },
    // 分类三级联动
    fetchCategories() {
      http.request('product/getCategories', 'GET', {}).then((res) => {
        this.categoryList = Array.isArray(res.data) ? res.data : [];
        this.initCategoryColumns();
      }).catch(() => {
        this.categoryList = [];
        this.categoryColumns = [[], [], []];
      });
    },
    initCategoryColumns() {
      const col1 = this.categoryList.map(i => ({ label: i.name, id: i.id, raw: i }));
      let col2 = [];
      let col3 = [];
      if (col1.length > 0) {
        const c1 = this.categoryList[0];
        if (c1.children && c1.children.length) {
          col2 = c1.children.map(i => ({ label: i.name, id: i.id, raw: i }));
          // 在第二列最前面插入"全部"，raw 指向第一列的数据
          col2.unshift({ label: '全部', id: 0, raw: c1 });
          const c2 = c1.children[0];
          if (c2.children && c2.children.length) {
            col3 = c2.children.map(i => ({ label: i.name, id: i.id, raw: i }));
            // 在第三列最前面插入"全部"，raw 指向第二列的数据
            col3.unshift({ label: '全部', id: 0, raw: c2 });
          } else {
            col3 = [{ label: '全部', id: 0, raw: c2 }, { label: '暂无', id: -1 }];
          }
        } else {
          col2 = [{ label: '全部', id: 0, raw: c1 }, { label: '暂无', id: -1 }];
          col3 = [{ label: '全部', id: 0, raw: null }, { label: '暂无', id: -1 }];
        }
      }
      this.categoryColumns = [col1, col2, col3];
      this.categoryPickerIndex = [0, 0, 0];
    },
    onSelectCategory() {
      this.updateCategoryPickerIndex();
      this.showCategoryPicker = true;
    },
    updateCategoryPickerIndex() {
      // 根据当前选中的分类ID，找到对应的索引位置
      if (!this.selectedCategoryId) {
        this.categoryPickerIndex = [0, 0, 0];
        return;
      }
      
      // 遍历三级分类找到对应的索引
      for (let i = 0; i < this.categoryList.length; i++) {
        const c1 = this.categoryList[i];
        
        // 检查是否选中的是第一级
        if (c1.id === this.selectedCategoryId) {
          this.categoryPickerIndex = [i, 0, 0]; // 第二列选择"全部"
          return;
        }
        
        if (c1.children && c1.children.length) {
          for (let j = 0; j < c1.children.length; j++) {
            const c2 = c1.children[j];
            
            // 检查是否选中的是第二级
            if (c2.id === this.selectedCategoryId) {
              this.categoryPickerIndex = [i, j + 1, 0]; // +1 因为第二列有"全部"选项
              return;
            }
            
            if (c2.children && c2.children.length) {
              for (let k = 0; k < c2.children.length; k++) {
                const c3 = c2.children[k];
                
                // 检查是否选中的是第三级
                if (c3.id === this.selectedCategoryId) {
                  this.categoryPickerIndex = [i, j + 1, k + 1]; // +1 因为第三列有"全部"选项
                  return;
                }
              }
            }
          }
        }
      }
      
      // 如果没找到，重置为默认值
      this.categoryPickerIndex = [0, 0, 0];
    },
    getCategoryLevel(categoryId) {
      // 遍历三级分类，判断选中的分类属于哪一级
      for (let i = 0; i < this.categoryList.length; i++) {
        const c1 = this.categoryList[i];
        
        // 检查是否是第一级分类
        if (c1.id === categoryId) {
          return 1;
        }
        
        if (c1.children && c1.children.length) {
          for (let j = 0; j < c1.children.length; j++) {
            const c2 = c1.children[j];
            
            // 检查是否是第二级分类
            if (c2.id === categoryId) {
              return 2;
            }
            
            if (c2.children && c2.children.length) {
              for (let k = 0; k < c2.children.length; k++) {
                const c3 = c2.children[k];
                
                // 检查是否是第三级分类
                if (c3.id === categoryId) {
                  return 3;
                }
              }
            }
          }
        }
      }
      
      // 如果没找到，返回默认值
      return 0;
    },
    onCategoryPickerChange(e) {
      const { columnIndex, index } = e;
      let col1Idx = this.categoryPickerIndex[0];
      let col2Idx = this.categoryPickerIndex[1];
      if (columnIndex === 0) {
        col1Idx = index;
        const c1 = this.categoryList[col1Idx];
        let col2 = [];
        let col3 = [];
        if (c1.children && c1.children.length) {
          col2 = c1.children.map(i => ({ label: i.name, id: i.id, raw: i }));
          // 在第二列最前面插入"全部"，raw 指向第一列的数据
          col2.unshift({ label: '全部', id: 0, raw: c1 });
          const c2 = c1.children[0];
          if (c2.children && c2.children.length) {
            col3 = c2.children.map(i => ({ label: i.name, id: i.id, raw: i }));
            col3.unshift({ label: '全部', id: 0, raw: c2 });
          } else {
            col3 = [{ label: '全部', id: 0, raw: c2 }, { label: '暂无', id: -1 }];
          }
        } else {
          col2 = [{ label: '全部', id: 0, raw: c1 }, { label: '暂无', id: -1 }];
          col3 = [{ label: '全部', id: 0, raw: null }, { label: '暂无', id: -1 }];
        }
        this.categoryColumns[1] = col2;
        this.categoryColumns[2] = col3;
        this.categoryPickerIndex = [col1Idx, 0, 0];
      } else if (columnIndex === 1) {
        col2Idx = index;
        const c1 = this.categoryList[col1Idx];
        // 处理第二列选择"全部"的情况
        if (col2Idx === 0) {
          // 选择了第二列的"全部"，第三列只显示"全部"
          let col3 = [{ label: '全部', id: 0, raw: c1 }];
          this.categoryColumns[2] = col3;
          this.categoryPickerIndex = [col1Idx, col2Idx, 0];
        } else {
          // 选择了具体的第二列项目
          const c2 = c1.children && c1.children.length ? c1.children[col2Idx - 1] : null; // -1 因为插入了"全部"
          let col3 = [];
          if (c2 && c2.children && c2.children.length) {
            col3 = c2.children.map(i => ({ label: i.name, id: i.id, raw: i }));
            col3.unshift({ label: '全部', id: 0, raw: c2 });
          } else {
            col3 = [{ label: '全部', id: 0, raw: c2 }, { label: '暂无', id: -1 }];
          }
          this.categoryColumns[2] = col3;
          this.categoryPickerIndex = [col1Idx, col2Idx, 0];
        }
      }
    },
    onCategoryConfirm(e) {
      const c1 = e.value[0];
      const c2 = e.value[1];
      const c3 = e.value[2];
      
      // 检查第二列是否选择"全部"
      if (c2 && c2.id === 0) {
        // 第二列选择"全部"，显示第一列的内容
        this.selectedCategoryName = c1.label;
        this.selectedCategoryId = c1.id;
        this.selectedCategoryObj = c1.raw;
        this.selectedProductId = '';
        this.selectedProductName = '';
        this.productOptions = [];
        this.productMap = [];
        this.selectedModelId = '';
        this.selectedModelName = '';
        this.modelOptions = [];
        this.modelMap = [];
        this.selectedModelIsAll = true;
        this.categoryPickerIndex = Array.isArray(e.index) ? e.index : [0, 0, 0];
        this.showCategoryPicker = false;
        this.fetchStatList();
        this.fetchProductsByCategory();
        return;
      }
      
      // 检查第三列是否选择"全部"
      if (c3 && c3.id === 0) {
        // 第三列选择"全部"，使用第二列的名称和id
        this.selectedCategoryName = c2.label;
        this.selectedCategoryId = c2.id;
        this.selectedCategoryObj = c2.raw;
        this.selectedProductId = '';
        this.selectedProductName = '';
        this.productOptions = [];
        this.productMap = [];
        this.selectedModelId = '';
        this.selectedModelName = '';
        this.modelOptions = [];
        this.modelMap = [];
        this.selectedModelIsAll = true;
        this.categoryPickerIndex = Array.isArray(e.index) ? e.index : [0, 0, 0];
        this.showCategoryPicker = false;
        this.fetchStatList();
        this.fetchProductsByCategory();
        return;
      }
      
      // 处理"暂无"情况
      if (c3 && c3.id === -1) {
        this.selectedCategoryId = '';
        this.selectedCategoryName = '';
        this.selectedCategoryObj = null;
        this.selectedProductId = '';
        this.selectedProductName = '';
        this.productOptions = [];
        this.productMap = [];
        this.selectedModelId = '';
        this.selectedModelName = '';
        this.modelOptions = [];
        this.modelMap = [];
        this.selectedModelIsAll = false;
        this.categoryPickerIndex = [0, 0, 0];
        this.showCategoryPicker = false;
        this.fetchStatList();
        return;
      }
      
      // 选择具体的第三列项目
      this.selectedCategoryName = c3.label;
      this.selectedCategoryId = c3.id;
      this.selectedCategoryObj = c3.raw;
      this.categoryPickerIndex = Array.isArray(e.index) ? e.index : [0, 0, 0];
      // 重置产品、型号
      this.selectedProductId = '';
      this.selectedProductName = '';
      this.productOptions = [];
      this.productMap = [];
      this.selectedModelId = '';
      this.selectedModelName = '';
      this.modelOptions = [];
      this.modelMap = [];
      this.selectedModelIsAll = false;
      this.fetchProductsByCategory();
      this.fetchStatList();
      this.showCategoryPicker = false;
    },
    fetchProductsByCategory() {
      if (!this.selectedCategoryId) return;
      http.request('product/getProductsByCategoryId', 'GET', {
        category_id: this.selectedCategoryId,
        store_id: this.store_id,
        page: 1,
        limit: 1000
      }).then((res) => {
        if (Array.isArray(res.data)) {
          this.productMap = res.data;
          this.productOptions = res.data.map(p => ({ label: p.name, id: p.id, raw: p }));
          return;
        }
        this.productMap = [];
        this.productOptions = [];
      }).catch(() => {
        this.productMap = [];
        this.productOptions = [];
      });
    },
    onSelectProduct() {
      if (!this.selectedCategoryId) {
        uni.showToast({ title: '请先选择分类', icon: 'none' });
        return;
      }
      if (!this.productOptions.length) {
        uni.showToast({ title: '暂无产品', icon: 'none' });
        return;
      }
      this.showProductPicker = true;
    },
    onProductConfirm(e) {
      const idx = e.indexs[0];
      const prod = this.productOptions[idx];
      this.selectedProductId = prod.id;
      this.selectedProductName = prod.label;
      // 重置型号
      this.selectedModelId = '';
      this.selectedModelName = '';
      this.modelOptions = [];
      this.modelMap = [];
      this.fetchModelsByProduct();
      this.fetchStatList();
      this.showProductPicker = false;
    },
    fetchModelsByProduct() {
      if (!this.selectedProductId) return;
      http.request('product/getModelsByProductId', 'GET', {
        product_id: this.selectedProductId,
        page: 1,
        limit: 1000
      }).then((res) => {
        if (Array.isArray(res.data)) {
          this.modelMap = res.data;
          this.modelOptions = res.data.map(m => ({ label: m.model_number, id: m.id, raw: m }));
          return;
        }
        this.modelMap = [];
        this.modelOptions = [];
      }).catch(() => {
        this.modelMap = [];
        this.modelOptions = [];
      });
    },
    onSelectModel() {
      if (!this.selectedProductId) {
        uni.showToast({ title: '请先选择产品', icon: 'none' });
        return;
      }
      if (!this.modelOptions.length) {
        uni.showToast({ title: '暂无型号', icon: 'none' });
        return;
      }
      this.showModelPicker = true;
    },
    onModelConfirm(e) {
      const idx = e.indexs[0];
      const model = this.modelOptions[idx];
      this.selectedModelId = model.id;
      this.selectedModelName = model.label;
      this.fetchStatList();
      this.showModelPicker = false;
    },
    // 获取统计数据
    fetchStatList() {
      // 根据选中的分类层级设置 level 参数
      let level = 0; // 默认值
      
      if (this.selectedCategoryId) {
        // 检查选中的分类属于哪一级
        let categoryLevel = this.getCategoryLevel(this.selectedCategoryId);
        level = categoryLevel;
      }
      
      const params = {
        store_id: this.store_id,
        page: this.page,
        limit: this.limit,
        start_date: this.startDate,
        end_date: this.endDate,
        category_id: this.selectedCategoryId,
        product_id: this.selectedProductId,
        model_id: this.selectedModelId,
        level: level
      };
      if (this.uid) {
        params.uid = this.uid;
      }
      if (this.token) {
        params.token = this.token;
      }
      http.request('stock/getUsageStats', 'GET', params).then((res) => {
        const data = res.data || {};
        this.statList = Array.isArray(data.list) ? data.list : [];
        this.total_outbound = data.total_outbound || 0;
      }).catch(() => {
        this.statList = [];
        this.total_outbound = 0;
      });
    },
    formatDate(date) {
      if (!date) return '';
      // 支持yyyy-MM-dd或yyyy/MM/dd
      const d = typeof date === 'string' ? date.replace(/\//g, '-') : date;
      const arr = d.split('-');
      if (arr.length < 3) return d;
      return `${arr[0]}.${arr[1]}.${arr[2]}`;
    },
    goToDetail(item) {
      uni.navigateTo({
        url: `/src/pages/examples/detail-with-actions?store_id=${this.store_id}` +
          `&model_id=${item.model_id || item.id}` +
          `&category=${encodeURIComponent(this.selectedCategoryName || '')}` +
          `&name=${encodeURIComponent(item.product_name || '')}` +
          `&model=${encodeURIComponent(item.model_number || '')}`
      });
    },
    toggleGroup(groupName) {
      const index = this.expandedGroups.indexOf(groupName);
      if (index > -1) {
        // 已展开，收起
        this.expandedGroups.splice(index, 1);
      } else {
        // 未展开，展开
        this.expandedGroups.push(groupName);
      }
    },
    isGroupExpanded(groupName) {
      return this.expandedGroups.includes(groupName);
    }
  }
}
</script>

<style lang="scss" scoped>
.stat-container {
  position: relative;
  min-height: 100vh;
  background: #F5F7F9;
}

.bg-image {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  z-index: 0;
}

.content-wrapper {
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
}

.header-section {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  padding: 20rpx 30rpx 40rpx;
  color: #28282C;

  .hospital-name {
    font-size: 34rpx;
    font-weight: 600;
    color: #0f4058;
  }

  .usage-stats {
    display: flex;
    flex-direction: column;
    align-items: center;

    .usage-value {
      font-size: 48rpx;
      font-weight: 600;
      color: #0f4058;
      line-height: 48rpx;
    }

    .usage-label {
      font-size: 24rpx;
      margin-top: 10rpx;
      font-weight: 400;
      color: #28282c;
    }
  }
}

.filters-container {
  padding: 0 30rpx;
}

.date-filter-wrapper {
  display: flex;
  align-items: center;
  gap: 10rpx;
  margin-bottom: 20rpx;
}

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

.date-separator {
  font-size: 28rpx;
  color: #666666;
}

.product-scroll {
  margin-top: 30rpx;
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
  overflow: hidden;
}

.table-header {
  display: flex;
  background: #E3EBF5;
  width: 1050rpx;
  box-sizing: border-box;

  .col-item {
    padding: 20rpx 0;
    color: #0f4058;
    font-size: 28rpx;
  }
}

.table-row {
  display: flex;
  border-bottom: 1rpx solid #f0f0f0;
  width: 1050rpx;
  box-sizing: border-box;

  .col-item {
    padding: 20rpx 0;
    color: #333;
    font-size: 26rpx;
  }
}

.table-row:last-child {
  border-bottom: none;
}

.col-item {
  text-align: center;
  position: relative;
}

.table-header .col-item:not(:first-child)::before,
.table-row .col-item:not(:first-child)::before {
  content: '';
  position: absolute;
  left: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 1rpx;
  height: 40rpx;
}

.table-header .col-item:not(:first-child)::before {
  background-color: #D2E0F1;
}

.table-row .col-item:not(:first-child)::before {
  background-color: #F0F0F0;
}

.col-name {
  width: 250rpx;
  text-align: center;
}

.col-model {
  width: 200rpx;
  text-align: center;
}

.col-in-qty,
.col-out-qty,
.col-usage-qty {
  width: 200rpx;
}

.group-header {
  background: #F8F9FA;
  cursor: pointer;
  font-weight: 600;
  position: relative;
  border-bottom: 1rpx solid #E3EBF5;
}

.group-header:hover {
  background: #E9ECEF;
}

.group-header .col-item {
  color: #0f4058;
  font-weight: 600;
}

.group-content {
  background: #fff;
}

.group-content .table-row {
  padding-left: 0;
  background: #FAFAFA;
  border-bottom: 1rpx solid #f0f0f0;
}

.group-content .table-row:last-child {
  border-bottom: none;
}

.expand-icon {
  width: 24rpx;
  height: 24rpx;
  transition: transform 0.3s ease;
}

.stat-group {
  border-bottom: 2rpx solid #E3EBF5;
  margin-bottom: 0;
}

.stat-group:last-child {
  border-bottom: none;
}

.link-text {
  color: #0f4058;
  text-decoration: underline;
}

.empty-state {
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
  align-self: stretch;
  color: #28282c;
  text-align: center;
  font-size: 30rpx;
}

.filter-item > view {
  max-width: 140rpx;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  display: block;
}
.filter-item.selected {
  font-size: 20rpx !important;
}

.filters-wrapper {
  display: flex;
  align-items: center;
  gap: 10rpx;
  margin-top: 20rpx;
  background-color: #F5F7F9;
}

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
  font-style: normal;
  font-weight: 400;
  line-height: normal;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  text-align: center;
}

.filter-item.selected {
  font-size: 20rpx !important;
}

.filter-arrow {
  width: 21rpx;
  height: 11rpx;
}

.filter-item > view {
  max-width: 140rpx;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  display: block;
}

.table-header .col-model,
.table-row .col-model {
  color: #0f4058;
}

.date-filter-wrapper .filter-item > view {
  font-size: 28rpx;
}

.empty-product-view {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding-top: 100rpx;
}

.empty-text {
  text-align: center;
  color: #999;
  font-size: 28rpx;
  margin: 40rpx 0;
  padding: 20rpx 0;
}
</style> 
