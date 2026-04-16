<script setup lang="ts">
import { ref } from 'vue'
import { ElMessage } from 'element-plus'
import type { UploadFile } from 'element-plus'
import { parseQuestionText, saveQuestions } from '@/services/bank'

const sample = `# 每行一题：type|title|opt1;opt2;opt3|answer1,answer2|score
single|TCP 三次握手第二步是?|SYN;SYN/ACK;ACK|SYN/ACK|2
multiple|关系型数据库特性?|事务;主外键;文档模型;SQL|事务,主外键,SQL|4
judge|Redis 适合缓存场景?|正确;错误|正确|2`

const raw = ref(sample)
const filename = ref('manual-input.txt')
const parsedCount = ref(0)
const encoding = ref<'utf-8' | 'gbk'>('utf-8')

function importFromText() {
  const parsed = parseQuestionText(raw.value, filename.value)
  if (!parsed.length) {
    ElMessage.warning('没有解析到有效题目，请检查格式')
    return
  }
  const n = saveQuestions(parsed)
  parsedCount.value = n
  ElMessage.success(`已导入 ${n} 道题到题库`)
}

function onFileChange(uploadFile: UploadFile) {
  const file = uploadFile.raw
  if (!file) return
  filename.value = file.name
  const reader = new FileReader()
  reader.onload = () => {
    const buf = reader.result
    if (!(buf instanceof ArrayBuffer)) {
      raw.value = String(buf || '')
      return
    }
    try {
      const dec = new TextDecoder(encoding.value)
      raw.value = dec.decode(buf)
    } catch {
      // 某些浏览器可能不支持 gbk，降级为 utf-8
      const dec = new TextDecoder('utf-8')
      raw.value = dec.decode(buf)
      ElMessage.warning('当前浏览器不支持 GBK 解码，已按 UTF-8 尝试解析')
    }
  }
  reader.readAsArrayBuffer(file)
}
</script>

<template>
  <div class="wrap">
    <header>
      <h2 class="we-display title">文件中心</h2>
      <p class="sub">上传题目文本后自动解析并写入题库（支持单选/多选/判断）</p>
    </header>

    <section class="glass-panel panel">
      <div class="actions">
        <el-upload
          :auto-upload="false"
          :show-file-list="false"
          accept=".txt,.csv"
          :on-change="onFileChange"
        >
          <el-button type="primary" plain>选择文件（txt/csv）</el-button>
        </el-upload>
        <el-radio-group v-model="encoding" size="small">
          <el-radio-button label="utf-8">UTF-8</el-radio-button>
          <el-radio-button label="gbk">GBK/ANSI</el-radio-button>
        </el-radio-group>
        <el-button type="primary" @click="importFromText">解析并导入题库</el-button>
      </div>
      <p class="hint">当前文件：{{ filename }}；编码：{{ encoding.toUpperCase() }}；上次导入：{{ parsedCount }} 题</p>
      <el-input v-model="raw" type="textarea" :rows="14" />
    </section>
  </div>
</template>

<style scoped lang="scss">
.wrap { display: flex; flex-direction: column; gap: 12px; }
.title { margin: 0; font-size: 28px; }
.sub { margin: 6px 0 0; color: var(--we-muted); }
.panel { border-radius: 16px; padding: 14px; display: flex; flex-direction: column; gap: 10px; }
.actions { display: flex; gap: 10px; flex-wrap: wrap; }
.hint { margin: 0; color: #cbd5e1; font-size: 13px; }
</style>
