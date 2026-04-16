<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { listQuestions, removeQuestion, type BankQuestion } from '@/services/bank'

const rows = ref<BankQuestion[]>([])
const keyword = ref('')
const type = ref<'全部' | 'single' | 'multiple' | 'judge' | 'essay'>('全部')

function reload() {
  rows.value = listQuestions()
}

onMounted(() => {
  reload()
  window.addEventListener('wisdom-data-change', reload)
})

const filtered = computed(() =>
  rows.value.filter((r) => {
    const byKeyword = !keyword.value || r.title.toLowerCase().includes(keyword.value.toLowerCase())
    const byType = type.value === '全部' || r.type === type.value
    return byKeyword && byType
  }),
)

function del(id: string) {
  removeQuestion(id)
  ElMessage.success('已删除题目')
  reload()
}
</script>

<template>
  <div class="wrap">
    <header>
      <h2 class="we-display title">题库中心</h2>
      <p class="sub">题目来源于“文件中心”解析导入，可筛选、删除并用于组卷。</p>
    </header>
    <section class="toolbar glass-panel">
      <el-input v-model="keyword" placeholder="搜索题干" clearable />
      <el-select v-model="type" style="width: 180px">
        <el-option label="全部" value="全部" />
        <el-option label="single" value="single" />
        <el-option label="multiple" value="multiple" />
        <el-option label="judge" value="judge" />
        <el-option label="essay" value="essay" />
      </el-select>
      <el-button @click="reload">刷新</el-button>
    </section>
    <section class="glass-panel table-wrap">
      <el-table :data="filtered" height="420" style="width: 100%">
        <el-table-column prop="title" label="题干" min-width="320" />
        <el-table-column prop="type" label="题型" width="110" />
        <el-table-column prop="score" label="分值" width="90" />
        <el-table-column prop="sourceFile" label="来源文件" min-width="150" />
        <el-table-column label="操作" width="120" fixed="right">
          <template #default="{ row }">
            <el-button text type="danger" @click="del(row.id)">删除</el-button>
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
.toolbar { border-radius: 14px; padding: 12px; display: grid; grid-template-columns: 1fr 180px 80px; gap: 10px; }
.table-wrap { border-radius: 14px; padding: 10px; }
@media (max-width: 900px) { .toolbar { grid-template-columns: 1fr; } }
</style>
