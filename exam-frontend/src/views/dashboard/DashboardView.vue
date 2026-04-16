<script setup lang="ts">
import * as echarts from 'echarts'
import { onBeforeUnmount, onMounted, ref } from 'vue'

const chartEl = ref<HTMLDivElement | null>(null)
let chart: echarts.ECharts | null = null

onMounted(() => {
  if (!chartEl.value) return
  chart = echarts.init(chartEl.value, undefined, { renderer: 'canvas' })
  chart.setOption({
    backgroundColor: 'transparent',
    textStyle: { color: '#e2e8f0' },
    tooltip: { trigger: 'axis' },
    grid: { left: 36, right: 18, top: 40, bottom: 28 },
    legend: {
      data: ['参考人次', '及格率'],
      textStyle: { color: '#94a3b8' },
    },
    xAxis: {
      type: 'category',
      data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日'],
      axisLine: { lineStyle: { color: 'rgba(148,163,184,0.35)' } },
    },
    yAxis: [
      {
        type: 'value',
        name: '人次',
        splitLine: { lineStyle: { color: 'rgba(148,163,184,0.12)' } },
        axisLine: { lineStyle: { color: 'rgba(148,163,184,0.35)' } },
      },
      {
        type: 'value',
        name: '%',
        splitLine: { show: false },
        axisLabel: { formatter: '{value}%' },
      },
    ],
    series: [
      {
        name: '参考人次',
        type: 'bar',
        data: [320, 302, 301, 334, 390, 330, 420],
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#5eead4' },
            { offset: 1, color: '#0f766e' },
          ]),
          borderRadius: [10, 10, 4, 4],
        },
        barWidth: 18,
      },
      {
        name: '及格率',
        type: 'line',
        yAxisIndex: 1,
        smooth: true,
        data: [82, 84, 81, 86, 88, 90, 91],
        lineStyle: { width: 3, color: '#a78bfa' },
        areaStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: 'rgba(167,139,250,0.35)' },
            { offset: 1, color: 'rgba(15,23,42,0)' },
          ]),
        },
      },
    ],
  })
  window.addEventListener('resize', resize)
})

onBeforeUnmount(() => {
  window.removeEventListener('resize', resize)
  chart?.dispose()
})

function resize() {
  chart?.resize()
}
</script>

<template>
  <div class="dash">
    <div class="intro">
      <h2 class="we-display headline">今日学情脉搏</h2>
      <p class="sub">
        与文档一致的全链路能力：Redis 缓存答案、RocketMQ 异步通知、ElasticSearch 题库检索、Sentinel
        限流、Gateway 统一接入。下图仅为视觉化占位，可对接 statistics-service。
      </p>
    </div>

    <div class="grid">
      <div class="panel kpi">
        <p class="label">在考人数</p>
        <p class="value">1,286</p>
        <p class="hint">exam-core + WebSocket 实时扩展位</p>
      </div>
      <div class="panel kpi alt">
        <p class="label">客观题自动阅卷</p>
        <p class="value">98.2%</p>
        <p class="hint">score-service 批处理通道</p>
      </div>
      <div class="panel kpi alt2">
        <p class="label">异常行为拦截</p>
        <p class="value">37</p>
        <p class="hint">invigilate-service 审计留痕</p>
      </div>
    </div>

    <div ref="chartEl" class="chart glass-panel noise" />
  </div>
</template>

<style scoped lang="scss">
.dash {
  display: flex;
  flex-direction: column;
  gap: 18px;
}
.intro {
  max-width: 900px;
}
.headline {
  margin: 0 0 8px;
  font-size: 28px;
}
.sub {
  margin: 0;
  color: var(--we-muted);
  line-height: 1.7;
}

.grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 14px;
}
.panel {
  border-radius: 18px;
  padding: 16px 18px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  background: linear-gradient(160deg, rgba(94, 234, 212, 0.12), rgba(15, 23, 42, 0.35));
}
.panel.alt {
  background: linear-gradient(160deg, rgba(167, 139, 250, 0.14), rgba(15, 23, 42, 0.35));
}
.panel.alt2 {
  background: linear-gradient(160deg, rgba(251, 191, 36, 0.12), rgba(15, 23, 42, 0.35));
}
.label {
  margin: 0;
  color: var(--we-muted);
  font-size: 13px;
}
.value {
  margin: 8px 0 4px;
  font-family: 'Fraunces', serif;
  font-size: 32px;
}
.hint {
  margin: 0;
  color: #cbd5e1;
  font-size: 12px;
}

.chart {
  height: 360px;
  padding: 12px;
  border-radius: 20px;
}
</style>
