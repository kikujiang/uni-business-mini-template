<template>
	<view class="bill-bg">
		<view class="bill-container">
			<view class="content-wrapper">
				<!-- 顶部卡片 -->
				<view class="top-card">
					<image class="top-card-bg" :src="topCardBg"></image>
					<view class="card-content">
					<view class="balance-section" @click="goRecharge">
						<text class="balance-value">{{ summary.available_balance }}</text>
						<view class="balance-label-wrapper">
							<text class="balance-label">可用余额</text>
							<image class="balance-arrow" src="/static/store/arrow_right_white.png" mode="widthFix"></image>
						</view>
					</view>
						<view class="balance-section">
							<text class="balance-value">{{ summary.total_recharge_amount }}</text>
							<text class="balance-label">{{ isAgent ? '授权总额' : '充值总额' }}</text>
						</view>
					</view>
				</view>

				<!-- 账单详情 -->
				<view class="bill-details">
					<view class="month-selector" @click="showMonthPicker = true">
						<text class="all-orders-text" @click.stop="onAllOrdersClick">全部账单</text>
						<text class="month-text">{{ showAllOrders ? '全部账单' : (billDetails.current_month || year + '.' + (month < 10 ? '0' + month : month)) }}</text>
						<image class="arrow-down" :src="arrowDown" mode="widthFix"></image>
					</view>
					<u-picker
						v-if="showMonthPicker"
						:show="showMonthPicker"
						:columns="[yearOptions, monthOptions]"
						:defaultIndex="[yearOptions.indexOf(year+''), monthOptions.indexOf(month.toString().padStart(2, '0'))]"
						@confirm="onMonthConfirm"
						@cancel="showMonthPicker = false"
					/>
					<view class="summary">
						<view class="summary-item">
							<text class="summary-label">支出(元)</text>
							<text class="summary-value expense">{{ billDetails.monthly_purchase_expense || '0.00' }}</text>
						</view>
						<view class="summary-item">
							<text class="summary-label">{{ isAgent ? '授权(元)' : '充值(元)' }}</text>
							<text class="summary-value">{{ billDetails.monthly_recharge_amount || '0.00' }}</text>
						</view>
					</view>
				</view>
				<view class="transaction-list-card">
					<view class="transaction-item" v-for="(item, index) in billDetails.list" :key="item.id">
						<image class="item-icon" :src="item.icon || '/static/store/bill_icon.png'" ></image>
						<view class="item-info">
							<text class="item-title">{{ item.type_text }}</text>
							<text class="item-date">{{ item.time }}</text>
						</view>
						<text class="item-amount" :class="{ 'positive': item.amount_display.startsWith('+') }">
							{{ item.amount_display }}
						</text>
					</view>
				</view>
			</view>
		</view>
	</view>
</template>

<script>
import http from '@/src/core/request/index.js'
import uCommon from '@/src/core/auth/session.js'

export default {
	components: {

	},
	data() {
		const now = new Date();
		const thisYear = now.getFullYear();
		return {
			isAgent: false,
			store_id: '',
			month: now.getMonth() + 1,
			year: thisYear,
			page: 1,
			limit: 10,
			showAllOrders: false, // 新增
			summary: {
				available_balance: '0.00',
				total_recharge_amount: '0.00'
			},
			billDetails: {
				monthly_purchase_expense: '',
				monthly_recharge_amount: '',
				current_month: '',
				list: []
			},
			showMonthPicker: false,
			yearOptions: Array.from({length: 5}, (_, i) => (thisYear - 4 + i) + ''),
			monthOptions: Array.from({length: 12}, (_, i) => (i+1).toString().padStart(2, '0')),
			topCardBg: '/static/store/bill_bg.png',
			arrowDown: '/static/arrow_down.png'
		}
	},
	watch: {
		isAgent(newValue) {
			const transaction = this.billDetails.list.find(t => t.type_text === '充值' || t.type_text === '授权金额');
			if (transaction) {
				transaction.type_text = newValue ? '授权金额' : '充值';
			}
		}
	},
	onLoad(options) {
		// 处理isAgent
		if (options && options.isAgent) {
			this.isAgent = options.isAgent === 'true'
		}
		// 获取store_id
		const user = uCommon.getUser() || {};
		this.store_id = user.store_id || (user.store_info && user.store_info.id) || '';
		if (!this.store_id) {
			uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' });
			return;
		}
		this.fetchSummary();
		this.fetchBillDetails();
	},
	methods: {
		fetchSummary() {
			http.request('account/getAccountSummary', 'GET', { store_id: this.store_id }).then((res) => {
				this.summary.available_balance = res.data?.available_balance || '0.00';
				this.summary.total_recharge_amount = res.data?.total_recharge_amount || '0.00';
			}).catch((err) => {
				uni.showToast({ title: (err && err.message) || '获取汇总失败', icon: 'none' });
			});
		},
		fetchBillDetails() {
			const params = {
				store_id: this.store_id,
				page: this.page,
				limit: this.limit
			};
			
			// 只有在不是查看全部订单时，才传递month和year参数
			if (!this.showAllOrders) {
				params.month = this.month;
				params.year = this.year;
			}
			
			http.request('account/getBillDetails', 'GET', params).then((res) => {
				this.billDetails = res.data || {};
			}).catch((err) => {
				uni.showToast({ title: (err && err.message) || '获取账单失败', icon: 'none' });
			});
		},
		onAllOrdersClick() {
			this.showAllOrders = true;
			this.fetchBillDetails();
		},
		onMonthConfirm(e) {
			// e.value: [year, month]
			const [year, month] = e.value;
			this.year = Number(year);
			this.month = Number(month);
			this.showMonthPicker = false;
			this.showAllOrders = false;
			this.fetchBillDetails();
		},
		chooseImage(key, idx) {
			uni.chooseImage({
				count: 1,
				success: (res) => {
					if (res.tempFilePaths && res.tempFilePaths.length > 0) {
						const filePath = res.tempFilePaths[0];
						// 这里只做本地替换，实际可扩展为上传后替换url
						if (key === 'top-card-bg') {
							this.$set(this, 'topCardBg', filePath);
						} else if (key === 'arrow-down') {
							this.$set(this, 'arrowDown', filePath);
						} else if (key === 'item-icon' && typeof idx === 'number') {
							if (this.billDetails.list && this.billDetails.list[idx]) {
								this.$set(this.billDetails.list[idx], 'icon', filePath);
							}
						}
					}
				}
			});
		},
		goRecharge() {
			uni.navigateTo({ url: '/src/pages/examples/recharge-upload-form' })
		}
	}
}
</script>

<style scoped>
.bill-bg {
	min-height: 100vh;
	width: 100vw;
	background: #F5F7F9;
}

.bill-container {
	background: transparent;
	min-height: 100vh;
}

.content-wrapper {
	padding: 20rpx 30rpx 60rpx;
}

.top-card {
	position: relative;
	border-radius: 20rpx;
	overflow: hidden;
	padding: 50rpx 0;
}

.top-card-bg {
	position: absolute;
	width: 100%;
	height: 100%;
	top: 0;
	left: 0;
	z-index: 0;
}

.card-content {
	position: relative;
	z-index: 1;
	display: flex;
	justify-content: space-between;
	align-items: center;
	height: 100%;
	padding: 0 95rpx;
	gap: 20rpx;
}

.balance-section {
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	text-align: center;
	cursor: pointer;
}

.balance-section:first-child {
	position: relative;
}

.balance-label-wrapper {
	display: flex;
	align-items: center;
	justify-content: center;
	margin-top: 20rpx;
	gap: 10rpx;
}

.balance-label {
	color: #ffffff;
	text-align: center;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
	opacity: 0.8;
	position: relative;
}

.balance-section:first-child .balance-label::after {
	content: '';
	position: absolute;
	bottom: -4rpx;
	left: 0;
	right: 0;
	height: 2rpx;
	background: rgba(255, 255, 255, 0.8);
}

.balance-arrow {
	width: 20rpx;
	height: 36rpx;
}

.balance-value {
	color: #ffffff;
	text-align: center;
	font-family: "PingFang SC";
	font-size: 48rpx;
	font-style: normal;
	font-weight: 600;
	line-height: 68rpx;
}

.bill-details {
	margin-top: 20rpx;
	display: flex;
	flex-direction: column;
	align-items: flex-start;
	align-self: stretch;
	background: #FFF;
	border-radius: 20rpx 20rpx 0 0;
	box-shadow: 4rpx 4rpx 20rpx 0px rgba(0, 0, 0, 0.08);
	padding: 30rpx 30rpx 19rpx 30rpx;
}

.month-selector {
	display: flex;
	align-items: center;
	width: 100%;
	padding-bottom: 19rpx;
	border-bottom: 1rpx solid #EAEAEA;
}

.all-orders-text {
	color: #0f4058;
	font-size: 28rpx;
	font-weight: 600;
	margin-right: 30rpx;
	cursor: pointer;
}

.month-text {
	font-size: 30rpx;
	color: #28282C;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
}

.arrow-down {
	width: 24rpx;
	height: 14rpx;
	margin-left: 20rpx;
}

.summary {
	display: flex;
	justify-content: space-between;
	align-items: center;
	width: 100%;
	position: relative;
	padding-top: 19rpx;
}

.summary::after {
	content: '';
	position: absolute;
	left: 50%;
	top: 50%;
	transform: translate(-50%, -50%);
	width: 1rpx;
	height: 60rpx;
	background-color: #EAEAEA;
}

.summary-item {
	padding-right: 30rpx;
	display: flex;
	flex-direction: row;
	align-items: center;
	justify-content: space-between;
	gap: 10rpx;
	width: 100%;
}

.summary-item:last-child {
	padding-left: 30rpx;
	padding-right: 0;
}

.summary-label {
	color: #999999;
	font-family: "PingFang SC";
	font-size: 24rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
}

.summary-value {
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 600;
	line-height: normal;
	color: #0f4058;
}

.summary-value.expense {
	color: #ff2e32;
}

.transaction-list-card {
	background: #fff;
	border-bottom-left-radius: 20rpx;
	border-bottom-right-radius: 20rpx;
	padding: 0 30rpx;
	box-shadow: 4rpx 4rpx 20rpx 0px rgba(0, 0, 0, 0.08);
}

.transaction-item {
	display: flex;
	align-items: center;
	padding: 40rpx 0 50rpx 0;
	border-bottom: 1rpx solid #EAEAEA;
}

.transaction-item:last-child {
	border-bottom: none;
}

.item-icon {
	width: 80rpx;
	height: 80rpx;
	margin-right: 20rpx;
	flex-shrink: 0;
}

.item-info {
	flex: 1;
	display: flex;
	flex-direction: column;
}

.item-title {
	font-size: 30rpx;
	color: #28282C;
	font-weight: 500;
	margin-bottom: 10rpx;
}

.item-date {
	font-size: 24rpx;
	color: #999;
}

.item-amount {
	color: #ff2e32;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 600;
	line-height: normal;
}

.item-amount.positive {
	color: #0f4058;
}
</style>
