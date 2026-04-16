import http, { type ApiResult } from './http'

export type LoginResponse = {
  accessToken: string
  refreshToken: string
  expiresIn: number
  user: {
    id: number
    username: string
    realName: string
    roleId: number
    roleCode: string
  }
}

export async function login(username: string, password: string) {
  const { data } = await http.post<ApiResult<LoginResponse>>('/auth/login', { username, password })
  return data.data
}

export async function register(payload: {
  username: string
  password: string
  realName?: string
}) {
  const { data } = await http.post<ApiResult<LoginResponse>>('/auth/register', payload)
  return data.data
}
