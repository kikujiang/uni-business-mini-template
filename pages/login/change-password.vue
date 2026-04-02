<template>
  <view class="change-password-container">
    <view class="change-password-content">
      <view class="change-password-form">
        <view class="form-row">
          <text class="form-label">账号</text>
          <input v-model="form.account" class="form-input" placeholder="请输入账号" placeholder-style="color:#999999;font-size: 28rpx;" />
        </view>
        <view class="divider"></view>
        <view class="form-row">
          <text class="form-label">新密码</text>
          <input v-model="form.newPassword" type="password" class="form-input" placeholder="请输入新密码" placeholder-style="color:#999999;font-size: 28rpx;" />
        </view>
        <view class="divider"></view>
        <view class="form-row">
          <text class="form-label">确认密码</text>
          <input v-model="form.confirmPassword" type="password" class="form-input" placeholder="请确认新密码" placeholder-style="color:#999999;font-size: 28rpx;" />
        </view>
      </view>
    </view>
    <button class="submit-btn-fixed" @click="submit">提交</button>
    
    <!-- 提示弹窗 -->
    <view v-if="showPopup" class="custom-popup">
      <text class="popup-text">{{ popupMsg }}</text>
    </view>
  </view>
</template>

<script>
import http from '@/common/http.js'
import uCommon from '@/common/u-common.js'

export default {
  data() {
    return {
      form: {
        account: '',
        newPassword: '',
        confirmPassword: ''
      },
      showPopup: false,
      popupMsg: ''
    }
  },
  onLoad() {
    uni.setNavigationBarTitle({
      title: '修改密码'
    });
    
    // 获取当前用户信息，自动填入账号
    const user = uCommon.getUser();
    if (user && user.phone) {
      this.form.account = user.phone;
    }
  },
  methods: {
    submit() {
      // 表单校验
      if (!this.form.account) {
        this.showTip('请输入账号');
        return;
      }
      if (!this.form.newPassword) {
        this.showTip('请输入新密码');
        return;
      }
      if (this.form.newPassword.length < 6) {
        this.showTip('密码长度不能少于6位');
        return;
      }
      if (!this.form.confirmPassword) {
        this.showTip('请确认新密码');
        return;
      }
      if (this.form.newPassword !== this.form.confirmPassword) {
        this.showTip('两次输入的密码不一致');
        return;
      }

      // 组装参数
      const params = {
        phone_number: this.form.account,
        password: this.form.newPassword
      }

      // 调用修改密码接口
      uni.showLoading({ title: '提交中...', mask: true });
      http.send('user/updatePasswordByPhone', 'POST', params, (res) => {
        uni.hideLoading();
        if (res.code === 0) {
          this.showTip('密码修改成功，请重新登录');
          setTimeout(() => {
            // 清空用户登录信息
            uCommon.clear_login();
            // 跳转到登录页面
            uni.reLaunch({ url: '/pages/login/login' });
          }, 1500);
        } else {
          this.showTip(res.msg || '密码修改失败');
        }
      }, (err) => {
        uni.hideLoading();
        this.showTip(err.msg || '网络异常');
      });
    },
    
    showTip(msg) {
      this.popupMsg = msg;
      this.showPopup = true;
      setTimeout(() => {
        this.showPopup = false;
      }, 2000);
    }
  }
}
</script>

<style scoped>
.change-password-container {
  width: 100vw;
  min-height: 100vh;
  background: #f7f9fa;
  box-sizing: border-box;
  padding: 30rpx;
}

.change-password-content {
  width: 100%;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.change-password-form {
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

.form-row {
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

.submit-btn-fixed {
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
</style>
