<template>
  <view class="page-container">
    <view class="content-area">
      <view class="content">
        <view class="custom-html" v-html="privacyContent" @click="bigDetail"></view>
      </view>
    </view>
    <view class="bottom-bar-placeholder"></view>
  </view>
</template>

<script>
import http from '@/common/http.js'
export default {
  data() {
    return {
      privacyContent: ''
    }
  },
  onLoad() {
    this.fetchPrivacy()
  },
  methods: {
    fetchPrivacy() {
      http.send(
        'config/getPrivacy',
        'GET',
        {},
        (res) => {
          if ((res.code === 0 || res.code === 200) && res.data) {
            // 处理图片自适应
            this.privacyContent = res.data.replace(/<img/gi, '<img class=\"maximg\" ');
          } else {
            this.privacyContent = '<p>未获取到隐私协议内容</p>'
          }
        },
        (err) => {
          this.privacyContent = '<p>获取隐私协议失败</p>'
        }
      )
    },
    bigDetail(e) {
      let contentimg = this.privacyContent;
      let imgs = contentimg.match(/<img[^>]+>/g);
      let arrImg = [];
      if (imgs) {
        for (var i = 0; i < imgs.length; i++) {
          imgs[i].replace(/<img[^>]*src=['\"]([^'\"]+)[^>]*>/gi, function(match, capture) {
            arrImg.push(capture)
          })
        }
        if (arrImg.length > 0) {
          uni.previewImage({
            urls: arrImg
          })
        }
      }
    }
  }
}
</script>

<style scoped>
.page-container {
  display: flex;
  flex-direction: column;
  height: 100vh;
  background: #fff;
}
.content-area {
  flex: 1;
  overflow-y: auto;
}
.content{
  display: flex;
  margin: 20rpx 30rpx 0 30rpx;
}
.bottom-bar-placeholder {
  height: 80rpx;
  flex-shrink: 0;
}
.custom-html {
  white-space: pre-wrap;
  word-break: break-all;
}
.custom-html>>>img {
  max-width: 100% !important;
}
.maximg {
  max-width: 100%;
}
.privacy-loading {
  text-align: center;
  color: #888;
  margin-top: 200rpx;
}
</style> 