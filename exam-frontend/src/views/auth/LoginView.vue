<script setup lang="ts">
import { reactive, ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import type { AxiosError } from 'axios'
import { login, register } from '@/api/auth'
import { useUserStore } from '@/stores/user'

const router = useRouter()
const route = useRoute()
const loading = ref(false)
const mode = ref<'login' | 'register'>('login')
const form = reactive({ username: 'admin', password: 'admin123', realName: '' })
const userStore = useUserStore()

async function onSubmit() {
  if (!form.username || !form.password) {
    ElMessage.warning('请输入用户名和密码')
    return
  }
  loading.value = true
  try {
    const data =
      mode.value === 'login'
        ? await login(form.username, form.password)
        : await register({
            username: form.username,
            password: form.password,
            realName: form.realName || form.username,
          })
    userStore.setSession(
      { accessToken: data.accessToken, refreshToken: data.refreshToken },
      data.user.realName || data.user.username,
    )
    ElMessage.success(mode.value === 'login' ? '欢迎回来' : '注册成功，已自动登录')
    const redirect = (route.query.redirect as string) || '/'
    await router.replace(redirect)
  } catch (err) {
    // 拦截器已经给出状态提示，这里仅在无响应时补充提示。
    const e = err as AxiosError
    if (!e.response) {
      ElMessage.error('连接失败：请确认 8080 网关、8081 认证、8083 用户服务已启动')
    }
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="login-page noise">
    <div class="orb orb-a" />
    <div class="orb orb-b" />
    <div class="grid" />

    <div class="shell">
      <section class="hero glass-panel noise">
        <p class="eyebrow">Wisdom Exam · 能力评估</p>
        <h1 class="we-display title">在秩序与灵感之间<br />完成每一次严肃考核</h1>
        <p class="lede">
          微服务全链路：课程 → 题库 → 组卷 → 考试引擎 → 监考 → 阅卷 → 统计报告。界面仅为序章，数据才是信仰。
        </p>
        <div class="metrics">
          <div>
            <span class="num">16</span>
            <span class="lbl">微服务</span>
          </div>
          <div>
            <span class="num">7</span>
            <span class="lbl">角色体系</span>
          </div>
          <div>
            <span class="num">∞</span>
            <span class="lbl">编排可能</span>
          </div>
        </div>
      </section>

      <section class="card glass-panel noise">
        <header>
          <h2 class="we-display card-title">{{ mode === 'login' ? '登录控制台' : '注册新账号' }}</h2>
          <p class="card-sub">
            <template v-if="mode === 'login'">
              默认体验账号：<span class="mono">admin / admin123</span>
            </template>
            <template v-else>注册后默认角色为在校学生，用户名 ≥3 位，密码 ≥6 位。</template>
          </p>
        </header>

        <div class="tabs">
          <button type="button" :class="{ on: mode === 'login' }" @click="mode = 'login'">登录</button>
          <button type="button" :class="{ on: mode === 'register' }" @click="mode = 'register'">注册</button>
        </div>

        <el-form class="form" @submit.prevent="onSubmit">
          <el-form-item label="用户名">
            <el-input v-model="form.username" size="large" autocomplete="username" />
          </el-form-item>
          <el-form-item v-if="mode === 'register'" label="真实姓名">
            <el-input v-model="form.realName" size="large" autocomplete="name" placeholder="可选，默认同用户名" />
          </el-form-item>
          <el-form-item label="密码">
            <el-input
              v-model="form.password"
              size="large"
              type="password"
              autocomplete="current-password"
            />
          </el-form-item>
          <el-button
            class="cta"
            type="primary"
            size="large"
            native-type="button"
            @click="onSubmit"
            :loading="loading"
            round
          >
            {{ mode === 'login' ? '进入系统' : '注册并登录' }}
          </el-button>
        </el-form>
      </section>
    </div>
  </div>
</template>

<style scoped lang="scss">
.login-page {
  min-height: 100%;
  position: relative;
  overflow: hidden;
  padding: clamp(24px, 4vw, 64px);
  display: flex;
  align-items: center;
  justify-content: center;
}

.orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(40px);
  opacity: 0.55;
  z-index: 0;
}
.orb-a {
  width: 420px;
  height: 420px;
  left: -120px;
  top: -80px;
  background: radial-gradient(circle at 30% 30%, #5eead4, transparent 60%);
}
.orb-b {
  width: 520px;
  height: 520px;
  right: -160px;
  bottom: -120px;
  background: radial-gradient(circle at 70% 30%, #a78bfa, transparent 55%);
}

.grid {
  position: absolute;
  inset: 0;
  background-image: linear-gradient(rgba(255, 255, 255, 0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255, 255, 255, 0.04) 1px, transparent 1px);
  background-size: 48px 48px;
  mask-image: radial-gradient(circle at 50% 30%, black, transparent 70%);
  opacity: 0.35;
  z-index: 0;
}

.shell {
  position: relative;
  z-index: 1;
  width: min(1120px, 100%);
  display: grid;
  grid-template-columns: 1.1fr 0.9fr;
  gap: clamp(18px, 3vw, 36px);
  align-items: stretch;
}

@media (max-width: 960px) {
  .shell {
    grid-template-columns: 1fr;
  }
}

.hero {
  padding: clamp(28px, 4vw, 44px);
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.eyebrow {
  margin: 0;
  letter-spacing: 0.28em;
  text-transform: uppercase;
  font-size: 11px;
  color: var(--we-muted);
}

.title {
  margin: 0;
  font-size: clamp(32px, 4vw, 48px);
  line-height: 1.05;
  color: #f8fafc;
}

.lede {
  margin: 0;
  color: var(--we-muted);
  line-height: 1.7;
  max-width: 52ch;
  font-size: 15px;
}

.metrics {
  display: flex;
  gap: 22px;
  margin-top: 8px;
}
.metrics .num {
  display: block;
  font-family: 'Fraunces', serif;
  font-size: 30px;
  color: #fef9c3;
}
.metrics .lbl {
  font-size: 12px;
  color: var(--we-muted);
}

.card {
  padding: clamp(24px, 3vw, 36px);
  display: flex;
  flex-direction: column;
  gap: 18px;
}

.card-title {
  margin: 0;
  font-size: 26px;
}
.card-sub {
  margin: 0;
  color: var(--we-muted);
  font-size: 13px;
}
.mono {
  font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, 'Liberation Mono', 'Courier New',
    monospace;
  color: #e2e8f0;
}

.tabs {
  display: flex;
  gap: 8px;
  margin-top: 4px;
}
.tabs button {
  flex: 1;
  padding: 10px 12px;
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.12);
  background: rgba(255, 255, 255, 0.04);
  color: #cbd5e1;
  cursor: pointer;
  font: inherit;
  transition: all 0.15s ease;
}
.tabs button.on {
  border-color: rgba(94, 234, 212, 0.45);
  background: linear-gradient(120deg, rgba(94, 234, 212, 0.15), rgba(167, 139, 250, 0.12));
  color: #f8fafc;
}

.form {
  margin-top: 8px;
}
:deep(.form .el-form-item) {
  margin-bottom: 14px;
}
:deep(.form .el-form-item__label) {
  font-size: 13px;
  color: #cbd5e1;
  margin-bottom: 6px;
}
:deep(.form .el-input) {
  width: 100%;
}
:deep(.form .el-input__wrapper) {
  min-height: 42px;
  padding: 0 12px;
  border-radius: 10px;
}
:deep(.form .el-input__inner) {
  font-size: 15px;
}

.cta {
  width: 100%;
  min-height: 42px;
  margin-top: 8px;
  font-weight: 600;
  letter-spacing: 0.04em;
  background-image: linear-gradient(120deg, #5eead4, #a78bfa);
  border: none;
}
</style>
