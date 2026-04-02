<template>
	<view class="settings-container">
		<view class="settings-card">
			<view class="settings-item" @click="goChangePassword">
				<text class="settings-text">修改密码</text>
				<image class="settings-arrow" src="/static/arrow_right.png" mode="heightFix"></image>
			</view>
			<view class="settings-divider"></view>
			<view class="settings-item" @click="goAddressManagement">
				<text class="settings-text">地址管理</text>
				<image class="settings-arrow" src="/static/arrow_right.png" mode="heightFix"></image>
			</view>
		</view>
	</view>
</template>

<script>
export default {
	methods: {
		goChangePassword() {
			uni.navigateTo({ url: '/pages/login/change-password' })
		},
		goAddressManagement() {
			uni.navigateTo({ url: '/src/pages/examples/address-list-manage' })
		}
	}
}
</script>

<style scoped>
.settings-container {
	width: 100%;
	min-height: 100vh;
	background: #f7f9fa;
	padding: 30rpx;
	box-sizing: border-box;
}

.settings-card {
	background: #fff;
	border-radius: 20rpx;
	box-shadow: 0 2rpx 8rpx 0 #eaf6ff;
	overflow: hidden;
}

.settings-item {
	display: flex;
	align-items: center;
	justify-content: space-between;
	padding: 40rpx 30rpx;
}

.settings-text {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 32rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
}

.settings-arrow {
	width: 13rpx;
	height: 24rpx;
}

.settings-divider {
	height: 1rpx;
	background: #f0f0f0;
	margin: 0 30rpx;
}
</style>
