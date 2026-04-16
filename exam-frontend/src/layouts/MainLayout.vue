<script setup lang="ts">
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import {
  Cpu,
  DataLine,
  Document,
  EditPen,
  Files,
  Histogram,
  House,
  Monitor,
  Notebook,
  Reading,
  Tickets,
  User,
  VideoCamera,
} from '@element-plus/icons-vue'

const router = useRouter()
const route = useRoute()
const user = useUserStore()

const nav = [
  { name: 'home', label: '总览', icon: House, path: '/' },
  { name: 'courses', label: '课程', icon: Notebook, path: '/courses' },
  { name: 'questions', label: '题库', icon: Reading, path: '/questions' },
  { name: 'papers', label: '试卷', icon: Document, path: '/papers' },
  { name: 'exams', label: '考试', icon: Tickets, path: '/exams' },
  { name: 'exam', label: '考场', icon: EditPen, path: '/exam' },
  { name: 'invigilate', label: '监考', icon: VideoCamera, path: '/invigilate' },
  { name: 'grading', label: '阅卷', icon: Histogram, path: '/grading' },
  { name: 'analytics', label: '统计', icon: DataLine, path: '/analytics' },
  { name: 'files', label: '文件', icon: Files, path: '/files' },
  { name: 'monitor', label: '监控', icon: Monitor, path: '/monitor' },
]

const active = computed(() => route.name?.toString() ?? 'home')

function go(path: string) {
  void router.push(path)
}

function logout() {
  user.clear()
  void router.push({ name: 'login' })
}
</script>

<template>
  <div class="layout noise">
    <aside class="sidebar glass-panel">
      <div class="brand">
        <div class="logo-ring">
          <Cpu />
        </div>
        <div>
          <div class="brand-title we-display">Wisdom Exam</div>
          <div class="brand-sub">智慧考试平台</div>
        </div>
      </div>

      <nav class="nav">
        <button
          v-for="item in nav"
          :key="item.name"
          class="nav-item"
          :class="{ active: active === item.name }"
          type="button"
          @click="go(item.path)"
        >
          <el-icon class="ni-icon"><component :is="item.icon" /></el-icon>
          <span>{{ item.label }}</span>
        </button>
      </nav>

      <div class="user glass-panel inner">
        <el-icon><User /></el-icon>
        <div class="meta">
          <div class="name">{{ user.displayName || '访客' }}</div>
          <div class="hint">RBAC 全链路已就绪</div>
        </div>
        <el-button text type="danger" class="logout" @click="logout">退出</el-button>
      </div>
    </aside>

    <main class="main">
      <header class="top glass-panel">
        <div>
          <p class="crumb">控制台</p>
          <h1 class="we-display page-title">{{ (route.meta.title as string) || '指挥舱' }}</h1>
        </div>
        <div class="pill">JDK 17 · Spring Boot 3.5.13 · Vue 3</div>
      </header>
      <section class="content glass-panel noise">
        <RouterView />
      </section>
    </main>
  </div>
</template>

<style scoped lang="scss">
.layout {
  min-height: 100%;
  display: grid;
  grid-template-columns: 280px 1fr;
  gap: 20px;
  padding: 22px clamp(16px, 2vw, 28px);
}

@media (max-width: 980px) {
  .layout {
    grid-template-columns: 1fr;
  }
  .sidebar {
    flex-direction: row;
    flex-wrap: wrap;
  }
  .nav {
    width: 100%;
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
  }
}

.sidebar {
  padding: 20px 18px;
  display: flex;
  flex-direction: column;
  gap: 18px;
  border-radius: 22px;
}

.brand {
  display: flex;
  gap: 12px;
  align-items: center;
}
.logo-ring {
  width: 46px;
  height: 46px;
  border-radius: 14px;
  display: grid;
  place-items: center;
  background: linear-gradient(145deg, rgba(94, 234, 212, 0.35), rgba(167, 139, 250, 0.35));
  border: 1px solid rgba(255, 255, 255, 0.12);
  color: #ecfeff;
  font-size: 22px;
}
.brand-title {
  font-size: 18px;
  margin: 0;
}
.brand-sub {
  margin: 2px 0 0;
  font-size: 12px;
  color: var(--we-muted);
}

.nav {
  display: flex;
  flex-direction: column;
  gap: 8px;
  flex: 1;
}
.nav-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px 12px;
  border-radius: 14px;
  border: 1px solid transparent;
  background: transparent;
  color: #e2e8f0;
  cursor: pointer;
  text-align: left;
  font: inherit;
  transition: all 0.18s ease;
}
.nav-item:hover {
  border-color: rgba(255, 255, 255, 0.08);
  background: rgba(255, 255, 255, 0.03);
}
.nav-item.active {
  border-color: rgba(94, 234, 212, 0.35);
  background: linear-gradient(120deg, rgba(94, 234, 212, 0.12), rgba(167, 139, 250, 0.12));
}
.ni-icon {
  font-size: 18px;
  color: #99f6e4;
}

.user.inner {
  padding: 12px;
  border-radius: 16px;
  display: grid;
  grid-template-columns: auto 1fr auto;
  gap: 10px;
  align-items: center;
  background: rgba(255, 255, 255, 0.03);
}
.meta .name {
  font-weight: 600;
}
.meta .hint {
  font-size: 11px;
  color: var(--we-muted);
}

.main {
  display: flex;
  flex-direction: column;
  gap: 16px;
  min-width: 0;
}
.top {
  padding: 18px 22px;
  border-radius: 20px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}
.crum {
  margin: 0;
  font-size: 12px;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: var(--we-muted);
}
.page-title {
  margin: 6px 0 0;
  font-size: clamp(22px, 2.4vw, 30px);
}
.pill {
  padding: 8px 14px;
  border-radius: 999px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  color: var(--we-muted);
  font-size: 12px;
  white-space: nowrap;
}

.content {
  flex: 1;
  border-radius: 22px;
  padding: clamp(16px, 2vw, 26px);
  min-height: 520px;
}
</style>
