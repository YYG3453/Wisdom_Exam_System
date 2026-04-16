<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { listPapers, listQuestions, removePaper, savePaper, type BankQuestion, type Paper } from '@/services/bank'

const router = useRouter()
const allQuestions = ref<BankQuestion[]>([])
const papers = ref<Paper[]>([])
const selected = ref<string[]>([])
const form = reactive({
  name: '',
  duration: 60,
  passScore: 60,
})

function reload() {
  allQuestions.value = listQuestions()
  papers.value = listPapers()
}

onMounted(() => {
  reload()
  window.addEventListener('wisdom-data-change', reload)
})

const selectedRows = computed(() => allQuestions.value.filter((q) => selected.value.includes(q.id)))
const totalScore = computed(() => selectedRows.value.reduce((sum, q) => sum + q.score, 0))

function onSelectionChange(rows: BankQuestion[]) {
  selected.value = rows.map((r) => r.id)
}

function createPaper() {
  if (!form.name) return ElMessage.warning('请输入试卷名称')
  if (!selected.value.length) return ElMessage.warning('至少选择 1 道题')
  const paper = savePaper({
    name: form.name,
    duration: form.duration,
    passScore: form.passScore,
    questionIds: [...selected.value],
  })
  form.name = ''
  selected.value = []
  ElMessage.success(`试卷已创建：${paper.name}`)
  reload()
}

function delPaper(id: string) {
  removePaper(id)
  ElMessage.success('已删除试卷')
  reload()
}

async function useInExam(p: Paper) {
  await router.push({ name: 'exam-session', params: { sessionId: p.id } })
}
</script>

<template>
  <div class="wrap">
    <header>
      <h2 class="we-display title">试卷工坊</h2>
      <p class="sub">从题库选择题目，创建试卷并直接进入考试。</p>
    </header>

    <section class="glass-panel form">
      <el-input v-model="form.name" placeholder="试卷名称" />
      <el-input-number v-model="form.duration" :min="10" :max="180" />
      <el-input-number v-model="form.passScore" :min="0" :max="100" />
      <el-button type="primary" @click="createPaper">创建试卷</el-button>
      <span class="hint">已选 {{ selected.length }} 题，总分 {{ totalScore }}</span>
    </section>

    <section class="glass-panel table-wrap">
      <h3 class="s-title">题库选题</h3>
      <el-table :data="allQuestions" @selection-change="onSelectionChange" height="300">
        <el-table-column type="selection" width="48" />
        <el-table-column prop="title" label="题干" min-width="320" />
        <el-table-column prop="type" label="题型" width="110" />
        <el-table-column prop="score" label="分值" width="80" />
      </el-table>
    </section>

    <section class="glass-panel table-wrap">
      <h3 class="s-title">已创建试卷</h3>
      <el-table :data="papers" height="260">
        <el-table-column prop="name" label="试卷名称" min-width="220" />
        <el-table-column label="题量" width="90">
          <template #default="{ row }">{{ row.questionIds.length }}</template>
        </el-table-column>
        <el-table-column prop="duration" label="时长(分钟)" width="110" />
        <el-table-column prop="passScore" label="及格分" width="90" />
        <el-table-column label="操作" width="160">
          <template #default="{ row }">
            <el-button text type="primary" @click="useInExam(row)">去考试</el-button>
            <el-button text type="danger" @click="delPaper(row.id)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </section>
  </div>
</template>

<style scoped lang="scss">
.wrap { display: flex; flex-direction: column; gap: 12px; }
.title { margin: 0; font-size: 28px; }
.sub { margin: 6px 0 0; color: var(--we-muted); }
.form { border-radius: 14px; padding: 12px; display: grid; grid-template-columns: 1fr 140px 140px 110px 1fr; gap: 10px; align-items: center; }
.hint { color: #cbd5e1; font-size: 13px; }
.table-wrap { border-radius: 14px; padding: 10px; }
.s-title { margin: 2px 0 10px; font-size: 18px; }
@media (max-width: 1000px) { .form { grid-template-columns: 1fr; } }
</style>
