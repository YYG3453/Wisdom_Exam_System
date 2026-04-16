<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { listPapers, type Paper } from '@/services/bank'

type SessionTone = 'mint' | 'violet' | 'amber'
type SessionTag = '模拟' | '单元' | '期末'

type ExamSession = {
  id: string
  title: string
  window: string
  tag: SessionTag
  tone: SessionTone
  duration: number
  totalQuestions: number
}

const router = useRouter()
const dialogVisible = ref(false)
const selected = ref<ExamSession | null>(null)
const papers = ref<Paper[]>([])

const sessions: ExamSession[] = [
  { id: 'math-midterm', title: '高等数学 · 期中模拟', window: '今晚 19:00 - 21:00', tag: '模拟', tone: 'mint', duration: 90, totalQuestions: 25 },
  { id: 'network-unit', title: '计算机网络 · 单元测', window: '明日 14:00 起', tag: '单元', tone: 'violet', duration: 60, totalQuestions: 20 },
  { id: 'ds-final', title: '数据结构 · 期末', window: '6 月 20 日', tag: '期末', tone: 'amber', duration: 120, totalQuestions: 35 },
]

onMounted(() => {
  papers.value = listPapers()
  window.addEventListener('wisdom-data-change', () => {
    papers.value = listPapers()
  })
})

function openDetail(s: ExamSession) {
  selected.value = s
  dialogVisible.value = true
}

async function enterSession(s: ExamSession) {
  await router.push({ name: 'exam-session', params: { sessionId: s.id } })
}

async function enterPaperById(paperId: string) {
  await router.push({ name: 'exam-session', params: { sessionId: paperId } })
}

async function startPractice() {
  ElMessage.success('已进入练习模式')
  await enterSession(sessions[0])
}

const paperCards = computed(() =>
  papers.value.map((p) => ({
    paperId: p.id,
    id: p.id,
    title: p.name,
    window: `${p.duration} 分钟`,
    tag: '试卷' as const,
    tone: 'mint' as const,
    totalQuestions: p.questionIds.length,
    passScore: p.passScore,
  })),
)
</script>

<template>
  <div class="lobby">
    <header class="hero">
      <div>
        <p class="eyebrow">Exam Core</p>
        <h2 class="we-display title">考场 lobby</h2>
        <p class="lede">
          倒计时、切屏监测、断点续考、答案 Redis 实时缓存、MQ 异步落库——此处为沉浸式 UI 壳层，可对接 exam-core WebSocket。
        </p>
      </div>
      <el-button type="primary" size="large" class="cta" round @click="startPractice">进入练习模式</el-button>
    </header>

    <div class="cards">
      <article v-for="s in sessions" :key="s.title" class="card noise" :data-tone="s.tone">
        <div class="top">
          <span class="tag">{{ s.tag }}</span>
          <span class="time">{{ s.window }}</span>
        </div>
        <h3 class="we-display card-title">{{ s.title }}</h3>
        <p class="desc">身份核验 · 水印 · 题目 / 选项乱序 · 单题限时（可配置）</p>
        <div class="actions">
          <el-button text type="primary" @click="openDetail(s)">详情</el-button>
          <el-button type="primary" plain round @click="enterSession(s)">加入考试</el-button>
        </div>
      </article>
    </div>

    <section class="paper-zone glass-panel">
      <div class="pz-head">
        <h3 class="we-display">已发布试卷（来自试卷工坊）</h3>
        <span>共 {{ paperCards.length }} 份</span>
      </div>
      <div class="cards" v-if="paperCards.length">
        <article v-for="p in paperCards" :key="p.id" class="card noise" data-tone="mint">
          <div class="top">
            <span class="tag">{{ p.tag }}</span>
            <span class="time">{{ p.window }}</span>
          </div>
          <h3 class="we-display card-title">{{ p.title }}</h3>
          <p class="desc">题量 {{ p.totalQuestions }} · 及格分 {{ p.passScore }}</p>
          <div class="actions">
            <el-button text type="primary">详情</el-button>
            <el-button type="primary" plain round @click="enterPaperById(p.paperId)">进入考试</el-button>
          </div>
        </article>
      </div>
      <el-empty v-else description="暂无试卷，请先去“试卷工坊”创建试卷" />
    </section>

    <el-dialog v-model="dialogVisible" width="460px" :show-close="false">
      <template #header>
        <h3 class="we-display dialog-title">{{ selected?.title }}</h3>
      </template>
      <div class="dialog-body" v-if="selected">
        <p>考试窗口：{{ selected.window }}</p>
        <p>考试时长：{{ selected.duration }} 分钟</p>
        <p>题目数量：{{ selected.totalQuestions }} 题</p>
        <p>题目乱序、选项乱序、自动保存已开启</p>
      </div>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="selected && enterSession(selected)">立即进入</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<style scoped lang="scss">
.lobby {
  display: flex;
  flex-direction: column;
  gap: 22px;
}
.hero {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 16px;
  flex-wrap: wrap;
}
.eyebrow {
  margin: 0;
  letter-spacing: 0.22em;
  text-transform: uppercase;
  font-size: 11px;
  color: var(--we-muted);
}
.title {
  margin: 6px 0 8px;
  font-size: 30px;
}
.lede {
  margin: 0;
  max-width: 640px;
  color: var(--we-muted);
  line-height: 1.7;
}
.cta {
  background-image: linear-gradient(120deg, #5eead4, #6366f1);
  border: none;
}

.cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 16px;
}
.card {
  padding: 18px;
  border-radius: 20px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  background: rgba(15, 23, 42, 0.55);
  display: flex;
  flex-direction: column;
  gap: 10px;
  position: relative;
  overflow: hidden;
}
.card::before {
  content: '';
  position: absolute;
  inset: -40% auto auto -30%;
  width: 220px;
  height: 220px;
  background: radial-gradient(circle, rgba(94, 234, 212, 0.35), transparent 65%);
  opacity: 0.55;
  pointer-events: none;
}
.card[data-tone='violet']::before {
  background: radial-gradient(circle, rgba(167, 139, 250, 0.4), transparent 65%);
}
.card[data-tone='amber']::before {
  background: radial-gradient(circle, rgba(251, 191, 36, 0.35), transparent 65%);
}
.top {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 10px;
  position: relative;
  z-index: 1;
}
.tag {
  padding: 4px 10px;
  border-radius: 999px;
  border: 1px solid rgba(255, 255, 255, 0.12);
  font-size: 12px;
  color: #e2e8f0;
}
.time {
  font-size: 12px;
  color: var(--we-muted);
}
.card-title {
  margin: 0;
  font-size: 20px;
  position: relative;
  z-index: 1;
}
.desc {
  margin: 0;
  color: var(--we-muted);
  line-height: 1.6;
  font-size: 13px;
  position: relative;
  z-index: 1;
}
.actions {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-top: 6px;
  position: relative;
  z-index: 1;
}
.dialog-title {
  margin: 0;
  font-size: 24px;
}
.dialog-body {
  color: #cbd5e1;
  line-height: 1.8;
}
.paper-zone {
  border-radius: 18px;
  padding: 14px;
}
.pz-head {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 10px;
  color: #cbd5e1;
}
</style>
