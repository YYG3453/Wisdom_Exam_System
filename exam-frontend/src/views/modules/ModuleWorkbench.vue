<script setup lang="ts">
import { computed, reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'

type ModuleKey =
  | 'courses'
  | 'questions'
  | 'papers'
  | 'exams'
  | 'invigilate'
  | 'grading'
  | 'analytics'
  | 'files'
  | 'monitor'

const props = defineProps<{
  moduleKey: ModuleKey
  title: string
  subtitle: string
}>()

type Row = {
  name: string
  owner: string
  status: '正常' | '草稿' | '异常' | '待处理'
  updatedAt: string
}

type ModuleSeed = {
  kpis: Array<{ label: string; value: string; tone: 'mint' | 'violet' | 'amber' }>
  rows: Row[]
  actions: string[]
}

const moduleSeeds: Record<ModuleKey, ModuleSeed> = {
  courses: {
    kpis: [
      { label: '课程总数', value: '132', tone: 'mint' },
      { label: '知识点节点', value: '2,486', tone: 'violet' },
      { label: '本周新增章节', value: '37', tone: 'amber' },
    ],
    actions: ['新建课程', '批量导入', '章节排序'],
    rows: [
      { name: '高等数学 A', owner: '课程管理员', status: '正常', updatedAt: '今天 09:41' },
      { name: '操作系统原理', owner: '张老师', status: '正常', updatedAt: '今天 08:30' },
      { name: '计算机网络', owner: '李老师', status: '草稿', updatedAt: '昨天 19:20' },
    ],
  },
  questions: {
    kpis: [
      { label: '题目总量', value: '18,403', tone: 'mint' },
      { label: '待审核', value: '219', tone: 'amber' },
      { label: '查重命中率', value: '3.2%', tone: 'violet' },
    ],
    actions: ['新增题目', '题目审核', 'ES 检索'],
    rows: [
      { name: 'TCP 三次握手时序题', owner: '王老师', status: '待处理', updatedAt: '今天 10:12' },
      { name: '数据库范式判断题', owner: '赵老师', status: '正常', updatedAt: '今天 09:55' },
      { name: 'Linux 进程调度简答', owner: '孙老师', status: '异常', updatedAt: '昨天 22:08' },
    ],
  },
  papers: {
    kpis: [
      { label: '启用试卷', value: '58', tone: 'mint' },
      { label: '策略组卷模板', value: '24', tone: 'violet' },
      { label: '回收站', value: '7', tone: 'amber' },
    ],
    actions: ['固定组卷', '随机组卷', '策略组卷'],
    rows: [
      { name: '数据结构期中卷', owner: '陈老师', status: '正常', updatedAt: '今天 08:14' },
      { name: '网络安全单元卷', owner: '黄老师', status: '草稿', updatedAt: '昨天 17:40' },
      { name: 'Java 程序设计模拟卷', owner: '系统', status: '正常', updatedAt: '昨天 16:09' },
    ],
  },
  exams: {
    kpis: [
      { label: '进行中考试', value: '6', tone: 'mint' },
      { label: '今日发布', value: '14', tone: 'violet' },
      { label: '补考任务', value: '9', tone: 'amber' },
    ],
    actions: ['新建考试', '分配监考', '补考配置'],
    rows: [
      { name: '软件工程期末考试', owner: '教务处', status: '正常', updatedAt: '今天 10:03' },
      { name: '算法设计单元测', owner: '赵老师', status: '待处理', updatedAt: '今天 09:44' },
      { name: '离散数学补考', owner: '课程组', status: '草稿', updatedAt: '昨天 20:36' },
    ],
  },
  invigilate: {
    kpis: [
      { label: '在线监考场次', value: '12', tone: 'mint' },
      { label: '异常告警', value: '26', tone: 'amber' },
      { label: '强制交卷', value: '3', tone: 'violet' },
    ],
    actions: ['实时监控', '告警处置', '监考日志'],
    rows: [
      { name: '考场 A-03', owner: '监考员 刘', status: '正常', updatedAt: '今天 10:16' },
      { name: '考场 B-07', owner: '监考员 李', status: '异常', updatedAt: '今天 10:11' },
      { name: '考场 C-02', owner: '监考员 王', status: '待处理', updatedAt: '今天 10:08' },
    ],
  },
  grading: {
    kpis: [
      { label: '待阅主观题', value: '1,204', tone: 'amber' },
      { label: '自动阅卷完成', value: '92.3%', tone: 'mint' },
      { label: '复核申请', value: '41', tone: 'violet' },
    ],
    actions: ['进入阅卷', '批量评分', '复核处理'],
    rows: [
      { name: '数据库系统原理', owner: '王老师', status: '待处理', updatedAt: '今天 09:58' },
      { name: '操作系统', owner: '张老师', status: '正常', updatedAt: '今天 09:22' },
      { name: '编译原理', owner: '李老师', status: '草稿', updatedAt: '昨天 18:47' },
    ],
  },
  analytics: {
    kpis: [
      { label: '平均分', value: '78.6', tone: 'mint' },
      { label: '及格率', value: '89.1%', tone: 'violet' },
      { label: '高风险知识点', value: '17', tone: 'amber' },
    ],
    actions: ['班级报告', '题目分析', '学习画像'],
    rows: [
      { name: '计算机网络 2025 秋', owner: '统计服务', status: '正常', updatedAt: '今天 10:00' },
      { name: '数据结构 2025 秋', owner: '统计服务', status: '正常', updatedAt: '今天 09:57' },
      { name: '离散数学 2025 秋', owner: '统计服务', status: '待处理', updatedAt: '今天 09:49' },
    ],
  },
  files: {
    kpis: [
      { label: '总文件数', value: '9,402', tone: 'mint' },
      { label: '今日上传', value: '384', tone: 'violet' },
      { label: '水印处理队列', value: '23', tone: 'amber' },
    ],
    actions: ['上传文件', '批量下载', '权限审计'],
    rows: [
      { name: '题库导入包-计算机网络.zip', owner: '课程管理员', status: '正常', updatedAt: '今天 09:20' },
      { name: '监考录像-2026-04-16.mp4', owner: '监考服务', status: '正常', updatedAt: '今天 08:58' },
      { name: '成绩单导出.xlsx', owner: '张老师', status: '待处理', updatedAt: '昨天 22:31' },
    ],
  },
  monitor: {
    kpis: [
      { label: '服务健康率', value: '99.95%', tone: 'mint' },
      { label: 'P95 延迟', value: '122ms', tone: 'violet' },
      { label: '活跃告警', value: '5', tone: 'amber' },
    ],
    actions: ['健康检查', '接口追踪', '告警策略'],
    rows: [
      { name: 'system-auth', owner: '监控中心', status: '正常', updatedAt: '今天 10:18' },
      { name: 'exam-core', owner: '监控中心', status: '正常', updatedAt: '今天 10:18' },
      { name: 'statistics-service', owner: '监控中心', status: '异常', updatedAt: '今天 10:16' },
    ],
  },
}

const seed = computed(() => moduleSeeds[props.moduleKey])
const keyword = ref('')
const status = ref<'全部' | Row['status']>('全部')
const draft = reactive({ name: '', owner: '' })

const filteredRows = computed(() =>
  seed.value.rows.filter((r) => {
    const byKeyword =
      !keyword.value || r.name.toLowerCase().includes(keyword.value.toLowerCase()) || r.owner.includes(keyword.value)
    const byStatus = status.value === '全部' || r.status === status.value
    return byKeyword && byStatus
  }),
)

function addRow() {
  if (!draft.name || !draft.owner) {
    ElMessage.warning('请填写名称和负责人')
    return
  }
  seed.value.rows.unshift({
    name: draft.name,
    owner: draft.owner,
    status: '草稿',
    updatedAt: '刚刚',
  })
  draft.name = ''
  draft.owner = ''
  ElMessage.success('已加入当前模块列表')
}

function runAction(action: string) {
  ElMessage.success(`${action} 已触发`)
}

function toneClass(tone: 'mint' | 'violet' | 'amber') {
  return `tone-${tone}`
}

const statusTypeMap = {
  正常: 'success',
  草稿: 'info',
  待处理: 'warning',
  异常: 'danger',
} as const

function statusTagType(status: Row['status']) {
  return statusTypeMap[status]
}
</script>

<template>
  <div class="workspace">
    <header class="head">
      <div>
        <h2 class="we-display title">{{ title }}</h2>
        <p class="sub">{{ subtitle }}</p>
      </div>
      <div class="actions">
        <el-button
          v-for="a in seed.actions"
          :key="a"
          type="primary"
          plain
          round
          size="small"
          @click="runAction(a)"
        >
          {{ a }}
        </el-button>
      </div>
    </header>

    <section class="kpis">
      <article v-for="item in seed.kpis" :key="item.label" class="kpi" :class="toneClass(item.tone)">
        <p class="label">{{ item.label }}</p>
        <p class="value we-display">{{ item.value }}</p>
      </article>
    </section>

    <section class="toolbar glass-panel">
      <el-input v-model="keyword" placeholder="搜索名称 / 负责人" clearable />
      <el-select v-model="status" style="width: 160px">
        <el-option label="全部" value="全部" />
        <el-option label="正常" value="正常" />
        <el-option label="草稿" value="草稿" />
        <el-option label="待处理" value="待处理" />
        <el-option label="异常" value="异常" />
      </el-select>
      <el-input v-model="draft.name" placeholder="新增名称" />
      <el-input v-model="draft.owner" placeholder="负责人" />
      <el-button type="primary" @click="addRow">新增</el-button>
    </section>

    <section class="table-wrap glass-panel">
      <el-table :data="filteredRows" style="width: 100%" height="360">
        <el-table-column prop="name" label="名称" min-width="260" />
        <el-table-column prop="owner" label="负责人" width="160" />
        <el-table-column label="状态" width="130">
          <template #default="{ row }">
            <el-tag :type="statusTagType(row.status as Row['status'])" effect="dark" round>{{ row.status }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="updatedAt" label="更新时间" width="140" />
      </el-table>
    </section>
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
  align-items: flex-start;
  justify-content: space-between;
  gap: 12px;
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
  flex-wrap: wrap;
}

.kpis {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
  gap: 10px;
}
.kpi {
  border-radius: 14px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  padding: 12px 14px;
  background: rgba(255, 255, 255, 0.03);
}
.kpi .label {
  margin: 0;
  color: #cbd5e1;
  font-size: 12px;
}
.kpi .value {
  margin: 8px 0 0;
  font-size: 28px;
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
  display: grid;
  grid-template-columns: 1.3fr 180px 1fr 1fr 100px;
  gap: 10px;
  padding: 12px;
  border-radius: 14px;
}
@media (max-width: 1080px) {
  .toolbar {
    grid-template-columns: 1fr 1fr;
  }
}

.table-wrap {
  border-radius: 14px;
  padding: 10px;
}
:deep(.el-table) {
  --el-table-tr-bg-color: transparent;
  --el-table-header-bg-color: rgba(255, 255, 255, 0.02);
}
</style>
