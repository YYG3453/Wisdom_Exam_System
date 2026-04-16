export type QuestionType = 'single' | 'multiple' | 'judge' | 'essay'

export type BankQuestion = {
  id: string
  title: string
  type: QuestionType
  options: string[]
  answer: string[]
  score: number
  sourceFile?: string
  createdAt: string
}

export type Paper = {
  id: string
  name: string
  duration: number
  passScore: number
  questionIds: string[]
  createdAt: string
}

const QKEY = 'wisdom_bank_questions'
const PKEY = 'wisdom_papers'

function safeRead<T>(key: string): T[] {
  const raw = localStorage.getItem(key)
  if (!raw) return []
  try {
    return JSON.parse(raw) as T[]
  } catch {
    return []
  }
}

function write<T>(key: string, list: T[]) {
  localStorage.setItem(key, JSON.stringify(list))
  window.dispatchEvent(new CustomEvent('wisdom-data-change'))
}

export function listQuestions() {
  return safeRead<BankQuestion>(QKEY).sort((a, b) => +new Date(b.createdAt) - +new Date(a.createdAt))
}

export function saveQuestions(items: Omit<BankQuestion, 'id' | 'createdAt'>[]) {
  const list = safeRead<BankQuestion>(QKEY)
  const now = new Date().toISOString()
  const normalized = items.map((i) => ({
    id: `q-${Date.now()}-${Math.random().toString(16).slice(2, 8)}`,
    createdAt: now,
    ...i,
  }))
  write(QKEY, [...normalized, ...list])
  return normalized.length
}

export function removeQuestion(id: string) {
  const list = safeRead<BankQuestion>(QKEY).filter((q) => q.id !== id)
  write(QKEY, list)
}

export function listPapers() {
  return safeRead<Paper>(PKEY).sort((a, b) => +new Date(b.createdAt) - +new Date(a.createdAt))
}

export function savePaper(paper: Omit<Paper, 'id' | 'createdAt'>) {
  const list = safeRead<Paper>(PKEY)
  const item: Paper = {
    id: `paper-${Date.now()}-${Math.random().toString(16).slice(2, 8)}`,
    createdAt: new Date().toISOString(),
    ...paper,
  }
  write(PKEY, [item, ...list])
  return item
}

export function removePaper(id: string) {
  const list = safeRead<Paper>(PKEY).filter((p) => p.id !== id)
  write(PKEY, list)
}

export function parseQuestionText(content: string, sourceFile?: string) {
  // 支持格式: type|title|opt1;opt2;opt3|answer1,answer2|score
  // 例如: single|TCP 三次握手顺序?|SYN;SYN/ACK;ACK|SYN/ACK|2
  const lines = content
    .split(/\r?\n/)
    .map((x) => x.trim())
    .filter((x) => x && !x.startsWith('#'))
  const parsed: Omit<BankQuestion, 'id' | 'createdAt'>[] = []
  for (const line of lines) {
    const parts = line.split('|')
    if (parts.length < 5) continue
    const type = parts[0].trim() as QuestionType
    if (!['single', 'multiple', 'judge', 'essay'].includes(type)) continue
    const title = parts[1].trim()
    const options = parts[2].split(';').map((x) => x.trim()).filter(Boolean)
    const answer = parts[3]
      .split(',')
      .map((x) => x.trim())
      .filter(Boolean)
    const score = Number(parts[4]) || 2
    if (!title || (!options.length && type !== 'essay') || !answer.length) continue
    parsed.push({ title, type, options, answer, score, sourceFile })
  }
  if (parsed.length) return parsed

  // 兜底支持普通问答 txt：
  // 1. 题目....
  // 答：xxxx
  const blocks = content
    .split(/\r?\n(?=\d+[\.、])/)
    .map((x) => x.trim())
    .filter(Boolean)

  const fallback: Omit<BankQuestion, 'id' | 'createdAt'>[] = []
  for (const block of blocks) {
    const lines = block
      .split(/\r?\n/)
      .map((x) => x.trim())
      .filter(Boolean)
    if (!lines.length) continue

    const title = lines[0].replace(/^\d+[\.、]\s*/, '').trim()
    const answerLine = lines.find((x) => /^(答[:：]|答案[:：])/.test(x))
    const answerText = answerLine?.replace(/^(答[:：]|答案[:：])/, '').trim() ?? ''
    const bodyText = lines.slice(1).join(' ')

    if (!title) continue

    const judgeHit = /是否|对不对|正确吗|可以吗|是否正确/.test(title) || /^(正确|错误|对|错)$/.test(answerText)
    if (judgeHit && answerText) {
      const normalized = /错|错误|不/.test(answerText) ? '错误' : '正确'
      fallback.push({
        title,
        type: 'judge',
        options: ['正确', '错误'],
        answer: [normalized],
        score: 2,
        sourceFile,
      })
      continue
    }

    fallback.push({
      title: bodyText ? `${title} ${bodyText}` : title,
      type: 'essay',
      options: [],
      answer: answerText ? [answerText] : ['参考答案待补充'],
      score: 5,
      sourceFile,
    })
  }
  return fallback
}
