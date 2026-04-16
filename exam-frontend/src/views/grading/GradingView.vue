<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { gradeSubmission, listSubmissions, type ExamSubmission } from '@/services/grading'

const rows = ref<ExamSubmission[]>([])
const keyword = ref('')
const status = ref<'全部' | '待处理' | '已完成'>('全部')
const drawer = ref(false)
const current = ref<ExamSubmission | null>(null)
const form = reactive({
  subjectiveScore: 20,
  grader: '系统管理员',
  comment: '',
})

function reload() {
  rows.value = listSubmissions()
}

onMounted(reload)

const pendingCount = computed(() => rows.value.filter((x) => x.status === '待处理').length)
const autoRate = computed(() => {
  if (!rows.value.length) return '0%'
  const hasObjective = rows.value.filter((x) => x.objectiveScore >= 0).length
  return `${Math.round((hasObjective / rows.value.length) * 100)}%`
})
const reviewCount = computed(() => rows.value.filter((x) => x.status === '已完成').length)

const filtered = computed(() =>
  rows.value.filter((r) => {
    const byKeyword =
      !keyword.value ||
      r.sessionTitle.toLowerCase().includes(keyword.value.toLowerCase()) ||
      r.sessionId.toLowerCase().includes(keyword.value.toLowerCase())
    const byStatus = status.value === '全部' || r.status === status.value
    return byKeyword && byStatus
  }),
)

function openGrade(row: ExamSubmission) {
  current.value = row
  form.subjectiveScore = row.subjectiveScore || 20
  form.comment = row.comment || ''
  drawer.value = true
}

function submitGrade() {
  if (!current.value) return
  if (!form.grader) {
    ElMessage.warning('请填写阅卷人')
    return
  }
  if (form.subjectiveScore < 0 || form.subjectiveScore > 40) {
    ElMessage.warning('主观题分值需在 0-40 之间')
    return
  }
  gradeSubmission(current.value.id, {
    subjectiveScore: form.subjectiveScore,
    grader: form.grader,
    comment: form.comment,
  })
  drawer.value = false
  ElMessage.success('阅卷已提交')
  reload()
}
</script>

<template>
  <div class="workspace">
    <header class="head">
      <div>
        <h2 class="we-display title">阅卷与成绩</h2>
        <p class="sub">主客观、雷同卷、复核</p>
      </div>
      <div class="actions">
        <el-button type="primary" round size="small">进入阅卷</el-button>
        <el-button type="primary" plain round size="small">批量评分</el-button>
        <el-button type="primary" plain round size="small">复核处理</el-button>
      </div>
    </header>

    <section class="kpis">
      <article class="kpi tone-amber">
        <p class="label">待阅主观题</p>
        <p class="value we-display">{{ pendingCount }}</p>
      </article>
      <article class="kpi tone-mint">
        <p class="label">自动阅卷完成</p>
        <p class="value we-display">{{ autoRate }}</p>
      </article>
      <article class="kpi tone-violet">
        <p class="label">复核申请</p>
        <p class="value we-display">{{ reviewCount }}</p>
      </article>
    </section>

    <section class="toolbar glass-panel">
      <el-input v-model="keyword" placeholder="搜索场次 / 会话" clearable />
      <el-select v-model="status" style="width: 160px">
        <el-option label="全部" value="全部" />
        <el-option label="待处理" value="待处理" />
        <el-option label="已完成" value="已完成" />
      </el-select>
      <el-button type="primary" @click="reload">刷新</el-button>
    </section>

    <section class="table-wrap glass-panel">
      <el-table :data="filtered" style="width: 100%" height="360">
        <el-table-column prop="sessionTitle" label="考试场次" min-width="200" />
        <el-table-column prop="sessionId" label="会话ID" min-width="160" />
        <el-table-column label="客观分" width="100">
          <template #default="{ row }">{{ row.objectiveScore }}</template>
        </el-table-column>
        <el-table-column label="主观分" width="100">
          <template #default="{ row }">{{ row.subjectiveScore }}</template>
        </el-table-column>
        <el-table-column label="总分" width="100">
          <template #default="{ row }">{{ row.totalScore }}</template>
        </el-table-column>
        <el-table-column label="状态" width="120">
          <template #default="{ row }">
            <el-tag :type="row.status === '已完成' ? 'success' : 'warning'" round effect="dark">{{ row.status }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="提交时间" width="170">
          <template #default="{ row }">{{ new Date(row.submitAt).toLocaleString() }}</template>
        </el-table-column>
        <el-table-column label="操作" width="120" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" text @click="openGrade(row)">进入阅卷</el-button>
          </template>
        </el-table-column>
      </el-table>
    </section>

    <el-drawer v-model="drawer" title="阅卷详情" size="420px">
      <div v-if="current" class="drawer-body">
        <p>场次：{{ current.sessionTitle }}</p>
        <p>客观分：{{ current.objectiveScore }}</p>
        <p>说明：txt 普通问答题已按主观题导入，需在这里补主观分。</p>
        <el-form label-width="88px">
          <el-form-item label="阅卷人">
            <el-input v-model="form.grader" />
          </el-form-item>
          <el-form-item label="主观分">
            <el-input-number v-model="form.subjectiveScore" :min="0" :max="40" :step="1" />
          </el-form-item>
          <el-form-item label="评语">
            <el-input v-model="form.comment" type="textarea" :rows="4" />
          </el-form-item>
        </el-form>
        <div class="score-preview">总分预览：{{ current.objectiveScore + form.subjectiveScore }}</div>
        <el-button type="primary" @click="submitGrade">提交阅卷</el-button>
      </div>
    </el-drawer>
  </div>
</template>

<style scoped lang="scss">
.workspace {
  display: flex;
  flex-direction: column;
  gap: 14px;
}
.head {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 10px;
  flex-wrap: wrap;
}
.title {
  margin: 0;
  font-size: 28px;
}
.sub {
  margin: 6px 0 0;
  color: var(--we-muted);
}
.actions {
  display: flex;
  gap: 8px;
}
.kpis {
  display: grid;
  grid-template-columns: repeat(3, minmax(180px, 1fr));
  gap: 10px;
}
.kpi {
  border-radius: 14px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 12px 14px;
}
.label {
  margin: 0;
  font-size: 12px;
  color: #cbd5e1;
}
.value {
  margin: 6px 0 0;
  font-size: 40px;
}
.tone-mint {
  background: linear-gradient(120deg, rgba(94, 234, 212, 0.14), rgba(255, 255, 255, 0.03));
}
.tone-violet {
  background: linear-gradient(120deg, rgba(167, 139, 250, 0.16), rgba(255, 255, 255, 0.03));
}
.tone-amber {
  background: linear-gradient(120deg, rgba(251, 191, 36, 0.16), rgba(255, 255, 255, 0.03));
}
.toolbar {
  border-radius: 14px;
  padding: 12px;
  display: grid;
  grid-template-columns: 1fr 180px 100px;
  gap: 10px;
}
.table-wrap {
  border-radius: 14px;
  padding: 10px;
}
.drawer-body {
  color: #cbd5e1;
}
.score-preview {
  margin: 6px 0 12px;
  font-size: 18px;
  color: #e2e8f0;
}
@media (max-width: 900px) {
  .kpis {
    grid-template-columns: 1fr;
  }
  .toolbar {
    grid-template-columns: 1fr;
  }
}
</style>
