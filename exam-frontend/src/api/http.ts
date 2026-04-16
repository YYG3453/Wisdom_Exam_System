import axios, { type AxiosError } from 'axios'
import { ElMessage } from 'element-plus'
import { useUserStore } from '@/stores/user'

export type ApiResult<T> = {
  code: number
  message: string
  data: T
  timestamp: number
}

function mapHttpStatusMessage(status?: number): string {
  switch (status) {
    case 400:
      return '请求参数错误（400）'
    case 401:
      return '未认证或登录已过期（401）'
    case 402:
      return '授权或配额不足（402）'
    case 403:
      return '无访问权限（403）'
    case 404:
      return '资源不存在（404）'
    case 500:
      return '服务器内部错误（500）'
    case 502:
      return '上游服务无响应或网关转发失败（502）'
    case 503:
      return '服务暂时不可用（503）'
    default:
      return status ? `HTTP ${status}` : '网络异常'
  }
}

const http = axios.create({
  baseURL: '/api',
  timeout: 20000,
})

http.interceptors.request.use((config) => {
  const user = useUserStore()
  if (user.accessToken) {
    config.headers.Authorization = `Bearer ${user.accessToken}`
  }
  return config
})

http.interceptors.response.use(
  (resp) => {
    const body = resp.data as ApiResult<unknown>
    if (body && typeof body.code === 'number' && body.code !== 200) {
      ElMessage.error(body.message || '请求失败')
      if (body.code === 401) {
        const user = useUserStore()
        user.clear()
        window.location.assign('/login')
      }
      return Promise.reject(body)
    }
    return resp
  },
  (err: AxiosError<{ message?: string; code?: number }>) => {
    const status = err.response?.status
    const serverMsg = err.response?.data?.message
    const text = serverMsg || mapHttpStatusMessage(status)
    ElMessage.error(text)
    if (status === 401) {
      const user = useUserStore()
      user.clear()
      window.location.assign('/login')
    }
    return Promise.reject(err)
  },
)

export default http
