// 文字封面配置接口
export interface TextCover {
  backgroundColor: string
  textColor: string
}

// 计划类型枚举
export enum PlanCategory {
  HOT = '热门',
  ALL = '全部',
  LIGHT = '轻计划',
  FITNESS = '健身',
  DAILY = '日常',
  STUDY = '学习',
  ADVENTURE = '城市探险',
  FOOD = '美食',
  PET = '萌宠',
  WILD = '撒野',
  TRAVEL = '旅游',
  LIFE = '生活',
  WORK = '工作',
  SPORT = '运动',
  DISCIPLINE = '自律',
  COFFEE = '咖啡',
  FUN = '玩乐',
  READING = '读书',
  MUSIC = '音乐',
  PHOTOGRAPHY = '摄影',
  PAINTING = '绘画',
  HANDCRAFT = '手工',
  COOKING = '烹饪',
  GARDENING = '园艺',
  YOGA = '瑜伽',
  MEDITATION = '冥想',
  WRITING = '写作',
  PROGRAMMING = '编程',
  DESIGN = '设计',
  INVESTMENT = '投资'
}

// 计划状态枚举
export enum PlanStatus {
  PUBLISHED = '发布',
  COLLECTED = '收藏',
  IN_PROGRESS = '执行中',
  DRAFT = '草稿'
}

// 点赞结果接口
export interface LikeResult {
  isLiked: boolean
  likes: number
}

// 计划项接口
export interface PlanItem {
  id: string
  title: string
  description: string
  coverImage: ResourceStr
  categories: PlanCategory[]
  publisher: Publisher
  likes: number
  publishDate: string
  tasks?: string[]
  content?: PlanContent
  status?: PlanStatus
  isDraft?: boolean
  publishTime?: string
}

// 发布者接口
export interface Publisher {
  id: string
  name: string
  avatar: ResourceStr
}

// 计划内容接口
export interface PlanContent {
  method: string[]
  schedule: ScheduleItem[]
  tips: string[]
}

// 时间安排项接口
export interface ScheduleItem {
  time: string
  activity: string
}

// 用户信息接口
export interface UserInfo {
  id: string
  name: string
  avatar: ResourceStr
  motto: string
  riceGrains: number
}

// 设置项接口
export interface SettingItem {
  id: string
  title: string
  icon: ResourceStr
  action: () => void
}

// 待办事项接口
export interface TodoItem {
  id: string
  content: string
  completed: boolean
  createTime: string
}

// 碎片任务接口
export interface FragmentTask {
  id: string
  type: 'WORD' | 'STRETCH' | 'KNOWLEDGE'
  category: string
  title: string
  content: string[]
  duration: number
  description: string
}

// 打卡热力图数据接口
export interface HeatmapData {
  date: string
  count: number
  level: number
}

// 勋章接口
export interface Medal {
  id: string
  name: string
  description: string
  icon: ResourceStr
  unlocked: boolean
  unlockDate?: string
}

// 计划适配配置接口
export interface PlanAdaptation {
  planId: string
  userLevel: 'beginner' | 'intermediate' | 'advanced'
  dailyTime: number
  scenario: string
  adaptedTasks: string[]
}

// 习惯统计接口
export interface HabitStats {
  currentStreak: number
  longestStreak: number
  totalDays: number
  lastCheckDate: string
}

// 碎片任务统计接口
export interface FragmentStats {
  date: string
  count: number
}

// 碎片任务配置接口
export interface FragmentConfig {
  taskId: string
  type: string
  interval: number
  isActive: boolean
  startTime: string
}
