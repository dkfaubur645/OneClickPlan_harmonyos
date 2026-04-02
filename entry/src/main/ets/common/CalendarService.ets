import { PlanItem, PlanContent, ScheduleItem } from './Types'
import { common, Want } from '@kit.AbilityKit'
import abilityAccessCtrl from '@ohos.abilityAccessCtrl'
import calendarManager from '@ohos.calendarManager'
import preferences from '@ohos.data.preferences'

// 统一的事件结构，便于未来切换到 @ohos.calendarManager 真机写入
interface CalendarEvent {
  title: string
  description: string
  startTime: number
  endTime: number
  isAllDay: boolean
  location?: string
  remindMinutes?: number[] // 提前多少分钟提醒，如 [1440, 60, 15]
}

interface AddResult {
  success: boolean
  message: string
  events?: CalendarEvent[]
}

// 新增：明确声明权限请求结果类型，避免使用内联对象字面量类型
interface RequestPermissionsResult {
  authResults: number[]
}

export class CalendarService {
  private static instance: CalendarService
  private context: common.UIAbilityContext | null = null
  // 新增：日历管理器与账户配置
  private calendarMgr: calendarManager.CalendarManager | null = null
  private calendar: calendarManager.Calendar | null = null
  private readonly myCalendarAccount: calendarManager.CalendarAccount = {
    name: 'OneClickPlan',
    type: calendarManager.CalendarType.LOCAL,
    displayName: 'OneClickPlan'
  }
  private readonly config: calendarManager.CalendarConfig = {
    enableReminder: true
  }

  static getInstance(): CalendarService {
    if (!CalendarService.instance) {
      CalendarService.instance = new CalendarService()
    }
    return CalendarService.instance
  }

  async init(context: common.UIAbilityContext): Promise<void> {
    this.context = context
    // 初始化 CalendarManager
    try {
      this.calendarMgr = calendarManager.getCalendarManager(this.context)
    } catch (err) {
      console.error('getCalendarManager error:', err)
      this.calendarMgr = null
    }
  }

  // 申请日历权限（READ + WRITE）
  async ensureCalendarPermissions(): Promise<boolean> {
    try {
      if (!this.context) return false
      const atManager = abilityAccessCtrl.createAtManager()
      const permissions: Array<string> = [
        'ohos.permission.READ_CALENDAR',
        'ohos.permission.WRITE_CALENDAR'
      ]
      // 以函数签名断言的方式调用，兼容不同 SDK 的类型定义且不使用 any/unknown
      const req = atManager.requestPermissionsFromUser as (
        ctx: common.UIAbilityContext,
        perms: Array<string>
      ) => Promise<RequestPermissionsResult>
      const result = await req(this.context, permissions)
      const authResults: number[] = result.authResults
      const granted = authResults.every((v: number) => v === 0)
      return granted
    } catch (err) {
      console.error('ensureCalendarPermissions error:', err)
      return false
    }
  }

  // 将计划转换为一组可写入日历的事件
  buildEvents(plan: PlanItem, content: PlanContent): CalendarEvent[] {
    const events: CalendarEvent[] = []
    const base = new Date()
    // 默认使用“明天”的日期
    const targetDate = new Date(base)
    targetDate.setDate(base.getDate() + 1)

    // 生成详细描述
    let description: string = plan.description || ''
    if (content?.method && content.method.length > 0) {
      description += (description ? '\n\n' : '') + '执行方法:\n'
      content.method.forEach((m, i) => description += `${i + 1}. ${m}\n`)
    }
    if (content?.tips && content.tips.length > 0) {
      description += (description ? '\n' : '') + '小贴士:\n'
      content.tips.forEach(t => description += `• ${t}\n`)
    }

    const remindMinutes = [1440, 60, 15]

    const schedule = (content?.schedule || []) as ScheduleItem[]
    if (schedule.length === 0) {
      // 无具体时段：创建一个“全天”事件
      const start = new Date(targetDate)
      start.setHours(0, 0, 0, 0)
      const end = new Date(targetDate)
      end.setHours(23, 59, 59, 999)
      events.push({
        title: `📅 ${plan.title}`,
        description,
        startTime: start.getTime(),
        endTime: end.getTime(),
        isAllDay: true,
        remindMinutes
      })
      return events
    }

    // 逐条解析 time 文本，支持 "HH:mm -HH:mm"、"HH:mm-HH:mm"、"HH:mm"
    schedule.forEach(item => {
      const parsed = this.parseTimeRange(item.time, targetDate)
      if (parsed) {
        // const [start, end, isAllDay] = parsed  // ArkTS 不支持解构声明
        const start = parsed[0]
        const end = parsed[1]
        const isAllDay = parsed[2]
        events.push({
          title: `📅 ${plan.title} · ${item.activity}`,
          description,
          startTime: start.getTime(),
          endTime: end.getTime(),
          isAllDay,
          remindMinutes
        })
      } else {
        // 解析失败则兜底放入全天事件（避免丢数据）
        const start = new Date(targetDate)
        start.setHours(0, 0, 0, 0)
        const end = new Date(targetDate)
        end.setHours(23, 59, 59, 999)
        events.push({
          title: `📅 ${plan.title} · ${item.activity}`,
          description,
          startTime: start.getTime(),
          endTime: end.getTime(),
          isAllDay: true,
          remindMinutes
        })
      }
    })

    return events
  }

  // 解析 "HH:mm -HH:mm"、"HH:mm-HH:mm" 或 "HH:mm:HH:mm"，返回 [start, end, isAllDay]
  private parseTimeRange(raw: string, day: Date): [Date, Date, boolean] | null {
    if (!raw || raw.trim().length === 0) return null
    const text = raw.replace(/\s+/g, '')

    // 同时支持以 '-' 或 ':' 作为两个时间点之间的分隔符
    const rangeMatch = text.match(/^(\d{2}:\d{2})[-:](\d{2}:\d{2})$/)
    if (rangeMatch) {
      const start = this.merge(day, rangeMatch[1])
      const end = this.merge(day, rangeMatch[2])
      // 处理 24:00 -> 当天末尾
      if (rangeMatch[2] === '24:00') {
        end.setHours(23, 59, 59, 999)
      }
      if (end.getTime() <= start.getTime()) {
        // 如果结束早于开始，默认延长1小时
        end.setTime(start.getTime() + 60 * 60 * 1000)
      }
      return [start, end, false]
    }

    const pointMatch = text.match(/^(\d{2}:\d{2})$/)
    if (pointMatch) {
      const start = this.merge(day, pointMatch[1])
      const end = new Date(start)
      end.setMinutes(start.getMinutes() + 60) // 单点默认 1 小时
      return [start, end, false]
    }

    return null
  }

  private merge(day: Date, hhmm: string): Date {
    const parts = hhmm.split(':').map(s => parseInt(s))
    const hh = parts[0]
    const mm = parts[1]
    const d = new Date(day)
    d.setHours(hh, mm, 0, 0)
    return d
  }

  // 新增：获取或创建日历账户，并设置提醒配置
  private async ensureCalendarReady(): Promise<boolean> {
    if (!this.context) return false
    if (!this.calendarMgr) {
      try {
        this.calendarMgr = calendarManager.getCalendarManager(this.context)
      } catch (err) {
        console.error('getCalendarManager error:', err)
        return false
      }
    }
    try {
      // 先尝试获取既有账户
      this.calendar = await this.calendarMgr.getCalendar(this.myCalendarAccount)
    } catch (_) {
      // 若不存在则创建
      try {
        this.calendar = await this.calendarMgr.createCalendar(this.myCalendarAccount)
      } catch (err) {
        console.error('createCalendar error:', err)
        this.calendar = null
      }
    }
    if (!this.calendar) return false
    // 设置提醒配置
    try {
      await this.calendar.setConfig(this.config)
    } catch (err) {
      console.error('setConfig error:', err)
      // 配置失败不阻塞后续添加事件
    }
    return true
  }

  // 添加到系统日历（真实写入 calendarManager）
  async addPlanToCalendar(plan: PlanItem, content: PlanContent): Promise<AddResult> {
    // 1) 权限
    const granted = await this.ensureCalendarPermissions()
    if (!granted) {
      return { success: false, message: '未获得日历权限，无法写入系统日历。请在系统设置中开启读写日历权限后重试。' }
    }

    // 2) 确保日历账户就绪
    const ready = await this.ensureCalendarReady()
    if (!ready || !this.calendar) {
      return { success: false, message: '未能初始化系统日历账户，请稍后重试或在真机上运行。' }
    }

    // 3) 构造事件列表
    const events = this.buildEvents(plan, content)

    // 4) 写入系统日历
    const createdIds: number[] = []
    for (let i = 0; i < events.length; i++) {
      const e = events[i]
      const event: calendarManager.Event = {
        title: e.title,
        location: { location: '' },
        type: calendarManager.EventType.NORMAL,
        startTime: e.startTime,
        endTime: e.endTime,
        reminderTime: e.remindMinutes || []
      }
      try {
        const id = await this.calendar.addEvent(event)
        createdIds.push(id)
      } catch (err) {
        console.error('addEvent error:', err)
        // 若单条失败，继续尝试后续条目
      }
    }

    const lines: string[] = []
    for (let i = 0; i < Math.min(3, events.length); i++) {
      const ev = events[i]
      const start = new Date(ev.startTime)
      const end = new Date(ev.endTime)
      lines.push(`${i + 1}. ${ev.isAllDay ? '全天' : `${this.format(start)} ~ ${this.format(end)}`}`)
    }
    if (events.length > 3) {
      lines.push(`… 共 ${events.length} 条`)
    }

    const msg = createdIds.length > 0
      ? `已成功写入系统日历，共 ${createdIds.length} 条：\n${lines.join('\n')}`
      : '尝试写入系统日历失败，请确认在真机或具备 CalendarKit 能力的模拟器上运行。'

    // 新增：将最近写入的事件列表持久化，便于月/周视图展示日程点
    try {
      if (this.context) {
        const opts: preferences.Options = { name: 'oneclickplan_schedule' }
        const prefs = preferences.getPreferencesSync(this.context, opts)
        prefs.putSync('lastAddedEvents', JSON.stringify(events))
        prefs.flush()
      }
    } catch (e) {
      console.error('preferences persist error:', e)
    }

    return {
      success: createdIds.length > 0,
      message: msg,
      events
    }
  }

  // 新增：尝试打开系统日历应用（根据常见候选逐一尝试）
  async openCalendarApp(): Promise<boolean> {
    if (!this.context) return false
    const candidates: Want[] = [
      // HarmonyOS/华为日历（可能的 Ability 名称，设备差异较大，逐一尝试）
      { bundleName: 'com.huawei.calendar', abilityName: 'MainAbility' } as Want,
      { bundleName: 'com.huawei.calendar', abilityName: 'CalendarAbility' } as Want,
      // AOSP/部分兼容设备
      { bundleName: 'com.android.calendar', abilityName: 'com.android.calendar.AllInOneActivity' } as Want
    ]
    for (let i = 0; i < candidates.length; i++) {
      const want = candidates[i]
      try {
        await this.context.startAbility(want)
        return true
      } catch (err) {
        // 尝试下一个候选
      }
    }
    // 兜底：尝试仅以 action 打开（可能无效，但不抛错）
    try {
      await this.context.startAbility({ action: 'ohos.want.action.view' } as Want)
      return true
    } catch (_) {}
    return false
  }

  private two(n: number): string { return n < 10 ? `0${n}` : `${n}` }
  private format(d: Date): string {
    return `${this.two(d.getMonth() + 1)}-${this.two(d.getDate())} ${this.two(d.getHours())}:${this.two(d.getMinutes())}`
  }
  
  async addSimpleEvent(title: string, description: string, durationMinutes: number = 5): Promise<boolean> {
    if (!this.context) return false
    
    try {
      const granted = await this.ensureCalendarPermissions()
      if (!granted) {
        console.warn('No calendar permissions for addSimpleEvent')
        return false
      }
      
      const ready = await this.ensureCalendarReady()
      if (!ready || !this.calendar) {
        console.warn('Calendar not ready for addSimpleEvent')
        return false
      }
      
      const now = new Date()
      const startTime = now.getTime()
      const endTime = now.getTime() + durationMinutes * 60 * 1000
      
      const event: calendarManager.Event = {
        title: title,
        location: { location: '' },
        type: calendarManager.EventType.NORMAL,
        startTime: startTime,
        endTime: endTime,
        reminderTime: [5]
      }
      
      await this.calendar.addEvent(event)
      return true
    } catch (error) {
      console.error('addSimpleEvent error:', error)
      return false
    }
  }

  async addFragmentEvent(title: string, description: string, startTime: number, endTime: number): Promise<boolean> {
    if (!this.context) return false
    
    try {
      const granted = await this.ensureCalendarPermissions()
      if (!granted) {
        console.warn('No calendar permissions for addFragmentEvent')
        return false
      }
      
      const ready = await this.ensureCalendarReady()
      if (!ready || !this.calendar) {
        console.warn('Calendar not ready for addFragmentEvent')
        return false
      }
      
      const event: calendarManager.Event = {
        title: title,
        location: { location: '' },
        type: calendarManager.EventType.NORMAL,
        startTime: startTime,
        endTime: endTime,
        reminderTime: [1]
      }
      
      await this.calendar.addEvent(event)
      return true
    } catch (error) {
      console.error('addFragmentEvent error:', error)
      return false
    }
  }
}