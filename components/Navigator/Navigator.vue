<template>
	<view class="navBarBox" :class="{'is-fixed': fixed}" :style="{height: custom_bar + 'px' ,backgroundColor: bgColor}">
		<view class='statusBar' :style="{height: status_bar + 'px'}"></view>
		<view class="navBar">
			<view class="back-btn" @click="navBack()" v-if="navBackVisable">
				<image v-if="blackBack" style="width: 40rpx;height: 40rpx;" src="../../static/back_black.png"></image>
				<image v-else style="width: 20rpx;height: 36rpx;" src="../../static/fanhui.png"></image>
			</view>
			<text class="custom-top-bar-title" :style="{color: titleColor}">{{titleProp}}</text>
			<view class="right-slot-wrapper">
				<slot name="right"></slot>
			</view>
		</view>
	</view>
</template>

<script>
	import u_storage from '@/common/u-storage.js'
	export default {
		name: "Navigator",
		data() {
			return {
				custom_bar: u_storage.get_custombar(),
				status_bar: u_storage.get_statusbar(),
			};
		},
		props: {
			titleProp: {
				type: String,
				default: ""
			},
			bgColor: {
				type: String,
				default: "#95EC69"
			},
			titleColor: {
				type: String,
				default: "#000000"
			},
			navBackVisable: {
				type: Boolean,
				default: true
			},
			blackBack: {
				type: Boolean,
				default: false
			},
			fixed: {
				type: Boolean,
				default: true
			}
		},
		methods: {
			navBack() {
				let pages = getCurrentPages()
				if (pages.length > 1) {
					uni.navigateBack({
						delta: 1,
					});
				} else {
					uni.switchTab({
						url: '/pages/index/index'
					})
				}
			},
		}
	}
</script>

<style>
	.navBarBox {
		display: flex;
		flex-direction: column;
		top: 0px;
		width: 100%;
		z-index: 9999;
	}

	.navBarBox.is-fixed {
		position: fixed;
	}

	.navBarBox .navBar {
		height: 100%;
		display: flex;
		flex-direction: row;
		align-items: center;
		text-align: center;
		position: relative;
		padding-top: 26rpx;
	}

	.navBarBox .statusBar {
		width: 100%;
		position: absolute;
		margin: auto;
		left: 0;
		right: 0;
		width: fit-content;
	}

	.navBarBox .custom-top-bar-title {
		color: #FFFFFF;
		font-size: 34rpx;
		font-weight: 700;
		display: -webkit-box;
		-webkit-box-orient: vertical;
		-webkit-line-clamp: 1;
		position: absolute;
		margin: auto;
		margin-top: 40rpx;
		left: 0;
		right: 0;
		width: fit-content;
	}

	.right-slot-wrapper {
		position: absolute;
		right: 30rpx;
		top: 50%;
		transform: translateY(-50%);
		display: flex;
		align-items: center;
		height: 100%;
	}

	.back-btn {
		width: 30rpx;
		position: absolute;
		padding: 20rpx;
		left: 20rpx;
		z-index: 9999;
		margin-top: 40rpx;
	}
</style>