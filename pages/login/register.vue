<template>
  <view class="register-container">
    <scroll-view class="register-scroll" scroll-y>
      <view class="register-content">
        <view class="register-form">
          <view class="register-row">
            <text class="form-label">单位名称</text>
            <input v-model="form.company" class="form-input" placeholder="请输入单位名称" placeholder-style="color:#999999;font-size: 28rpx;" />
          </view>
          <view class="divider"></view>
          <view class="register-row">
            <text class="form-label">单位类型</text>
            <picker :range="companyTypes" :value="form.companyType" @change="onCompanyTypeChange">
              <view class="form-picker-wrapper">
                <view class="form-picker">{{ form.companyType !== null ? companyTypes[form.companyType] : '请选择单位类型' }}</view>
                <image src="/static/arrow_down.png" class="picker-arrow" mode="widthFix"></image>
              </view>
            </picker>
          </view>
          <view class="divider"></view>
          <view class="register-row">
            <text class="form-label">姓名</text>
            <input v-model="form.name" class="form-input" placeholder="请输入姓名" placeholder-style="color:#999999;font-size: 28rpx;" />
          </view>
          <view class="divider"></view>
          <view class="register-row">
            <text class="form-label">性别</text>
            <view class="row-right">
              <u-radio-group :size="15" v-model="form.gender" class="gender-radio-group" placement="row">
                <u-radio :size="14" :labelSize="14" :customStyle="{marginRight: '30rpx'}" label="男" name="男"></u-radio>
                <u-radio :size="14" :labelSize="14" :customStyle="{marginLeft: '30rpx'}" label="女" name="女"></u-radio>
              </u-radio-group>
            </view>
          </view>
          <view class="divider"></view>
          <view class="register-row">
            <text class="form-label">职位</text>
            <input v-model="form.position" class="form-input" placeholder="请输入职位" placeholder-style="color:#999999;font-size: 28rpx;" />
          </view>
          <view class="divider"></view>
          <view class="register-row">
            <text class="form-label">手机号</text>
            <input v-model="form.phone" class="form-input" placeholder="请输入手机号" placeholder-style="color:#999999;font-size: 28rpx;" />
          </view>
          <view class="divider"></view>
          <view class="register-row">
            <text class="form-label">所在地区</text>
            <picker mode="region" @change="onRegionChange">
              <view class="form-picker-wrapper">
                <view class="form-picker">
                  {{ form.province ? form.province + ' ' + form.city + ' ' + form.district : '请选择地区' }}
                </view>
                <image src="/static/arrow_down.png" class="picker-arrow" mode="widthFix"></image>
              </view>
            </picker>
          </view>
          <view class="divider"></view>
          <view class="register-row">
            <text class="form-label">详细地址</text>
            <input v-model="form.address" class="form-input" placeholder="请输入详细地址" placeholder-style="color:#999999;font-size: 28rpx;" />
          </view>
        </view>
        <view style="height:40rpx;"></view>
      </view>
    </scroll-view>
    <button class="register-btn-fixed" @click="submit">提交</button>
    <view v-if="showPopup" class="custom-popup">
      <text class="popup-text">{{ popupMsg }}</text>
    </view>
    <u-popup :show="showSuccess" mode="center" @close="showSuccess=false">
      <view class="popup-content success-popup-content">
        <text class="success-popup-text">您已成功提交会员注册信息\n请耐心等待审核</text>
      </view>
    </u-popup>
  </view>
</template>

<script>
import http from '@/common/http.js'
export default {
  data() {
    return {
      form: {
        company: '',
        companyType: null,
        name: '',
        gender: '男',
        position: '',
        phone: '',
        province: '',
        city: '',
        district: '',
        address: ''
      },
      companyTypes: ['门店', '代理商'],
      genders: [
        { label: '男', value: '男' },
        { label: '女', value: '女' }
      ],
      areaArray: [], // 省市区选择器数据
      showSuccess: false,
      showPopup: false,
      popupMsg: ''
    }
  },
  methods: {
    submit() {
      // 表单校验
      if (!this.form.company) {
        this.showTip('请输入单位名称'); return;
      }
      if (this.form.companyType === null) {
        this.showTip('请选择单位类型'); return;
      }
      if (!this.form.name) {
        this.showTip('请填写姓名'); return;
      }
      if (!this.form.position) {
        this.showTip('请填写职位'); return;
      }
      if (!this.form.phone) {
        this.showTip('请输入手机号'); return;
      }
      if (!this.form.province || !this.form.city || !this.form.district) {
        this.showTip('请选择所在地区'); return;
      }
      if (!this.form.address) {
        this.showTip('请填写详细地址'); return;
      }
      // 组装参数
      const params = {
        unit_name: this.form.company,
        unit_type: this.companyTypes[this.form.companyType],
        name: this.form.name,
        gender: this.form.gender,
        position: this.form.position,
        phone_number: this.form.phone,
        province: this.form.province,
        city: this.form.city,
        district: this.form.district,
        detailed_address: this.form.address
      }
      // 调用注册接口
      http.send('user/register', 'POST', params, (res) => {
        if (res.code === 0) {
          this.showSuccess = true;
          setTimeout(() => {
            uni.reLaunch({ url: '/pages/login/login' });
          }, 1000);
        } else {
          this.showTip(res.msg || '注册失败');
        }
      }, (err) => {
        this.showTip(err.msg || '网络异常');
      })
    },
    showTip(msg) {
      this.popupMsg = msg;
      this.showPopup = true;
      setTimeout(() => {
        this.showPopup = false;
      }, 2000);
    },
    onRegionChange(e) {
      const val = e.detail.value;
      this.form.province = val[0];
      this.form.city = val[1];
      this.form.district = val[2];
    },
    onCompanyTypeChange(e) {
      this.form.companyType = e.detail.value;
    }
  }
}
</script>

<style scoped>
.register-container {
  width: 100vw;
  min-height: 100vh;
  position: fixed;
  top: 0;
  left: 0;
  background: #f7f9fa;
  overflow: hidden;
  
  box-sizing: border-box;
}
.register-title {
  color: #17425d;
  font-size: 36rpx;
  font-weight: bold;
  text-align: center;
  margin-top: 80rpx;
  z-index: 1;
}
.register-content {
  width: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 0 30rpx;
}
.register-form {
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
.register-form input, .picker {
  width: 100%;
  height: 80rpx;
  margin-bottom: 0;
  font-size: 30sp;
  background: none;
}
.register-radio {
  display: flex;
  align-items: center;
  margin-bottom: 30rpx;
}
.register-btn-fixed {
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
.popup-content {
  padding: 40rpx;
  text-align: center;
}
.register-row {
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
.register-scroll {
  width: 100vw;
  height: 100vh;
  box-sizing: border-box;
  overflow: hidden;
  /* 预留底部按钮高度+间距 */
  padding-bottom: 170rpx;
}
.row-right {
  display: flex;
  justify-content: flex-end;
  align-items: center;
}
.gender-radio-group {
  display: flex;
  align-items: center;
  justify-content: flex-end;
}
::v-deep .u-radio {
  margin: 0 15rpx !important;
}
::v-deep .u-radio__label {
  color: #999999 !important;
  font-size: 28rpx !important;
}
.custom-popup {
  position: fixed;
  top: 40%;
  left: 50%;
  transform: translate(-50%, -50%);
  display: inline-flex;
  padding: 33rpx 30rpx;
  justify-content: center;
  align-items: center;
  gap: 10rpx;
  border-radius: 20rpx;
  background: #000000cc;
  z-index: 9999;
  min-width: 400rpx;
  max-width: 80vw;
}
.popup-text {
  color: #fff;
  text-align: center;
  font-family: "PingFang SC";
  font-size: 30rpx;
  font-style: normal;
  font-weight: 600;
  line-height: normal;
}
.success-popup-content {
  padding: 60rpx 40rpx 40rpx 40rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
}
.success-popup-text {
  color: #03508B;
  font-size: 34rpx;
  font-weight: 600;
  text-align: center;
  line-height: 1.7;
  margin-bottom: 40rpx;
  white-space: pre-line;
}
</style> 