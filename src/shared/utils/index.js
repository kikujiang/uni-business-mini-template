export default {

	/* 时间戳格式化 带 时 分 秒 */
	timestampToTime(timestamp) {
		let date = new Date(timestamp * 1000); //时间戳为10位需*1000，时间戳为13位的话不需乘1000
		let Y = date.getFullYear() + '-';
		let M = (date.getMonth() + 1 < 10 ? '0' + (date.getMonth() + 1) : date.getMonth() + 1) + '-';
		let D = (date.getDate() < 10 ? '0' + date.getDate() : date.getDate()) + ' ';
		let h = (date.getHours() < 10 ? '0' + date.getHours() : date.getHours()) + ':';
		let m = (date.getMinutes() < 10 ? '0' + date.getMinutes() : date.getMinutes()) + ':';
		let s = (date.getSeconds() < 10 ? '0' + date.getSeconds() : date.getSeconds());
		return Y + M + D + h + m + s;
	},
	/* 时间戳格式化 带 时 分 秒 */
	timestampToTime2(timestamp) {
		let date = new Date(timestamp * 1000); //时间戳为10位需*1000，时间戳为13位的话不需乘1000
		let Y = date.getFullYear() + '-';
		let M = (date.getMonth() + 1 < 10 ? '0' + (date.getMonth() + 1) : date.getMonth() + 1) + '-';
		let D = (date.getDate() < 10 ? '0' + date.getDate() : date.getDate()) + ' ';
		let h = (date.getHours() < 10 ? '0' + date.getHours() : date.getHours()) + ':';
		let m = (date.getMinutes() < 10 ? '0' + date.getMinutes() : date.getMinutes());
		return Y + M + D + h + m;
	},
	
	/* 时间戳格式化 带 时 分 秒 */
	timestampToHMTime(timestamp) {
		let date = new Date(timestamp * 1000); //时间戳为10位需*1000，时间戳为13位的话不需乘1000
		let h = (date.getHours() < 10 ? '0' + date.getHours() : date.getHours()) + ':';
		let m = (date.getMinutes() < 10 ? '0' + date.getMinutes() : date.getMinutes()) + ':';
		return  h + m;
	},

	/* 时间戳格式化 不带 时 分 秒   */
	timestampToTimeDate(timestamp) {
		let date = new Date(timestamp); //时间戳为10位需*1000，时间戳为13位的话不需乘1000
		let Y = date.getFullYear() + '-';
		let M = (date.getMonth() + 1 < 10 ? '0' + (date.getMonth() + 1) : date.getMonth() + 1) + '-';
		let D = (date.getDate() < 10 ? '0' + (date.getDate()) : date.getDate()) + ' ';
		return Y + M + D;
	},
	
	timestampToCurTimeDate() {
		let date = new Date(); //时间戳为10位需*1000，时间戳为13位的话不需乘1000
		let Y = date.getFullYear() + '-';
		let M = (date.getMonth() + 1 < 10 ? '0' + (date.getMonth() + 1) : date.getMonth() + 1) + '-';
		let D = (date.getDate() < 10 ? '0' + (date.getDate()) : date.getDate()) + ' ';
		return Y + M + D;
	},

	/**
	 * @param startDate  开始日期 yyyy-MM-dd
	 * @param enDate  结束日期 yyyy-MM-dd
	 * @returns {number} 两日期相差的天数
	 */
	getDaysBetween(startDate, enDate) {
		const sDate = Date.parse(startDate)
		const eDate = Date.parse(enDate)
		if (sDate > eDate) {
			return 0
		}
		if (sDate === eDate) {
			return 1
		}
		const days = (eDate - sDate) / (1 * 24 * 60 * 60 * 1000)
		return days
	},
	/* 时间戳格式化 不带 年  */
	timestampToTimeMonthDay(timestamp) {
		let date = new Date(timestamp * 1000); //时间戳为10位需*1000，时间戳为13位的话不需乘1000
		let Y = date.getFullYear() + '-';
		let M = (date.getMonth() + 1 < 10 ? '0' + (date.getMonth() + 1) : date.getMonth() + 1) + '-';
		let D = date.getDate() + ' ';
		return M + D;
	},
	/* 时间戳格式化 年 月 日  */
	timestampToTimeYearMonthDay(timestamp) {
		let date = new Date(timestamp * 1000); //时间戳为10位需*1000，时间戳为13位的话不需乘1000
		let Y = date.getFullYear() + '年';
		let M = (date.getMonth() + 1 < 10 ? '0' + (date.getMonth() + 1) : date.getMonth() + 1) + '月';
		let D = date.getDate() + '日';
		return Y + M + D;
	},
	/* 2022-01-06 转为 01月06日 */
	changeFormaterToFormatr(date) {
		const timeStap = Date.parse(date)
		let sDate = new Date(timeStap);
		let Y = date.getFullYear() + '-';
		let M = (sDate.getMonth() + 1 < 10 ? '0' + (sDate.getMonth() + 1) : sDate.getMonth() + 1) + '-';
		let D = sDate.getDate();
		return Y + M + D;
	},

	/* 字符串 2022-08-22 12:00:06 转时间戳 */
	getStampFromDateStr(dateStr) {
		 dateStr = dateStr.substring(0,19);
		dateStr = dateStr.replace(/-/g,'/');
		var miilSec = new Date(dateStr).getTime();
		return miilSec / 1000
	},
	
	getStampFromDateStr1(dateStr) {
		var miilSec = new Date(dateStr).getTime();
		return miilSec 
	},
	
	formatTime(dateStr){
		if (dateStr.length < 12) {
			return dateStr+'00:00:00'
		}
		return dateStr
	},
	getMatchState(applyBegin,applyEnd,gameBegin,gameEnd) {
		if (applyBegin && applyEnd && gameBegin && gameEnd) {
			const timestamp = new Date().getTime()/1000;
			// 0 未开始 1 报名中 2 待开赛 3 比赛中 4 已结束
			if (timestamp<applyBegin) {
				return 0 
			}
			if (timestamp>applyBegin && timestamp<applyEnd) {
				return 1 
			}
			if (timestamp>applyEnd && timestamp<gameBegin) {
				return 2 
			}
			if (timestamp>gameBegin && timestamp<gameEnd) {
				return 3
			}
			if (timestamp>gameEnd) {
				return 4
			}
			
		}
		return -1
	},
	
	getMatchLeft(leftTime){
		console.log('left-',leftTime)
		if (leftTime<=60) {
			return parseInt(leftTime)+'秒'
		} else if(leftTime>60 && leftTime<=60*60) {
			return parseInt(leftTime/60)+'分'+parseInt(leftTime%60)+'秒'
		} else {
			let hour = leftTime/3600
			let mine = leftTime%3600
			return parseInt(hour)+'小时'+parseInt(mine/60)+'分'+parseInt(mine%60)+'秒'
		}
	},

	/**
	 * 将字符串按指定分隔符转换为数组
	 * @param {string} str - 要转换的字符串
	 * @param {string} delimiter - 分隔符
	 * @returns {Array<string>} - 转换后的数组
	 */
	stringToArray(str, delimiter = "") {
	    return str.split(delimiter);
	},
	
	/**
	 * 判断字符串是否包含指定的字符集合（不要求连续）
	 * @param {string} str - 要检查的字符串
	 * @param {Array<string>} chars - 要检查的字符集合
	 * @returns {boolean} - 如果字符串包含所有指定的字符，则返回 true；否则返回 false
	 */
	containsAllChars(str, chars) {
	    return chars.every(char => str.includes(char));
	},
	
	/**
	 * 根据值获取对应的键
	 * @param {Object} obj - 要查询的对象
	 * @param {string} value - 要查找的值
	 * @returns {string|null} - 对应的键，如果未找到则返回 null
	 */
	getKeyByValue(obj, value) {
	    for (let key in obj) {
			//转化成数组
			let arr_value = this.stringToArray(obj[key])
			
			if(this.containsAllChars(value,arr_value)){
				return key
			}
	    }
	    return null;
	},

	/**
	 * 预览文件（图片或文档）
	 * @param {Object} fileInfo - 文件信息对象
	 * @param {string} fileInfo.file_url - 文件URL
	 * @param {string} fileInfo.file_type - 文件类型
	 * @param {Function} showToast - 显示提示消息的方法
	 */
	previewFile(fileInfo, showToast) {
		if (!fileInfo.file_url) {
			if (showToast) {
				showToast({ type: 'warning', message: '暂无文件可查看' });
			}
			return;
		}

		const fileType = fileInfo.file_type ? fileInfo.file_type.toLowerCase() : '';
		const isImage = ['jpg', 'jpeg', 'png', 'gif'].includes(fileType);

		if (isImage) {
			// 图片文件直接预览
			uni.previewImage({
				urls: [fileInfo.file_url],
				current: 0
			});
		} else {
			// 文档文件下载后打开
			uni.showLoading({ title: '加载中...', mask: true });
			
			uni.downloadFile({
				url: fileInfo.file_url,
				success: (res) => {
					uni.hideLoading();
					if (res.statusCode === 200) {
						uni.openDocument({
							filePath: res.tempFilePath,
							showMenu: true,
							success: () => {
								console.log('文档打开成功');
							},
							fail: (err) => {
								console.error('文档打开失败：', err);
								if (showToast) {
									showToast({ 
										type: 'error', 
										message: '当前文件无法打开' 
									});
								}
							}
						});
					} else {
						if (showToast) {
							showToast({ type: 'error', message: '文件下载失败' });
						}
					}
				},
				fail: (err) => {
					uni.hideLoading();
					console.error('文件下载失败：', err);
					if (showToast) {
						showToast({ type: 'error', message: '文件下载失败' });
					}
				}
			});
		}
	}
}
