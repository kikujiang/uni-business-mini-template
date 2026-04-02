<template>
	<view class="address-container" :class="{ 'has-bottom-button': !isFromPurchase }">
		<!-- 地址列表 -->
		<view v-if="addressList.length > 0" class="address-list">
			<view v-for="(item, index) in addressList" :key="index" class="address-item" @click="selectAddress(item)">
				<!-- 左侧信息 -->
				<view class="address-info">
					<view class="first-row">
						<text class="address-name">{{ item.receiver_name || '暂无姓名' }}</text>
						<text class="address-phone">{{ item.receiver_phone || '暂无电话' }}</text>
					</view>
					<view class="second-row">
						<text class="address-detail">{{ getFullAddress(item) }}</text>
					</view>
				</view>
				<!-- 右侧按钮 -->
				<view class="address-actions" v-if="!isFromPurchase">
					<image class="action-btn edit-btn" src="/static/store/a_edit.png" @click.stop="editAddress(item)" mode="aspectFit"></image>
					<image class="action-btn delete-btn" src="/static/store/a_delete.png" @click.stop="deleteAddress(item)" mode="aspectFit"></image>
				</view>
			</view>
		</view>
		<!-- 空状态 -->
		<view v-else class="empty-view">
			<image class="empty-icon" src="/static/nopic.png" mode="widthFix"></image>
			<text class="empty-text">暂无地址信息</text>
		</view>
		
		<!-- 底部添加地址按钮 -->
		<view class="bottom-bar">
			<button class="add-address-btn" @click="addAddress">添加地址</button>
		</view>
	</view>
</template>

<script>
import http from '@/src/core/request/index.js'
import common from '@/src/core/auth/session.js'

export default {
	data() {
		return {
			addressList: [],
			isFromPurchase: false // 是否来自采购页面
		}
	},
	onLoad(options) {
		// 检查是否来自采购页面
		if (options && options.from === 'purchase') {
			this.isFromPurchase = true
		}
		this.loadAddressList()
	},
	onShow() {
		// 从添加地址页面返回时刷新列表
		this.loadAddressList()
	},
	methods: {
		loadAddressList() {
			// 显示加载中
			uni.showLoading({ title: '加载中', mask: true })
			
			// 获取用户信息
			const user = common.getUser() || {}
			const store_id = user.store_id || (user.store_info && user.store_info.id) || ''
			if (!store_id) {
				uni.hideLoading()
				uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' })
				return
			}
			
			// 调用地址列表接口
			http.request('address/list', 'GET', { store_id }).then((res) => {
				uni.hideLoading()
				this.addressList = Array.isArray(res.data) ? res.data : []
			}).catch((err) => {
				uni.hideLoading()
				this.addressList = []
				uni.showToast({ title: (err && err.message) || '加载失败', icon: 'none' })
			})
		},
		getFullAddress(item) {
			// 组合完整地址
			const parts = []
			if (item.province) parts.push(item.province)
			if (item.city) parts.push(item.city)
			if (item.district) parts.push(item.district)
			if (item.address_detail) parts.push(item.address_detail)
			return parts.length > 0 ? parts.join(' ') : '暂无地址'
		},
		editAddress(item) {
			// 跳转到编辑地址页面，传递地址数据
			const addressData = encodeURIComponent(JSON.stringify(item))
			uni.navigateTo({ 
				url: `/src/pages/examples/form-editable?mode=edit&data=${addressData}` 
			})
		},
		deleteAddress(item) {
			// 确认删除
			uni.showModal({
				title: '确认删除',
				content: '确定要删除这个地址吗？',
				success: (res) => {
					if (res.confirm) {
						this.performDelete(item)
					}
				}
			})
		},
		performDelete(item) {
			// 显示加载中
			uni.showLoading({ title: '删除中...', mask: true })
			
			// 获取用户信息
			const user = common.getUser() || {}
			const store_id = user.store_id || (user.store_info && user.store_info.id) || ''
			if (!store_id) {
				uni.hideLoading()
				uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' })
				return
			}
			
			// 调用删除接口
			http.request('address/delete', 'POST', {
				id: item.id,
				store_id
			}).then(() => {
				uni.hideLoading()
				uni.showToast({ 
					title: '删除成功', 
					icon: 'success',
					success: () => {
						// 重新加载地址列表
						this.loadAddressList()
					}
				})
			}).catch((err) => {
				uni.hideLoading()
				uni.showToast({ title: (err && err.message) || '删除失败', icon: 'none' })
			})
		},
		addAddress() {
			uni.navigateTo({ url: '/src/pages/examples/form-editable' })
		},
		selectAddress(item) {
			// 如果来自采购页面，选择地址并返回
			if (this.isFromPurchase) {
				// 通过事件发送选中的地址数据
				uni.$emit('selectedAddress', item)
				uni.navigateBack()
			}
		}
	}
}
</script>

<style scoped>
.address-container {
	width: 100%;
	min-height: 100vh;
	background: #f7f9fa;
	display: flex;
	flex-direction: column;
	padding: 30rpx;
	box-sizing: border-box;
}

.address-container.has-bottom-button {
	padding-bottom: 160rpx; /* 为底部按钮留出空间 */
}

.address-list {
	display: flex;
	flex-direction: column;
	gap: 20rpx;
}

.address-item {
	background: #fff;
	border-radius: 20rpx;
	padding: 30rpx;
	box-shadow: 0 2rpx 8rpx 0 #eaf6ff;
	display: flex;
	align-items: flex-start;
	justify-content: space-between;
}

.address-info {
	flex: 1;
	margin-right: 20rpx;
}

.first-row {
	display: flex;
	align-items: center;
	margin-bottom: 15rpx;
}

.address-name {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 32rpx;
	font-style: normal;
	font-weight: 600;
	line-height: normal;
	margin-right: 20rpx;
}

.address-phone {
	color: #666;
	font-family: "PingFang SC";
	font-size: 28rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
}

.second-row {
	width: 100%;
}

.address-detail {
	color: #666;
	font-family: "PingFang SC";
	font-size: 28rpx;
	font-style: normal;
	font-weight: 400;
	line-height: 40rpx;
	word-wrap: break-word;
	word-break: break-all;
}

.address-actions {
	display: flex;
	align-items: center;
	gap: 20rpx;
	flex-shrink: 0;
}

.action-btn {
	width: 44rpx;
	height: 44rpx;
}

.empty-view {
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	margin-top: 200rpx;
}

.empty-icon {
	width: 180rpx;
	height: 180rpx;
	margin-bottom: 30rpx;
	opacity: 0.5;
}

.empty-text {
	color: #999;
	font-family: "PingFang SC";
	font-size: 28rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
}

.bottom-bar {
	position: fixed;
	bottom: 0;
	left: 0;
	right: 0;
	padding: 10rpx 30rpx 60rpx;
	background: #fff;
	box-shadow: 0 -2rpx 10rpx rgba(0, 0, 0, 0.05);
	z-index: 10;
}

.add-address-btn {
	width: 100%;
	height: 90rpx;
	background: #03508b;
	color: #fff;
	display: flex;
	justify-content: center;
	align-items: center;
	font-size: 30rpx;
	border-radius: 10rpx;
	margin: 0;
}
</style>
