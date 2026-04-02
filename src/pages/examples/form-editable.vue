<template>
	<view class="add-address-container">
		<scroll-view class="address-scroll" scroll-y>
			<view class="address-content">
				<view class="address-form">
					<!-- 联系人 -->
					<view class="address-row">
						<text class="form-label">联系人</text>
						<input 
							v-model="formData.name" 
							class="form-input" 
							placeholder="请输入联系人姓名"
							placeholder-style="color:#999999;font-size: 28rpx;"
							maxlength="20"
						/>
					</view>
					<view class="divider"></view>
					
					<!-- 联系电话 -->
					<view class="address-row">
						<text class="form-label">联系电话</text>
						<input 
							v-model="formData.phone" 
							class="form-input" 
							placeholder="请输入联系电话"
							placeholder-style="color:#999999;font-size: 28rpx;"
							type="number"
							maxlength="11"
						/>
					</view>
					<view class="divider"></view>
					
					<!-- 地区 -->
					<view class="address-row">
						<text class="form-label">地区</text>
						<picker mode="region" @change="onRegionChange">
							<view class="form-picker-wrapper">
								<view class="form-picker">
									{{ selectedRegionText || '请选择地区' }}
								</view>
								<image src="/static/arrow_down.png" class="picker-arrow" mode="widthFix"></image>
							</view>
						</picker>
					</view>
					<view class="divider"></view>
					
					<!-- 详细地址 -->
					<view class="address-row">
						<text class="form-label">详细地址</text>
						<input 
							v-model="formData.address" 
							class="form-input" 
							placeholder="请输入详细地址"
							placeholder-style="color:#999999;font-size: 28rpx;"
							maxlength="200"
						/>
					</view>
				</view>
				<view style="height:40rpx;"></view>
			</view>
		</scroll-view>
		<button class="save-btn-fixed" @click="saveAddress">保存</button>
	</view>
</template>

<script>
import http from '@/src/core/request/index.js'
import common from '@/src/core/auth/session.js'

export default {
	data() {
		return {
			formData: {
				name: '',
				phone: '',
				province: '',
				city: '',
				district: '',
				address: ''
			},
			isEditMode: false,
			editId: null
		}
	},
	onLoad(options) {
		// 检查是否是编辑模式
		if (options && options.mode === 'edit' && options.data) {
			try {
				const addressData = JSON.parse(decodeURIComponent(options.data))
				if (addressData && typeof addressData === 'object') {
					this.isEditMode = true
					this.editId = addressData.id
					this.formData = {
						name: addressData.receiver_name || '',
						phone: addressData.receiver_phone || '',
						province: addressData.province || '',
						city: addressData.city || '',
						district: addressData.district || '',
						address: addressData.address_detail || ''
					}
					// 设置页面标题
					uni.setNavigationBarTitle({
						title: '编辑信息'
					})
				}
			} catch (e) {
				console.error('解析地址数据失败:', e)
				// 解析失败时重置为添加模式
				this.isEditMode = false
				this.editId = null
			}
		}
	},
	computed: {
		selectedRegionText() {
			if (!this.formData) return ''
			const { province, city, district } = this.formData
			if (province && city && district) {
				return `${province} ${city} ${district}`
			}
			return ''
		}
	},
	methods: {
		onRegionChange(e) {
			const val = e.detail.value
			if (val && Array.isArray(val) && val.length >= 3) {
				this.formData.province = val[0] || ''
				this.formData.city = val[1] || ''
				this.formData.district = val[2] || ''
			}
		},
		validateForm() {
			if (!this.formData || typeof this.formData !== 'object') {
				uni.showToast({ title: '表单数据异常', icon: 'none' })
				return false
			}
			if (!this.formData.name || !this.formData.name.trim()) {
				uni.showToast({ title: '请输入联系人姓名', icon: 'none' })
				return false
			}
			if (!this.formData.phone || !this.formData.phone.trim()) {
				uni.showToast({ title: '请输入联系电话', icon: 'none' })
				return false
			}
			// 简单的手机号格式验证
			const phoneReg = /^1[3-9]\d{9}$/
			if (!phoneReg.test(this.formData.phone)) {
				uni.showToast({ title: '联系电话格式不正确', icon: 'none' })
				return false
			}
			if (!this.formData.province || !this.formData.city || !this.formData.district) {
				uni.showToast({ title: '请选择地区', icon: 'none' })
				return false
			}
			if (!this.formData.address || !this.formData.address.trim()) {
				uni.showToast({ title: '请输入详细地址', icon: 'none' })
				return false
			}
			return true
		},
		saveAddress() {
			if (!this.validateForm()) {
				return
			}
			
			uni.showLoading({ title: '保存中...', mask: true })
			
			const user = common.getUser() || {}
			const store_id = user.store_id || (user.store_info && user.store_info.id) || ''
			if (!store_id) {
				uni.hideLoading()
				uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' })
				return
			}
			
			const submitData = {
				store_id,
				receiver_name: (this.formData.name || '').trim(),
				receiver_phone: (this.formData.phone || '').trim(),
				province: this.formData.province || '',
				city: this.formData.city || '',
				district: this.formData.district || '',
				address_detail: (this.formData.address || '').trim()
			}
			
			if (this.isEditMode && this.editId) {
				submitData.id = this.editId
			}
			
			const apiPath = this.isEditMode ? 'address/edit' : 'address/add'
			const successMsg = this.isEditMode ? '更新成功' : '提交成功'
			
			http.request(apiPath, 'POST', submitData).then(() => {
				uni.showToast({
					title: successMsg,
					icon: 'success',
					success: () => {
						setTimeout(() => {
							uni.navigateBack()
						}, 1500)
					}
				})
			}).catch((err) => {
				uni.showToast({
					title: (err && err.message) || '提交失败，请稍后重试',
					icon: 'none'
				})
			}).finally(() => {
				uni.hideLoading()
			})
		}
	}
}
</script>

<style scoped>
.add-address-container {
	width: 100vw;
	min-height: 100vh;
	position: fixed;
	top: 0;
	left: 0;
	background: #f7f9fa;
	overflow: hidden;
	box-sizing: border-box;
}

.address-content {
	width: 100%;
	box-sizing: border-box;
	display: flex;
	flex-direction: column;
	align-items: center;
	padding: 0 30rpx;
}

.address-form {
	display: flex;
	width: 100%;
	flex-direction: column;
	align-items: flex-start;
	gap: 36rpx;
	border-radius: 20rpx;
	background: #FFF;
	box-sizing: border-box;
	margin: 0 auto;
	padding: 30rpx 0;
}

.address-row {
	display: flex;
	width: 100%;
	justify-content: space-between;
	align-items: center;
	padding: 0 30rpx;
	box-sizing: border-box;
	min-height: 60rpx;
	height: 60rpx;
	background: transparent;
}

.divider {
	width: calc(100% - 60rpx);
	height: 1rpx;
	background: #EAEAEA;
	margin: 0 30rpx;
}

.form-label {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
	flex-shrink: 0;
	text-align: left;
	min-width: 100rpx;
}

.form-input {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 400;
	background: transparent;
	border: none;
	outline: none;
	padding: 0;
	margin: 0;
	flex: 1;
	text-align: right;
	box-sizing: border-box;
}

.form-input::placeholder {
	color: #999999;
	font-size: 28rpx;
	font-weight: 400;
	font-family: "PingFang SC";
}

.form-picker-wrapper {
	display: flex;
	align-items: center;
	justify-content: flex-end;
	flex: 1;
}

.form-picker {
	color: #999999;
	font-family: "PingFang SC";
	font-size: 28rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
	flex: 1;
	margin-left: 20rpx;
}

.picker-arrow {
	width: 20rpx;
	height: 20rpx;
	margin-left: 10rpx;
}

.address-scroll {
	width: 100vw;
	height: 100vh;
	box-sizing: border-box;
	overflow: hidden;
	/* 预留底部按钮高度+间距 */
	padding-bottom: 170rpx;
}

.save-btn-fixed {
	position: fixed;
	left: 30rpx;
	right: 30rpx;
	bottom: 80rpx;
	width: calc(100vw - 60rpx);
	height: 90rpx;
	padding: 10rpx 0;
	justify-content: center;
	align-items: center;
	display: flex;
	border-radius: 10rpx;
	background: #03508B;
	color: #fff;
	font-size: 32rpx;
	font-weight: 600;
	z-index: 10;
	box-sizing: border-box;
}
</style>
