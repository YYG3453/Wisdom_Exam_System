<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { saveSubmission } from '@/services/grading'
import { listPapers, listQuestions } from '@/services/bank'

type Question = {
  id: string
  type: 'single' | 'multiple' | 'judge' | 'essay'
  title: string
  options: string[]
}

const router = useRouter()
const route = useRoute()
const sessionId = computed(() => String(route.params.sessionId ?? 'practice'))
const sessionTitle = computed(() => `会话 ${sessionId.value}`)

const durationSeconds = ref(30 * 60)
const remaining = ref(durationSeconds.value)
const current = ref(0)
const marked = reactive<Record<string, boolean>>({})
const answers = reactive<Record<string, string[]>>({})
let timer: number | null = null

const questions = ref<Question[]>([
  {
    id: 'q1',
    type: 'single',
    title: 'TCP 三次握手的正确顺序是？',
    options: ['SYN -> ACK -> SYN', 'SYN -> SYN/ACK -> ACK', 'ACK -> SYN -> FIN', 'SYN/ACK -> ACK -> SYN'],
  },
  {
    id: 'q2',
    type: 'multiple',
    title: '下列哪些属于关系型数据库的特性？',
    options: ['事务', '主外键约束', '文档模型', '结构化查询语言 SQL'],
  },
  {
    id: 'q3',
    type: 'judge',
    title: 'Redis 更适合高频读写和缓存场景。',
    options: ['正确', '错误'],
  },
])

const currentQuestion = computed(() => questions.value[current.value])
const progress = computed(() => Math.round((Object.keys(answers).length / Math.max(questions.value.length, 1)) * 100))
const remainText = computed(() => {
  const m = Math.floor(remaining.value / 60)
  const s = remaining.value % 60
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
})

function toggleOption(opt: string) {
  const q = currentQuestion.value
  if (!q) return
  const now = answers[q.id] ?? []
  if (q.type === 'essay') {
    answers[q.id] = [opt]
    return
  }
  if (q.type === 'single' || q.type === 'judge') {
    answers[q.id] = [opt]
    return
  }
  answers[q.id] = now.includes(opt) ? now.filter((x) => x !== opt) : [...now, opt]
}

function isSelected(opt: string) {
  const q = currentQuestion.value
  if (!q) return false
  return (answers[q.id] ?? []).includes(opt)
}

function updateEssayAnswer(value: string) {
  const q = currentQuestion.value
  if (!q || q.type !== 'essay') return
  answers[q.id] = value ? [value] : []
}

function go(index: number) {
  current.value = index
}

function toggleMark() {
  const id = currentQuestion.value?.id
  if (!id) return
  marked[id] = !marked[id]
}

async function submitPaper(auto = false) {
  if (!auto) {
    await ElMessageBox.confirm('确认交卷？交卷后不可继续修改。', '交卷确认', { type: 'warning' })
  }
  stopTimer()
  const answeredCount = Object.keys(answers).length
  const objectiveScore = Math.round((answeredCount / Math.max(questions.value.length, 1)) * 60)
  saveSubmission({
    sessionId: sessionId.value,
    sessionTitle: sessionTitle.value,
    submitAt: new Date().toISOString(),
    answers: JSON.parse(JSON.stringify(answers)),
    objectiveScore,
    subjectiveScore: 0,
    totalScore: objectiveScore,
    status: '待处理',
  })
  ElMessage.success(auto ? '时间到，已自动交卷' : '交卷成功')
  await router.push({ name: 'grading' })
}

function startTimer() {
  stopTimer()
  timer = window.setInterval(() => {
    remaining.value -= 1
    if (remaining.value <= 0) {
      remaining.value = 0
      submitPaper(true)
    }
  }, 1000)
}

function stopTimer() {
  if (timer) {
    window.clearInterval(timer)
    timer = null
  }
}

onMounted(() => {
  const papers = listPapers()
  const p = papers.find((x) => x.id === sessionId.value)
  if (p) {
    const bank = listQuestions()
    const mapped = p.questionIds
      .map((id) => bank.find((q) => q.id === id))
      .filter(Boolean)
      .map((q) => ({
        id: q!.id,
        type: q!.type,
        title: q!.title,
        options: q!.options,
      })) as Question[]
    if (mapped.length) {
      questions.value = mapped
      durationSeconds.value = p.duration * 60
      remaining.value = durationSeconds.value
    }
  }
  startTimer()
})

onBeforeUnmount(() => {
  stopTimer()
})
</script>

<template>
  <div class="exam-page">
    <header class="top glass-panel">
      <div>
        <p class="eyebrow">SESSION</p>
        <h2 class="we-display title">考试会话：{{ sessionId }}</h2>
      </div>
      <div class="right">
        <el-progress type="circle" :percentage="progress" :width="62" />
        <div class="timer">{{ remainText }}</div>
        <el-button type="danger" round @click="submitPaper()">交卷</el-button>
      </div>
    </header>

    <section class="body">
      <aside class="sheet glass-panel">
        <h3 class="we-display s-title">答题卡</h3>
        <div class="grid">
          <button
            v-for="(q, idx) in questions"
            :key="q.id"
            :class="{ on: idx === current, done: !!answers[q.id], mark: !!marked[q.id] }"
            @click="go(idx)"
          >
            {{ idx + 1 }}
          </button>
        </div>
      </aside>

      <article class="question glass-panel">
        <p class="q-index">第 {{ current + 1 }} 题 / 共 {{ questions.length }} 题</p>
        <h3 class="q-title">{{ currentQuestion?.title }}</h3>
        <div class="opts">
          <el-input
            v-if="currentQuestion?.type === 'essay'"
            :model-value="answers[currentQuestion.id]?.[0] || ''"
            type="textarea"
            :rows="8"
            placeholder="请输入主观题答案"
            @input="updateEssayAnswer(String($event))"
          />
          <button
            v-for="opt in currentQuestion?.type === 'essay' ? [] : currentQuestion?.options || []"
            :key="opt"
            class="opt"
            :class="{ selected: isSelected(opt) }"
            @click="toggleOption(opt)"
          >
            {{ opt }}
          </button>
        </div>
        <div class="ops">
          <el-button @click="toggleMark">{{ currentQuestion && marked[currentQuestion.id] ? '取消标记' : '标记此题' }}</el-button>
          <div class="nav">
            <el-button :disabled="current === 0" @click="go(current - 1)">上一题</el-button>
            <el-button type="primary" :disabled="current === questions.length - 1" @click="go(current + 1)">下一题</el-button>
          </div>
        </div>
      </article>
    </section>
  </div>
</template>

<style scoped lang="scss">
.exam-page {
  display: flex;
  flex-direction: column;
  gap: 14px;
}
.top {
  border-radius: 16px;
  padding: 14px 16px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
}
.eyebrow {
  margin: 0;
  font-size: 11px;
  letter-spacing: 0.18em;
  color: var(--we-muted);
}
.title {
  margin: 4px 0 0;
  font-size: 28px;
}
.right {
  display: flex;
  align-items: center;
  gap: 12px;
}
.timer {
  font-family: 'Fraunces', serif;
  font-size: 28px;
  min-width: 90px;
}
.body {
  display: grid;
  grid-template-columns: 260px 1fr;
  gap: 12px;
}
@media (max-width: 980px) {
  .body {
    grid-template-columns: 1fr;
  }
}
.sheet,
.question {
  border-radius: 16px;
  padding: 14px;
}
.s-title {
  margin: 0 0 10px;
  font-size: 22px;
}
.grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 8px;
}
.grid button {
  border: 1px solid rgba(255, 255, 255, 0.15);
  background: rgba(255, 255, 255, 0.03);
  color: #dbeafe;
  border-radius: 8px;
  height: 34px;
  cursor: pointer;
}
.grid button.on {
  border-color: #22d3ee;
}
.grid button.done {
  background: rgba(34, 197, 94, 0.18);
}
.grid button.mark {
  box-shadow: 0 0 0 1px rgba(250, 204, 21, 0.6) inset;
}
.q-index {
  margin: 0;
  color: var(--we-muted);
}
.q-title {
  margin: 10px 0;
  font-size: 22px;
}
.opts {
  display: grid;
  gap: 10px;
}
.opt {
  text-align: left;
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.14);
  background: rgba(255, 255, 255, 0.03);
  color: #e2e8f0;
  padding: 12px 14px;
  cursor: pointer;
}
.opt.selected {
  border-color: rgba(94, 234, 212, 0.8);
  background: linear-gradient(120deg, rgba(94, 234, 212, 0.18), rgba(167, 139, 250, 0.14));
}
.ops {
  margin-top: 14px;
  display: flex;
  justify-content: space-between;
  gap: 10px;
  flex-wrap: wrap;
}
.nav {
  display: flex;
  gap: 8px;
}
</style>
