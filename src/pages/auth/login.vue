<template>
	<view style="width: 100%;height: 100%;">
		<image src="/static/login_bg.jpg" class="bg"></image>
		<view class="login-content">
			<image src="/static/login_title.png" class="login-title-img" mode="widthFix" />
			<view class="login-form">
				<view class="login-input">
					<image src="/static/login_icon_phone.png" class="login-icon" />
					<input v-model="phone" placeholder="请输入手机号" />
				</view>
				<view class="login-input">
					<image src="/static/password.png" class="login-icon" />
					<input v-model="password" type="password" placeholder="请输入密码" />
				</view>
				<button class="login-btn" @click="doLogin">登录</button>
				<view class="register-link" @click="goRegister">注册账号</view>
				<view class="login-privacy">
					<u-checkbox-group v-model="agreeArr">
						<u-checkbox :name="'agree'" shape="circle" activeColor="#085a94"
							icon="/static/login_icon_radio.png" />
					</u-checkbox-group>
					<text class="agree-text">我已阅读并同意</text>
					<text class="privacy-link" @click="goPrivacy">《隐私协议》</text>
				</view>
			</view>
		</view>
	</view>
</template>

<script>
import common from '@/src/core/auth/session.js'
import http from "@/src/core/request/index.js"
export default {
	data() {
		return {
			phone: '',
			password: '',
			agreeArr: []
		}
	},
	computed: {
		agree() {
			return this.agreeArr.includes('agree')
		}
	},
	onLoad() {
		if (common.isLoggedIn()) {
			this.routeByRole(common.get_user_role())
			return
		}
	},
	methods: {
		routeByRole(role) {
			if (role === 0 || role === '0') {
				uni.reLaunch({ url: '/src/pages/dashboard/index' })
				return
			}
			if (role === 1 || role === '1') {
				uni.reLaunch({ url: '/src/pages/dashboard/index' })
				return
			}
			uni.showToast({ title: '当前账号角色未配置', icon: 'none' })
		},

		doLogin() {
			if (!this.phone || !this.password) {
				uni.showToast({ title: '请输入手机号和密码', icon: 'none' })
				return
			}
			if (!this.agree) {
				uni.showToast({ title: '请同意隐私协议', icon: 'none' })
				return
			}
			uni.showLoading({ title: '登录中', mask: true })

			http.request('user/login', 'POST', {
				phone_number: this.phone.trim(),
				password: this.password
			}).then((loginRes) => {
				const loginData = loginRes.data || {}
				common.setSession({
					id: loginData.id,
					token: loginData.token,
					role: loginData.role
				})
				return http.request('user/getUserInfo', 'GET', {}).then((userRes) => {
					const userData = userRes.data || {}
					common.setUser(userData)
					return userData.role
				}).catch(() => loginData.role)
			}).then((role) => {
				this.routeByRole(role)
			}).catch((error) => {
				uni.showToast({
					title: (error && error.message) || '登录失败，请稍后重试',
					icon: 'none'
				})
			}).finally(() => {
				uni.hideLoading()
			})
		},
		goRegister() {
			uni.navigateTo({ url: '/pages/login/register' })
		},
		goPrivacy() {
			uni.navigateTo({ url: '/pages/login/privacy' })
		}
	}
}
</script>

<style scoped>
/* 设置背景图片 */
page {
	height: 100%;
}

.bg {
	position: absolute;
	width: 100%;
	height: 100%;
	z-index: -1;
}

.login-content {
	width: 100vw;
	height: 100vh;
	display: flex;
	flex-direction: column;
	align-items: center;
	justify-content: center;
	position: relative;
	padding: 0 60rpx;
	box-sizing: border-box;
}

.login-title-img {
	width: 80%;
	height: 146rpx;
	margin-bottom: 60rpx;
	display: block;
	align-self: flex-start;
	margin-left: 0;
}

.login-form {
	display: flex;
	flex-direction: column;
	align-items: center;
	background: #FFF;
	border-radius: 20rpx;
	padding: 50rpx 30rpx;
	width: 100%;
	box-sizing: border-box;
}

.login-input {
	display: flex;
	width: 100%;
	height: 90rpx;
	padding: 10rpx 30rpx;
	align-items: center;
	box-sizing: border-box;
	gap: 20rpx;
	border-radius: 10rpx;
	background: #FAFAFA;
	margin-bottom: 0;
}

.login-input:first-child {
	/* margin-top: 50rpx; */
	margin-bottom: 0;
}

.login-input+.login-input {
	margin-top: 30rpx;
}

.login-icon {
	width: 27rpx;
	height: 26.5rpx;
	margin-top: 30rpx;
	margin-bottom: 30rpx;
	margin-left: 30rpx;
	margin-right: 20rpx;
}

.login-input input {
	color: #999999;
	text-align: left;
	font-family: "PingFang SC";
	font-size: 28rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
	flex: 1;
	background: transparent;
	border: none;
	outline: none;
}

.login-btn {
	display: flex;
	width: 100%;
	height: 90rpx;
	padding: 10rpx 30rpx;
	justify-content: center;
	align-items: center;
	gap: 10rpx;
	border-radius: 10rpx;
	background: #03508B;
	color: #fff;
	font-size: 32rpx;
	font-weight: 600;
	margin-top: 120rpx;
}

.register-link {
	color: #03508b;
	text-align: center;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 600;
	line-height: normal;
	margin-top: 20rpx;
}

.login-privacy {
	display: flex;
	align-items: center;
	margin-top: 50rpx;
}

.agree-text {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 26rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
}

.privacy-link {
	color: #ff2e32;
	font-family: "PingFang SC";
	font-size: 26rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
	text-decoration-line: underline;
	margin-left: 10rpx;
}

::v-deep .u-checkbox__icon {
	font-size: 30rpx !important;
	width: 30rpx !important;
	height: 30rpx !important;
}
</style>
