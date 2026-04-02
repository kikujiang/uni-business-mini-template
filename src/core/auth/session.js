import { STORAGE_KEYS } from '@/constants/storage.js'

function normalizeSession(input = {}) {
  if (!input || typeof input !== 'object') return null
  const session = {
    id: input.id || input.uid || '',
    token: input.token || '',
    role: typeof input.role === 'undefined' ? null : input.role
  }
  return session.token ? session : null
}

function getStorageObject(key) {
  const value = uni.getStorageSync(key)
  return value && typeof value === 'object' ? value : null
}

function clearLegacySessionKeys() {
  uni.removeStorageSync(STORAGE_KEYS.LEGACY_LOGIN_INFO)
  uni.removeStorageSync(STORAGE_KEYS.LEGACY_LOGIN_USER)
  uni.setStorageSync(STORAGE_KEYS.LEGACY_UID, '')
  uni.setStorageSync(STORAGE_KEYS.LEGACY_TOKEN, '')
}

export default {
  setSession(session, options = {}) {
    const normalized = normalizeSession(session)
    const { syncLegacy = true } = options

    if (!normalized) {
      this.clearSession()
      return null
    }

    uni.setStorageSync(STORAGE_KEYS.SESSION, normalized)
    if (syncLegacy) {
      uni.setStorageSync(STORAGE_KEYS.LEGACY_LOGIN_INFO, normalized)
    }
    return normalized
  },

  getSession() {
    const primary = getStorageObject(STORAGE_KEYS.SESSION)
    const normalizedPrimary = normalizeSession(primary)
    if (normalizedPrimary) return normalizedPrimary

    const legacyLoginInfo = getStorageObject(STORAGE_KEYS.LEGACY_LOGIN_INFO)
    const normalizedLegacy = normalizeSession(legacyLoginInfo)
    if (normalizedLegacy) {
      uni.setStorageSync(STORAGE_KEYS.SESSION, normalizedLegacy)
      return normalizedLegacy
    }

    const legacyLoginUser = getStorageObject(STORAGE_KEYS.LEGACY_LOGIN_USER)
    const normalizedLoginUser = normalizeSession(legacyLoginUser)
    if (normalizedLoginUser) {
      uni.setStorageSync(STORAGE_KEYS.SESSION, normalizedLoginUser)
      return normalizedLoginUser
    }

    return null
  },

  clearSession() {
    uni.removeStorageSync(STORAGE_KEYS.SESSION)
    uni.removeStorageSync(STORAGE_KEYS.USER)
    uni.removeStorageSync(STORAGE_KEYS.LEGACY_USER_INFO)
    clearLegacySessionKeys()
  },

  setUser(user, options = {}) {
    const userData = user && typeof user === 'object' ? user : null
    const { syncLegacy = true } = options
    if (!userData) return null

    uni.setStorageSync(STORAGE_KEYS.USER, userData)
    if (syncLegacy) {
      uni.setStorageSync(STORAGE_KEYS.LEGACY_USER_INFO, userData)
    }
    return userData
  },

  getUser() {
    const user = getStorageObject(STORAGE_KEYS.USER)
    if (user) return user

    const legacyUser = getStorageObject(STORAGE_KEYS.LEGACY_USER_INFO)
    if (legacyUser) {
      uni.setStorageSync(STORAGE_KEYS.USER, legacyUser)
      return legacyUser
    }
    return null
  },

  isLoggedIn() {
    return !!this.getSession()
  },

  getUser_id() {
    const session = this.getSession()
    return session ? session.id : null
  },

  getUser_token() {
    const session = this.getSession()
    return session ? session.token : null
  },

  get_user_role() {
    const session = this.getSession()
    if (session && session.role !== null && typeof session.role !== 'undefined') {
      return session.role
    }
    const user = this.getUser()
    return user && typeof user.role !== 'undefined' ? user.role : null
  },

  is_role_agent() {
    const role = this.get_user_role()
    return role === 1 || role === '1'
  },

  is_role_store_stock_clerk() {
    const role = this.get_user_role()
    return role === 0 || role === '0'
  },

  getLoginInfo() {
    return this.getSession()
  },

  // legacy aliases
  is_login() {
    return this.isLoggedIn()
  },

  clear_login() {
    this.clearSession()
  }
}
