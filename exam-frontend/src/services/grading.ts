export type SubmissionStatus = '待处理' | '已完成'

export type ExamSubmission = {
  id: string
  sessionId: string
  sessionTitle: string
  submitAt: string
  answers: Record<string, string[]>
  objectiveScore: number
  subjectiveScore: number
  totalScore: number
  status: SubmissionStatus
  grader?: string
  comment?: string
}

const KEY = 'wisdom_exam_submissions'

function readAll(): ExamSubmission[] {
  const raw = localStorage.getItem(KEY)
  if (!raw) return []
  try {
    return JSON.parse(raw) as ExamSubmission[]
  } catch {
    return []
  }
}

function writeAll(list: ExamSubmission[]) {
  localStorage.setItem(KEY, JSON.stringify(list))
}

export function listSubmissions() {
  return readAll().sort((a, b) => +new Date(b.submitAt) - +new Date(a.submitAt))
}

export function saveSubmission(payload: Omit<ExamSubmission, 'id'>) {
  const list = readAll()
  const item: ExamSubmission = {
    id: `sub-${Date.now()}-${Math.random().toString(16).slice(2, 7)}`,
    ...payload,
  }
  list.unshift(item)
  writeAll(list)
  return item
}

export function gradeSubmission(id: string, patch: { subjectiveScore: number; grader: string; comment?: string }) {
  const list = readAll()
  const idx = list.findIndex((x) => x.id === id)
  if (idx < 0) return null
  const item = list[idx]
  item.subjectiveScore = patch.subjectiveScore
  item.totalScore = item.objectiveScore + patch.subjectiveScore
  item.grader = patch.grader
  item.comment = patch.comment
  item.status = '已完成'
  list[idx] = item
  writeAll(list)
  return item
}
