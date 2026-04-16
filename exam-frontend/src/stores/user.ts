import { defineStore } from 'pinia'
import { ref, computed } from 'vue'

export const useUserStore = defineStore('user', () => {
  const accessToken = ref<string | null>(localStorage.getItem('accessToken'))
  const refreshToken = ref<string | null>(localStorage.getItem('refreshToken'))
  const displayName = ref(localStorage.getItem('displayName') ?? '')

  const isAuthenticated = computed(() => !!accessToken.value)

  function setSession(tokens: { accessToken: string; refreshToken: string }, name: string) {
    accessToken.value = tokens.accessToken
    refreshToken.value = tokens.refreshToken
    displayName.value = name
    localStorage.setItem('accessToken', tokens.accessToken)
    localStorage.setItem('refreshToken', tokens.refreshToken)
    localStorage.setItem('displayName', name)
  }

  function clear() {
    accessToken.value = null
    refreshToken.value = null
    displayName.value = ''
    localStorage.removeItem('accessToken')
    localStorage.removeItem('refreshToken')
    localStorage.removeItem('displayName')
  }

  return { accessToken, refreshToken, displayName, isAuthenticated, setSession, clear }
})
