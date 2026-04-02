<style lang="scss">
	/* 注意要写在第一行，同时给style标签加入lang="scss"属性 */
	@import "@/uni_modules/uview-ui/index.scss";

	.uni-tabbar {
		height: 120rpx;
	}
</style>

<script>
	import u_storage from '@/src/core/storage/ui-metrics.js'
	import http from '@/src/core/request/index.js'
	export default {
		globalData: {
			config: null,
			//这个用来做带入使用，省的传来传去了
			navigatCurrentProject: null
		},
		onLaunch: function() {
			console.log('App Launch')
			this.initStatusBar()
			this.fetchConfig()
		},
		onShow: function() {
			console.log('App Show')
		},
		onHide: function() {
			console.log('App Hide')
		},
		methods: {
			initStatusBar() {
				let me = this
				uni.getSystemInfo({
					success: function(e) {
						let StatusBar = 0
						let CustomBar = 0
						// #ifdef MP-WEIXIN
						StatusBar = e.statusBarHeight;
						let custom = wx.getMenuButtonBoundingClientRect();
						// Vue.prototype.Custom = custom;
						CustomBar = custom.bottom + custom.top - e.statusBarHeight;
						// #endif   

						u_storage.save_custombar(CustomBar)
						u_storage.save_statusbar(StatusBar)
					}
				})
			},
			
			/**
			 * 获取配置信息
			 */
			fetchConfig() {
				// let me = this
				// http.send('api/system-setting', 'GET', {}, (res) => {
				// 	if (res.code == 0) {
				// 		me.globalData.config = res.data
				// 	}
				// })
			}
		}

	}
</script>
