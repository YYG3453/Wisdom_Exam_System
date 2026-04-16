import { createRouter, createWebHistory } from 'vue-router'
import { useUserStore } from '@/stores/user'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/login',
      name: 'login',
      component: () => import('@/views/auth/LoginView.vue'),
      meta: { public: true },
    },
    {
      path: '/',
      component: () => import('@/layouts/MainLayout.vue'),
      children: [
        {
          path: '',
          name: 'home',
          meta: { title: '总览' },
          component: () => import('@/views/dashboard/DashboardView.vue'),
        },
        {
          path: 'exam',
          name: 'exam',
          meta: { title: '在线考场' },
          component: () => import('@/views/exam/ExamLobbyView.vue'),
        },
        {
          path: 'exam/session/:sessionId',
          name: 'exam-session',
          meta: { title: '答题界面' },
          component: () => import('@/views/exam/ExamSessionView.vue'),
        },
        {
          path: 'courses',
          name: 'courses',
          meta: { title: '课程与知识点' },
          component: () => import('@/views/modules/ModuleWorkbench.vue'),
          props: { moduleKey: 'courses', title: '课程与知识点', subtitle: '章节树、知识图谱、审核流' },
        },
        {
          path: 'questions',
          name: 'questions',
          meta: { title: '题库中心' },
          component: () => import('@/views/questions/QuestionBankView.vue'),
        },
        {
          path: 'papers',
          name: 'papers',
          meta: { title: '试卷工坊' },
          component: () => import('@/views/papers/PaperBuilderView.vue'),
        },
        {
          path: 'exams',
          name: 'exams',
          meta: { title: '考试任务' },
          component: () => import('@/views/modules/ModuleWorkbench.vue'),
          props: { moduleKey: 'exams', title: '考试任务', subtitle: '发布、监考分配、补考与重考' },
        },
        {
          path: 'invigilate',
          name: 'invigilate',
          meta: { title: '监考指挥舱' },
          component: () => import('@/views/modules/ModuleWorkbench.vue'),
          props: { moduleKey: 'invigilate', title: '监考指挥舱', subtitle: '实时状态、异常、强制交卷' },
        },
        {
          path: 'grading',
          name: 'grading',
          meta: { title: '阅卷与成绩' },
          component: () => import('@/views/grading/GradingView.vue'),
        },
        {
          path: 'analytics',
          name: 'analytics',
          meta: { title: '学情与统计' },
          component: () => import('@/views/modules/ModuleWorkbench.vue'),
          props: { moduleKey: 'analytics', title: '学情与统计', subtitle: 'ECharts 多维分析与学习报告' },
        },
        {
          path: 'files',
          name: 'files',
          meta: { title: '文件中心' },
          component: () => import('@/views/files/FileCenterView.vue'),
        },
        {
          path: 'monitor',
          name: 'monitor',
          meta: { title: '运维监控' },
          component: () => import('@/views/modules/ModuleWorkbench.vue'),
          props: { moduleKey: 'monitor', title: '运维监控', subtitle: '服务健康、接口性能、告警' },
        },
      ],
    },
  ],
})

router.beforeEach((to) => {
  const user = useUserStore()
  if (!to.meta.public && !user.accessToken) {
    return { name: 'login', query: { redirect: to.fullPath } }
  }
  return true
})

export default router
