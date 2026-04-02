import authSession from '@/src/core/auth/session.js'
import { getRequestConfig } from '@/config/request.js'

function parsePayload(payload) {
  if (typeof payload === 'string') {
    try {
      return JSON.parse(payload)
    } catch (e) {
      return payload
    }
  }
  return payload
}

function resolveBaseURL() {
  const config = getRequestConfig()
  if (config.baseURL) return config.baseURL
  const env = config.env || 'test'
  return (config.baseURLMap && config.baseURLMap[env]) || ''
}

function buildAuthHeader() {
  const config = getRequestConfig()
  const session = authSession.getSession()
  const token = session ? session.token : ''
  return {
    [config.authHeaderName || 'Authorization']: `${config.authScheme || 'bearer'} ${token || ''}`
  }
}

function withAuthData(data = {}) {
  const session = authSession.getSession()
  const payload = { ...(data || {}) }
  if (payload.uid === undefined && session && session.id) {
    payload.uid = session.id
  }
  if (payload.token === undefined && session && session.token) {
    payload.token = session.token
  }
  return payload
}

function normalizeResponse({ statusCode = 0, payload = null, raw = null, networkError = null }) {
  const parsedPayload = parsePayload(payload)
  const businessCode = parsedPayload && typeof parsedPayload === 'object' ? parsedPayload.code : null
  const message = parsedPayload && typeof parsedPayload === 'object'
    ? (parsedPayload.msg || parsedPayload.message || '')
    : (networkError && networkError.errMsg) || ''
  const statusOk = statusCode >= 200 && statusCode < 300
  const businessOk = businessCode === null || businessCode === 0 || businessCode === 200

  return {
    ok: statusOk && businessOk,
    statusCode,
    businessCode,
    message,
    payload: parsedPayload,
    data: parsedPayload && typeof parsedPayload === 'object' ? parsedPayload.data : null,
    raw,
    errorType: networkError ? 'network' : (statusOk ? 'business' : 'http')
  }
}

function requestRaw(apiPath, method = 'GET', data = {}, options = {}) {
  const config = getRequestConfig()
  const payload = options.injectAuth === false ? (data || {}) : withAuthData(data)
  const timeout = options.timeout || config.timeout || 15000

  return new Promise((resolve, reject) => {
    uni.request({
      url: resolveBaseURL() + apiPath,
      method,
      data: payload,
      timeout,
      header: {
        ...buildAuthHeader(),
        ...(options.header || {})
      },
      success(res) {
        const normalized = normalizeResponse({
          statusCode: res.statusCode,
          payload: res.data,
          raw: res
        })
        resolve(normalized)
      },
      fail(error) {
        const normalized = normalizeResponse({
          statusCode: 0,
          payload: null,
          raw: error,
          networkError: error
        })
        reject(normalized)
      }
    })
  })
}

function normalizeUploadResponse(res) {
  const payload = parsePayload(res.data)
  return normalizeResponse({
    statusCode: res.statusCode,
    payload,
    raw: res
  })
}

function uploadFileRequest(apiPath, filePath, name = 'file', formData = {}, options = {}) {
  const config = getRequestConfig()
  const data = options.injectAuth === false ? (formData || {}) : withAuthData(formData)
  const timeout = options.timeout || config.timeout || 15000

  return new Promise((resolve, reject) => {
    uni.uploadFile({
      url: resolveBaseURL() + apiPath,
      filePath,
      name,
      formData: data,
      timeout,
      header: {
        ...buildAuthHeader(),
        ...(options.header || {})
      },
      success(res) {
        resolve(normalizeUploadResponse(res))
      },
      fail(error) {
        reject(normalizeResponse({
          statusCode: 0,
          payload: null,
          raw: error,
          networkError: error
        }))
      }
    })
  })
}

export default {
  request(apiPath, method = 'GET', data = {}, options = {}) {
    return requestRaw(apiPath, method, data, options).then((normalized) => {
      if (normalized.ok) return normalized
      throw normalized
    })
  },

  // legacy callback signature compatible
  send(apiPath, method, data, callback_success = () => {}, callback_fail = () => {}, options = {}) {
    requestRaw(apiPath, method, data, options)
      .then((normalized) => {
        const isHttpOk = normalized.statusCode >= 200 && normalized.statusCode < 300
        if (isHttpOk) {
          callback_success(normalized.payload)
        } else {
          callback_fail(normalized)
        }
      })
      .catch((normalized) => {
        callback_fail(normalized)
      })
  },

  updateTmpFile(apiPath, formData, fileUrl, callback_success = () => {}, callback_fail = () => {}, options = {}) {
    uploadFileRequest(apiPath, fileUrl, 'file', formData, options)
      .then((normalized) => {
        callback_success(normalized.payload)
      })
      .catch((normalized) => {
        callback_fail(normalized)
      })
  },

  // keep legacy signature: (apiPath, method, filePath, data, ...)
  upLoadFile(apiPath, method, filePath, data, callback_success = () => {}, callback_fail = () => {}, options = {}) {
    uploadFileRequest(apiPath, filePath, 'file', data, options)
      .then((normalized) => {
        callback_success(normalized.payload)
      })
      .catch((normalized) => {
        callback_fail(normalized)
      })
  },

  uploadImage(filePath, callback_success = () => {}, callback_fail = () => {}, options = {}) {
    uploadFileRequest('file/uploadImage', filePath, 'image', {}, options)
      .then((normalized) => {
        callback_success(normalized.payload)
      })
      .catch((normalized) => {
        callback_fail(normalized)
      })
  },

  uploadQualification(filePath, callback_success = () => {}, callback_fail = () => {}, options = {}) {
    uploadFileRequest('file/uploadQualification', filePath, 'file', {}, options)
      .then((normalized) => {
        callback_success(normalized.payload)
      })
      .catch((normalized) => {
        callback_fail(normalized)
      })
  }
}
