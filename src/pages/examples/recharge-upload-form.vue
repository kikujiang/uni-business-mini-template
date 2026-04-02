<template>
	<view class="recharge-container">
		<view class="content-wrapper">
			<!-- 充值信息卡片 -->
			<view class="recharge-card">
				<!-- 对公转账账户 -->
				<view class="form-row">
					<text class="form-label">对公转账账户</text>
					<input v-model="formData.account_name" class="form-input" placeholder="请输入转账账户名称"
						placeholder-style="color:#999999;font-size: 28rpx;" maxlength="100" />
				</view>
				<view class="divider"></view>

				<!-- 开户银行 -->
				<view class="form-row">
					<text class="form-label">开户银行</text>
					<view class="bank-info-container">
						<view v-for="(line, index) in bankLines" :key="index" class="bank-line">
							{{ line }}
						</view>
					</view>
				</view>
				<view class="divider"></view>

				<!-- 银行账号 -->
				<view class="form-row">
					<text class="form-label">银行账号</text>
					<input v-model="formData.bank_account" class="form-input" placeholder="请输入银行账号"
						placeholder-style="color:#999999;font-size: 28rpx;" type="number" maxlength="30" />
				</view>
				<view class="divider"></view>

				<!-- 代理商二维码 -->
				<view class="form-section" v-if="formData.agent_img">
					<text class="section-title">收款二维码(小额支付)</text>
					<view class="image-list">
						<image :src="formData.agent_img" class="img-item" mode="aspectFill" @click="previewAgentImg" />
					</view>
				</view>

				<view class="divider"></view>

				<!-- 转账凭证 -->
				<view class="form-section">
					<text class="section-title">对公转账后，请上传回执凭证</text>

					<view class="image-list">
						<view v-if="transferImage" class="img-item">
							<image :src="transferImage" class="product-img" mode="aspectFill" @click="previewImg" />
							<image class="img-delete" src="/static/store/category_close.png" @click="removeImg"
								mode="widthFix" />
						</view>
						<view v-else class="img-item add-item" @click="chooseImg">
							<view class="add-plus">+</view>
						</view>
					</view>
				</view>


			</view>
		</view>

		<!-- 底部提交按钮 -->
		<view class="bottom-bar">
			<button class="submit-btn" @click="submitRecharge">提交</button>
		</view>
	</view>
</template>

<script>
import http from '@/src/core/request/index.js'
import uCommon from '@/src/core/auth/session.js'

export default {
	data() {
		return {
			formData: {
				account_name: '',
				bank_name: '',
				bank_account: '',
				amount: ''
			},
			transferImage: '' // 单张转账凭证图片
		}
	},
	computed: {
		bankLines() {
			if (!this.formData.bank_name) return [];
			console.log('原始银行信息:', this.formData.bank_name);
			console.log('银行信息字符码:', this.formData.bank_name.split('').map(c => c.charCodeAt(0)));
			// 尝试多种换行符分割
			let lines = this.formData.bank_name
				.replace(/\\n/g, '\n')  // 转换转义的\n为真正的换行符
				.split(/[\n\r]/);       // 分割\n和\r
			console.log('分割后的行数:', lines);
			return lines.filter(line => line.trim() !== '');
		}
	},
	onLoad() {
		this.fetchBankInfo()
	},
	methods: {
		fetchBankInfo() {
			// 获取用户信息
			const user = uCommon.getUser() || {}
			const store_id = user.store_id || (user.store_info && user.store_info.id) || ''
			if (!store_id) {
				uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' })
				return
			}

			// 调用银行信息接口
			http.request('store/getPublicBankInfo', 'GET', { store_id }).then((res) => {
				const data = res.data || {}
				// 填充银行信息
				this.formData.account_name = data.public_account_name || ''
				this.formData.bank_name = data.bank_name || ''
				this.formData.bank_account = data.bank_account_number || ''
				this.formData.agent_img = data.agent_img || ''
			}).catch((err) => {
				console.log('获取银行信息失败:', err)
			})
		},
		chooseImg() {
			if (this.transferImage) {
				uni.showToast({ title: '已有图片，请先删除', icon: 'none' });
				return;
			}
			uni.chooseImage({
				count: 1,
				success: (res) => {
					if (res.tempFilePaths && res.tempFilePaths.length > 0) {
						const filePath = res.tempFilePaths[0];
						uni.showLoading({ title: '上传中...' });
						http.uploadImage(filePath, (data) => {
							uni.hideLoading();
							let url = (data.data && data.data.file_url) || data.file_url || data.url || '';
							console.log('图片url:', url);
							if (url) {
								this.transferImage = url;
							} else {
								uni.showToast({ title: '上传失败', icon: 'none' });
							}
						}, (err) => {
							uni.hideLoading();
							uni.showToast({ title: '上传失败', icon: 'none' });
						});
					}
				}
			});
		},
		removeImg() {
			this.transferImage = '';
		},
		previewImg() {
			if (this.transferImage) {
				uni.previewImage({
					current: this.transferImage,
					urls: [this.transferImage]
				});
			}
		},
		previewAgentImg() {
			let agent_img = this.formData.agent_img
			if (agent_img) {
				uni.previewImage({
					current: agent_img,
					urls: [agent_img]
				});
			}
		},
		validateForm() {
			if (!this.formData.account_name || !this.formData.account_name.trim()) {
				uni.showToast({ title: '请输入对公转账账户', icon: 'none' });
				return false;
			}
			if (!this.formData.bank_name || !this.formData.bank_name.trim()) {
				uni.showToast({ title: '请输入开户银行', icon: 'none' });
				return false;
			}
			if (!this.formData.bank_account || !this.formData.bank_account.trim()) {
				uni.showToast({ title: '请输入银行账号', icon: 'none' });
				return false;
			}
			if (!this.transferImage || !this.transferImage.trim()) {
				uni.showToast({ title: '请上传转账凭证', icon: 'none' });
				return false;
			}
			return true;
		},
		submitRecharge() {
			if (!this.validateForm()) {
				return;
			}

			// 显示加载中
			uni.showLoading({ title: '提交中...', mask: true });

			// 获取用户信息
			const user = uCommon.getUser() || {}
			const store_id = user.store_id || (user.store_info && user.store_info.id) || ''
			if (!store_id) {
				uni.hideLoading()
				uni.showToast({ title: '缺少组织信息，请重新登录', icon: 'none' })
				return
			}

			// 组装提交数据
			const submitData = {
				store_id,
				public_account_name: this.formData.account_name.trim(),
				bank_name: this.formData.bank_name.trim(),
				bank_account_number: this.formData.bank_account.trim(),
				image: this.transferImage
			}

			// 调用提交接口
			http.request('store/uploadTransferRecord', 'POST', submitData).then(() => {
				uni.hideLoading()
				uni.showToast({
					title: '申请提交成功',
					icon: 'success',
					success: () => {
						setTimeout(() => {
							uni.navigateBack()
						}, 1500)
					}
				})
			}).catch((err) => {
				uni.hideLoading()
				uni.showToast({ title: (err && err.message) || '提交失败', icon: 'none' })
			})
		}
	}
}
</script>

<style scoped>
.recharge-container {
	width: 100%;
	min-height: 100vh;
	background: #f7f9fa;
	display: flex;
	flex-direction: column;
	padding-bottom: 160rpx;
	/* 为底部按钮留出空间 */
	box-sizing: border-box;
}

.content-wrapper {
	flex: 1;
	padding: 30rpx;
}

.recharge-card {
	background: #fff;
	border-radius: 20rpx;
	box-shadow: 0 2rpx 8rpx 0 #eaf6ff;
	padding: 30rpx;
}

.form-row {
	display: flex;
	justify-content: space-between;
	align-items: center;
	padding: 30rpx 0;
	min-height: 60rpx;
}

.form-label {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
	flex-shrink: 0;
	min-width: 120rpx;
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

.form-textarea-right {
	flex: 1;
	min-height: 60rpx;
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
	margin-left: 40rpx;
	text-align: right;
	box-sizing: border-box;
	line-height: 40rpx;
}

.form-textarea-right::placeholder {
	color: #999999;
	font-size: 28rpx;
	font-weight: 400;
	font-family: "PingFang SC";
}

.bank-info-container {
	flex: 1;
	margin-left: 40rpx;
	text-align: right;
}

.bank-line {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 400;
	line-height: 40rpx;
	text-align: right;
}

.divider {
	width: 100%;
	height: 1rpx;
	background: #EAEAEA;
	margin: 0;
}

.form-section {
	padding: 30rpx 0;
}

.section-title {
	color: #28282c;
	font-family: "PingFang SC";
	font-size: 30rpx;
	font-style: normal;
	font-weight: 400;
	line-height: normal;
	margin-bottom: 30rpx;
}

.image-list {
	margin-top: 10rpx;
	display: flex;
	flex-direction: row;
	align-items: center;
}

.img-item {
	width: 180rpx;
	height: 180rpx;
	border-radius: 12rpx;
	background: #f5f7f9;
	margin-right: 24rpx;
	position: relative;
	overflow: hidden;
	display: flex;
	align-items: center;
	justify-content: center;
}

.product-img {
	width: 100%;
	height: 100%;
	object-fit: cover;
	display: block;
	border-radius: 12rpx;
}

.img-delete {
	position: absolute;
	top: 10rpx;
	right: 10rpx;
	width: 36rpx;
	height: 36rpx;
	z-index: 2;
}

.add-item {
	background: #f5f7f9;
	border: 2rpx dashed #d2e0f1;
	justify-content: center;
	align-items: center;
}

.add-plus {
	font-size: 80rpx;
	color: #d2e0f1;
	text-align: center;
	line-height: 180rpx;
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

.submit-btn {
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
