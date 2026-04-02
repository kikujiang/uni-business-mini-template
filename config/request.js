import { STORAGE_KEYS } from '@/constants/storage.js'

const DEFAULT_REQUEST_CONFIG = {
  // 可选: local / test / staging / prod
  env: 'test',
  baseURLMap: {
    local: '__API_BASE_URL_LOCAL__',
    test: '__API_BASE_URL_TEST__',
    staging: '__API_BASE_URL_STAGING__',
    prod: '__API_BASE_URL_PROD__'
  },
  timeout: 15000,
  authHeaderName: 'Authorization',
  authScheme: 'bearer'
}

function readStorageConfig() {
  try {
    const config = uni.getStorageSync(STORAGE_KEYS.REQUEST_CONFIG)
    return config && typeof config === 'object' ? config : {}
  } catch (e) {
    return {}
  }
}

function readGlobalConfig() {
  if (typeof globalThis === 'undefined') return {}
  const config = globalThis.__APP_REQUEST_CONFIG__
  return config && typeof config === 'object' ? config : {}
}

export function getRequestConfig() {
  const storageConfig = readStorageConfig()
  const globalConfig = readGlobalConfig()
  return {
    ...DEFAULT_REQUEST_CONFIG,
    ...storageConfig,
    ...globalConfig,
    baseURLMap: {
      ...DEFAULT_REQUEST_CONFIG.baseURLMap,
      ...(storageConfig.baseURLMap || {}),
      ...(globalConfig.baseURLMap || {})
    }
  }
}

export function setRequestConfig(config = {}) {
  if (!config || typeof config !== 'object') return
  const merged = {
    ...getRequestConfig(),
    ...config,
    baseURLMap: {
      ...getRequestConfig().baseURLMap,
      ...(config.baseURLMap || {})
    }
  }
  uni.setStorageSync(STORAGE_KEYS.REQUEST_CONFIG, merged)
}
