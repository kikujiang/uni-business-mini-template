export default {
  save_custombar(info) {
    uni.setStorageSync('custombar', info)
  },

  get_custombar() {
    const custombar = uni.getStorageSync('custombar')
    return custombar
  },

  save_statusbar(info) {
    uni.setStorageSync('statusbar', info)
  },

  get_statusbar() {
    const statusbar = uni.getStorageSync('statusbar')
    return statusbar
  }
}
