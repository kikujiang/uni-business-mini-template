<template>
  <view class="stock-query-container">
    <view class="content-wrapper">
      <!-- 头部信息 -->
      <view class="header-section">
        <text class="hospital-name">{{ user.store_info.store_name || '当前组织' }}</text>
        <view class="stock-stats">
          <text class="stock-value">{{ totalStock }}</text>
          <text class="stock-label">总计</text>
        </view>
      </view>

      <!-- 日期筛选区域 -->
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

      <!-- 近效期提醒 -->
      <view v-if="hasUnderstockItems" class="understock-warning">
        <view class="warning-icon">!</view>
        <text class="warning-text">预警提醒，请尽快处理</text>
      </view>

      <!-- 搜索框 -->
      <!-- <view class="search-wrapper"> -->
        <view class="search-bar">
          <image class="search-icon" src="/static/store/search_icon.png" mode="aspectFit"></image>
          <input class="search-input" placeholder="请输入名称搜索" v-model="keyword" @input="onSearch" />
        </view>
      <!-- </view> -->

      <!-- 筛选栏 -->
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

      <!-- 库存表格 -->
      <scroll-view class="product-scroll" scroll-y scroll-x>
        <view v-if="groupedStockList.length > 0" class="product-table">
          <!-- 表头 -->
          <view class="table-header">
            <text class="col-item col-name">产品名</text>
            <text class="col-item col-model">型号</text>
            <text class="col-item col-stock">当前数量</text>
            <text class="col-item col-usage">累计数量</text>
            <text class="col-item col-spec">规格</text>
            <text class="col-item col-expand"></text>
          </view>
          <!-- 表格内容 - 按分组显示 -->
          <view v-for="group in groupedStockList" :key="group.name" class="stock-group">
            <!-- 分组头部 -->
            <view class="table-row group-header" @click="toggleGroup(group.name)">
              <text class="col-item col-name">{{ group.name }}</text>
              <text class="col-item col-model">-</text>
              <text class="col-item col-stock">{{ group.items.reduce((sum, item) => sum + (Number(item.current_stock) || 0), 0) }}</text>
              <text class="col-item col-usage">{{ group.items.reduce((sum, item) => sum + (Number(item.usage_quantity) || 0), 0) }}</text>
              <text class="col-item col-spec">-</text>
              <view class="col-item col-expand">
                <image 
                  class="expand-icon" 
                  :src="isGroupExpanded(group.name) ? '/static/arrow_down.png' : '/static/arrow_right.png'"
                ></image>
              </view>
            </view>
            <!-- 分组内容 -->
            <view v-if="isGroupExpanded(group.name)" class="group-content">
              <view class="table-row" v-for="(item, index) in group.items" :key="index" @click="goToDetail(item)">
                <text class="col-item col-name">{{ item.product_name }}</text>
                <view class="col-item col-model">
                  <text class="link-text">{{ item.model_number }}</text>
                  <view v-if="item.is_understock === 1" class="warning-icon">!</view>
                </view>
                <text class="col-item col-stock">{{ item.current_stock || 0 }}</text>
                <text class="col-item col-usage">{{ item.usage_quantity || 0 }}</text>
                <text class="col-item col-spec">{{ item.specifications || '-' }}</text>
                <text class="col-item col-expand"></text>
              </view>
            </view>
          </view>
        </view>
        <!-- 空状态 -->
        <view v-if="groupedStockList.length === 0" class="empty-product-view full-height">
          <image src="/static/store/empty_box.png" class="empty-icon" mode="widthFix" />
          <text class="empty-text">暂无列表数据</text>
        </view>
      </scroll-view>
    </view>

    <!-- 日期选择弹窗 -->
    <u-picker
      v-if="showStartPicker"
      :show="showStartPicker"
      :columns="[yearOptions, monthOptions, dayOptions]"
      :defaultIndex="[startYear ? yearOptions.indexOf(startYear+'') : 0, startMonth ? monthOptions.indexOf(startMonth) : 0, startDay ? dayOptions.indexOf(startDay) : 0]"
      @confirm="onStartConfirm"
      @cancel="showStartPicker = false"
    />
    <u-picker
      v-if="showEndPicker"
      :show="showEndPicker"
      :columns="[yearOptions, monthOptions, dayOptions]"
      :defaultIndex="[endYear ? yearOptions.indexOf(endYear+'') : 0, endMonth ? monthOptions.indexOf(endMonth) : 0, endDay ? dayOptions.indexOf(endDay) : 0]"
      @confirm="onEndConfirm"
      @cancel="showEndPicker = false"
    />

    <!-- 所有u-picker弹窗统一放在页面最底部，避免影响表格布局 -->
    <u-picker
      v-if="showCategoryPicker"
      :show="showCategoryPicker"
      :columns="categoryColumns"
      keyName="label"
      :defaultIndex="categoryPickerIndex"
      @change="onCategoryPickerChange"
      @confirm="onCategoryConfirm"
      @cancel="showCategoryPicker = false"
      title="选择分类"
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
import http from '@/src/core/request/index.js'
import uCommon from '@/src/core/auth/session.js'

export default {
  data() {
    const now = new Date();
    const thisYear = now.getFullYear();
    const thisMonth = (now.getMonth() + 1).toString().padStart(2, '0');
    const thisDay = now.getDate().toString().padStart(2, '0');
    
    return {
      keyword: '',
      stockList: [],
      expandedGroups: [], // 记录展开的产品组
      total_outbound: 0, // 添加总使用数量
      // 三级联动相关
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
      page: 1,
      limit: 1000,
      store_id: '',
      selectedModelIsAll: false, // 新增
      // 日期选择相关
      startYear: '',
      startMonth: '',
      startDay: '',
      endYear: '',
      endMonth: '',
      endDay: '',
      showStartPicker: false,
      showEndPicker: false,
      yearOptions: Array.from({length: 10}, (_, i) => (thisYear - 5 + i) + ''),
      monthOptions: Array.from({length: 12}, (_, i) => (i+1).toString().padStart(2, '0')),
      dayOptions: Array.from({length: 31}, (_, i) => (i+1).toString().padStart(2, '0')),
      user: {
        store_info: {
          store_name: ''
        }
      },
      fromPage: '',
      fromType: ''
    }
  },
  computed: {
    groupedStockList() {
      const groups = {};
      this.stockList.forEach(item => {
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
    },
    startDate() {
      if (this.startYear && this.startMonth && this.startDay) {
        return `${this.startYear}-${this.startMonth}-${this.startDay}`;
      }
      return '';
    },
    endDate() {
      if (this.endYear && this.endMonth && this.endDay) {
        return `${this.endYear}-${this.endMonth}-${this.endDay}`;
      }
      return '';
    },
    totalStock() {
      return this.total_outbound;
    },
    hasUnderstockItems() {
      return this.stockList.some(item => item.is_understock === 1);
    }
  },
  onLoad(options) {
    if (!uCommon.isLoggedIn()) {
      uni.showToast({ title: '登录状态失效，请重新登录', icon: 'none' });
      setTimeout(() => {
        uni.reLaunch({ url: '/src/pages/auth/login' });
      }, 1200);
      return;
    }
    const user = uCommon.getUser() || {};
    this.user = user;
    this.store_id = user.store_id || (user.store_info && user.store_info.id) || '';
    if (!this.store_id) {
      uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' });
      return;
    }
    
    // 接收来源页面参数
    this.fromPage = options.from || '';
    this.fromType = options.type || '';
    
    this.fetchCategories();
    this.fetchStockList();
  },
  methods: {
    onSearch() {
      this.page = 1;
      this.fetchStockList();
    },
    fetchCategories() {
      http.request('product/getCategories', 'GET', {}).then((res) => {
        const list = Array.isArray(res.data) ? res.data : [];
        if (list.length > 0) {
          this.categoryList = list;
          console.log('接口返回categoryList:', this.categoryList);
          this.initCategoryColumns();
        } else {
          this.categoryList = [];
          this.categoryColumns = [[], [], []];
          console.log('接口返回空，categoryList:', this.categoryList);
        }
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
          const c2 = c1.children[0];
          if (c2.children && c2.children.length) {
            col3 = c2.children.map(i => ({ label: i.name, id: i.id, raw: i }));
            // 在第三列最前面插入“全部”
            col3.unshift({ label: '全部', id: 0 });
          } else {
            col3 = [{ label: '全部', id: 0 }, { label: '暂无', id: -1 }];
          }
        } else {
          col2 = [{ label: '暂无', id: -1 }];
          col3 = [{ label: '全部', id: 0 }, { label: '暂无', id: -1 }];
        }
      }
      this.categoryColumns = [col1, col2, col3];
      this.categoryPickerIndex = [0, 0, 0];
      console.log('initCategoryColumns categoryColumns:', this.categoryColumns);
    },
    onSelectCategory() {
      this.showCategoryPicker = true;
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
          const c2 = c1.children[0];
          if (c2.children && c2.children.length) {
            col3 = c2.children.map(i => ({ label: i.name, id: i.id, raw: i }));
            col3.unshift({ label: '全部', id: 0 });
          } else {
            col3 = [{ label: '全部', id: 0 }, { label: '暂无', id: -1 }];
          }
        } else {
          col2 = [{ label: '暂无', id: -1 }];
          col3 = [{ label: '全部', id: 0 }, { label: '暂无', id: -1 }];
        }
        this.categoryColumns[1] = col2;
        this.categoryColumns[2] = col3;
        this.categoryPickerIndex = [col1Idx, 0, 0];
      } else if (columnIndex === 1) {
        col2Idx = index;
        const c1 = this.categoryList[col1Idx];
        const c2 = c1.children && c1.children.length ? c1.children[col2Idx] : null;
        let col3 = [];
        if (c2 && c2.children && c2.children.length) {
          col3 = c2.children.map(i => ({ label: i.name, id: i.id, raw: i }));
          col3.unshift({ label: '全部', id: 0 });
        } else {
          col3 = [{ label: '全部', id: 0 }, { label: '暂无', id: -1 }];
        }
        this.categoryColumns[2] = col3;
        this.categoryPickerIndex = [col1Idx, col2Idx, 0];
      }
    },
    onCategoryConfirm(e) {
      let c3 = null;
      if (Array.isArray(e.value)) {
        c3 = e.value[2];
      }
      // 选中“全部”
      if (c3 && c3.id === 0) {
        // 用第二列的名称和id
        const c2 = e.value[1];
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
        this.selectedModelIsAll = true; // 新增
        this.categoryPickerIndex = Array.isArray(e.index) ? e.index : [0, 0, 0];
        this.initCategoryColumns();
        this.showCategoryPicker = false;
        this.fetchStockList();
        this.fetchProductsByCategory(); // 修复：确保产品能恢复
        return;
      }
      // 原有逻辑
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
        this.selectedModelIsAll = false; // 新增
        this.categoryPickerIndex = [0, 0, 0];
        this.initCategoryColumns();
        this.showCategoryPicker = false;
        this.fetchStockList();
        return;
      }
      this.selectedCategoryName = c3.label;
      this.selectedCategoryId = c3.id;
      this.selectedCategoryObj = c3.raw;
      this.categoryPickerIndex = Array.isArray(e.index) ? e.index : [0, 0, 0];
      // 重置产品、型号
      this.selectedProductId = '';
      this.selectedProductName = '';
      this.productOptions = [];
      this.productMap = [];
      // 不再赋值selectedModelId和selectedModelName
      this.modelOptions = [];
      this.modelMap = [];
      this.selectedModelIsAll = (c3.label === '全部'); // 新增
      this.fetchProductsByCategory();
      this.fetchStockList();
      this.showCategoryPicker = false;
    },
    fetchProductsByCategory() {
      if (!this.selectedCategoryId) return;
      
      // 如果选择的是"全部"（即第二级分类），需要获取该分类下所有第三级分类的产品
      if (this.selectedModelIsAll) {
        // 找到当前选中的第二级分类对象
        const secondLevelCategory = this.findCategoryById(this.selectedCategoryId);
        if (secondLevelCategory && secondLevelCategory.children && secondLevelCategory.children.length > 0) {
          // 获取所有第三级分类的ID
          const thirdLevelCategoryIds = secondLevelCategory.children.map(child => child.id);
          
          // 并发请求所有第三级分类的产品
          const promises = thirdLevelCategoryIds.map(categoryId => {
            return http.request('product/getProductsByCategoryId', 'GET', {
                category_id: categoryId,
                store_id: this.store_id,
                page: 1,
                limit: 1000
              }).then((res) => {
                return Array.isArray(res.data) ? res.data : [];
              }).catch(() => []);
          });
          
          // 等待所有请求完成，合并结果
          Promise.all(promises).then(results => {
            // 合并所有产品数据
            const allProducts = [];
            const productIds = new Set(); // 用于去重
            
            results.forEach(products => {
              products.forEach(product => {
                if (!productIds.has(product.id)) {
                  productIds.add(product.id);
                  allProducts.push(product);
                }
              });
            });
            
            this.productMap = allProducts;
            this.productOptions = allProducts.map(p => ({ label: p.name, id: p.id, raw: p }));
            console.log('合并后的产品列表:', this.productOptions);
          });
        } else {
          // 如果没有第三级分类，直接使用第二级分类ID获取产品
          this.fetchProductsBySingleCategory(this.selectedCategoryId);
        }
      } else {
        // 正常情况，获取单个分类的产品
        this.fetchProductsBySingleCategory(this.selectedCategoryId);
      }
    },
    
    // 获取单个分类的产品（提取为独立方法）
    fetchProductsBySingleCategory(categoryId) {
      http.request('product/getProductsByCategoryId', 'GET', {
        category_id: categoryId,
        store_id: this.store_id,
        page: 1,
        limit: 1000
      }).then((res) => {
        const list = Array.isArray(res.data) ? res.data : [];
        this.productMap = list;
        this.productOptions = list.map(p => ({ label: p.name, id: p.id, raw: p }));
      }).catch(() => {
        this.productMap = [];
        this.productOptions = [];
      });
    },
    
    // 根据ID查找分类对象
    findCategoryById(categoryId) {
      for (let i = 0; i < this.categoryList.length; i++) {
        const c1 = this.categoryList[i];
        if (c1.children && c1.children.length) {
          for (let j = 0; j < c1.children.length; j++) {
            const c2 = c1.children[j];
            if (c2.id === categoryId) {
              return c2;
            }
          }
        }
      }
      return null;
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
      this.fetchStockList();
      this.showProductPicker = false;
    },
    fetchModelsByProduct() {
      if (!this.selectedProductId) return;
      http.request('product/getModelsByProductId', 'GET', {
        product_id: this.selectedProductId,
        page: 1,
        limit: 1000
      }).then((res) => {
        const list = Array.isArray(res.data) ? res.data : [];
        this.modelMap = list;
        this.modelOptions = list.map(m => ({ label: m.model_number, id: m.id, raw: m }));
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
      this.fetchStockList();
      this.showModelPicker = false;
    },
    fetchStockList() {
      // 根据选中的分类层级设置 level 参数
      let level = 0; // 默认值
      
      if (this.selectedCategoryId) {
        if (this.selectedModelIsAll) {
          // 获取分类层级
          level = this.getCategoryLevel(this.selectedCategoryId);
        } else {
          level = 3; // 具体型号级别
        }
      }
      
      const params = {
        store_id: this.store_id,
        page: this.page,
        limit: this.limit,
        category_id: this.selectedCategoryId,
        product_id: this.selectedProductId,
        model_id: this.selectedModelId,
        level: level,
        keyword: this.keyword
      };
      
      // 只在选择了日期时才传递日期参数
      if (this.startDate) {
        params.start_date = this.startDate;
      }
      if (this.endDate) {
        params.end_date = this.endDate;
      }
      
      http.request('stock/getUsageStats', 'GET', params).then((res) => {
        const data = res.data || {};
        this.stockList = Array.isArray(data.list) ? data.list : [];
        this.total_outbound = data.total_usage_quantity || 0;
      }).catch(() => {
        this.stockList = [];
        this.total_outbound = 0;
      });
    },
    goToDetail(item) {
      const sourcePage = this.fromPage || 'list';
      uni.navigateTo({
        url: `/src/pages/examples/detail-with-actions?store_id=${this.store_id}` +
          `&model_id=${item.model_id || item.id}` +
          `&category=${encodeURIComponent(this.selectedCategoryName || '')}` +
          `&name=${encodeURIComponent(item.product_name || '')}` +
          `&model=${encodeURIComponent(item.model_number || '')}` +
          `&from=${encodeURIComponent(sourcePage)}` +
          `&type=${encodeURIComponent(this.fromType)}`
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
    },
    // 日期选择相关方法
    onStartConfirm(e) {
      const [year, month, day] = e.value;
      this.startYear = Number(year);
      this.startMonth = month;
      this.startDay = day;
      this.showStartPicker = false;
      this.page = 1;
      this.fetchStockList();
    },
    onEndConfirm(e) {
      const [year, month, day] = e.value;
      this.endYear = Number(year);
      this.endMonth = month;
      this.endDay = day;
      this.showEndPicker = false;
      this.page = 1;
      this.fetchStockList();
    },
    // 获取分类层级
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
    }
  }
}
</script>

<style scoped>
.stock-query-container {
  position: relative;
  min-height: 100vh;
  background: #F5F7F9;
}

.content-wrapper {
  position: relative;
  z-index: 1;
  display: flex;
  flex-direction: column;
  height: 100vh;
}

.header-section {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  padding: 40rpx 30rpx 20rpx;
  color: #28282C;
}

.hospital-name {
  font-size: 34rpx;
  font-weight: 600;
  color: #0f4058;
}

.stock-stats {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.stock-value {
  font-size: 48rpx;
  font-weight: 600;
  color: #0f4058;
  line-height: 48rpx;
}

.stock-label {
  font-size: 24rpx;
  margin-top: 10rpx;
  font-weight: 400;
  color: #28282c;
}

.date-filter-wrapper {
  display: flex;
  align-items: center;
  gap: 10rpx;
  margin-bottom: 15rpx;
  padding: 0 30rpx;
}

.date-separator {
  font-size: 28rpx;
  color: #666666;
}

.understock-warning {
  display: flex;
  align-items: center;
  padding: 15rpx 30rpx;
  margin: 15rpx 30rpx 0;
  background: #FFF5F5;
  border-radius: 10rpx;
  border: 1rpx solid #FFE5E5;
}

.understock-warning .warning-icon {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 32rpx;
  height: 32rpx;
  background-color: #FF4757;
  color: #FFFFFF;
  border-radius: 50%;
  font-size: 24rpx;
  font-weight: bold;
  margin-right: 12rpx;
  flex-shrink: 0;
}

.warning-text {
  color: #FF4757;
  font-size: 26rpx;
  font-weight: 400;
  line-height: normal;
}

.search-wrapper {
  background-color: transparent;
  padding: 20rpx 30rpx;
}

.search-bar {
  display: flex;
  width: 690rpx;
  height: 88rpx;
  padding: 0 30rpx;
  align-items: center;
  flex-shrink: 0;
  border-radius: 10rpx;
  background: #FAFAFA;
  box-sizing: border-box;
  margin: 0 auto;
}

.search-icon {
  width: 30rpx;
  height: 30rpx;
  margin-right: 10rpx;
}

.search-input {
  flex: 1;
  text-align: left;
  font-family: "PingFang SC";
  font-size: 28rpx;
  font-style: normal;
  font-weight: 400;
  line-height: normal;
}

.search-input::placeholder {
  color: #999999;
}

.filters-wrapper {
  display: flex;
  align-items: center;
  padding: 0 30rpx;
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

.product-scroll {
  margin-top: 30rpx;
  flex: 1;
  min-height: 0;
  padding: 0 30rpx;
  box-sizing: border-box;
  position: relative;
  z-index: 1;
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
  width: 960rpx;
  box-sizing: border-box;
}

.table-row {
  display: flex;
  padding: 20rpx 20rpx;
  border-bottom: 1rpx solid #f0f0f0;
  width: 960rpx;
  box-sizing: border-box;
}

.table-row:last-child {
  border-bottom: none;
}

.col-item {
  font-size: 26rpx;
  color: #333;
  text-align: center;
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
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

.table-header .col-item {
  color: #0f4058;
  font-family: "PingFang SC";
  font-size: 28rpx;
  font-style: normal;
  font-weight: 400;
  line-height: normal;
}

.col-name {
  width: 220rpx;
  text-align: center;
}

.col-model {
  width: 200rpx;
  text-align: center;
  display: flex;
  align-items: center;
  justify-content: center;
}

.col-spec {
  width: 180rpx;
  text-align: center;
}

.col-stock {
  width: 140rpx;
  text-align: center;
}

.col-usage {
  width: 180rpx;
  text-align: center;
}

.col-expand {
  width: 40rpx;
  text-align: center;
  display: flex;
  align-items: center;
  justify-content: center;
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

.stock-group {
  border-bottom: 2rpx solid #E3EBF5;
  margin-bottom: 0;
}

.stock-group:last-child {
  border-bottom: none;
}

.link-text {
  color: #0f4058;
  text-decoration: underline;
}

.warning-icon {
  display: inline-block;
  width: 32rpx;
  height: 32rpx;
  background-color: #FF4757;
  color: #FFFFFF;
  border-radius: 50%;
  text-align: center;
  line-height: 32rpx;
  font-size: 24rpx;
  font-weight: bold;
  margin-left: 8rpx;
  flex-shrink: 0;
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

.u-picker {
  z-index: 10 !important;
}

/* 增加 u-picker 内字体大小 */
.u-picker ::v-deep .u-picker__view {
  font-size: 32rpx !important;
}

.u-picker ::v-deep .u-picker__view .u-picker-column {
  font-size: 32rpx !important;
}

.u-picker ::v-deep .u-picker__view .u-picker-column__wrapper {
  font-size: 32rpx !important;
}

.u-picker ::v-deep .u-picker__view .u-picker-column__item {
  font-size: 32rpx !important;
  height: 88rpx !important;
  line-height: 88rpx !important;
}

/* 优化date-filter-wrapper中filter-item的样式 */
.date-filter-wrapper .filter-item {
  min-height: 60rpx;
  padding: 12rpx 20rpx;
}

.date-filter-wrapper .filter-item > view {
  font-size: 28rpx;
  max-width: 200rpx;
}
</style> 
