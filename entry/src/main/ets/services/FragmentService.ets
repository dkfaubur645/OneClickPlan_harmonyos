import reminderAgent from '@ohos.reminderAgent'
import notificationManager from '@ohos.notificationManager'
import { FragmentTask } from '../common/Types'

interface ActionButton {
  title: string
  type: number
}

interface WantAgent {
  abilityName: string
  bundleName: string
  pkgName: string
}

interface ReminderRequest {
  reminderType: number
  triggerTimeInSeconds: number
  title: string
  content: string
  actionButton: [ActionButton, ActionButton?]
  wantAgent: WantAgent
  expires: boolean
}

export class FragmentService {
  private static instance: FragmentService = new FragmentService()
  private reminderIds: number[] = []
  private isInitialized: boolean = false
  private isSlotCreated: boolean = false

  private constructor() {}

  static getInstance(): FragmentService {
    return FragmentService.instance
  }

  async init(): Promise<boolean> {
    if (this.isInitialized) return true
    
    try {
      if (!this.isSlotCreated) {
        const slotType: notificationManager.SlotType = notificationManager.SlotType.CONTENT_INFORMATION
        await notificationManager.addSlot(slotType)
        this.isSlotCreated = true
      }
      this.isInitialized = true
      console.info('FragmentService initialized successfully')
      return true
    } catch (error) {
      console.error('Failed to initialize FragmentService:', error)
      return false
    }
  }

  async publishReminder(task: FragmentTask, intervalMinutes: number): Promise<number> {
    if (!this.isInitialized) {
      const initResult = await this.init()
      if (!initResult) {
        console.error('Failed to initialize FragmentService')
        return -1
      }
    }
    
    try {
      const actionBtn1: ActionButton = { title: '开始', type: 0 }
      const actionBtn2: ActionButton = { title: '完成', type: 1 }
      
      const wantAgentObj: WantAgent = {
        abilityName: 'EntryAbility',
        bundleName: 'com.example.oneclickplan',
        pkgName: 'com.example.oneclickplan'
      }
      
      const reminder: ReminderRequest = {
        reminderType: reminderAgent.ReminderType.REMINDER_TYPE_TIMER,
        triggerTimeInSeconds: intervalMinutes * 60,
        title: '碎片时间到！',
        content: task.title,
        actionButton: [actionBtn1, actionBtn2],
        wantAgent: wantAgentObj,
        expires: true
      }

      const reminderId: number = await reminderAgent.publishReminder(reminder as reminderAgent.ReminderRequest)
      this.reminderIds.push(reminderId)
      console.info(`Published reminder ${reminderId} for task ${task.title}`)
      return reminderId
    } catch (error) {
      console.error('Failed to publish reminder:', error)
      return -1
    }
  }

  async cancelReminder(reminderId: number): Promise<boolean> {
    try {
      await reminderAgent.cancelReminder(reminderId)
      const index: number = this.reminderIds.indexOf(reminderId)
      if (index > -1) {
        this.reminderIds.splice(index, 1)
      }
      console.info(`Cancelled reminder ${reminderId}`)
      return true
    } catch (error) {
      console.error('Failed to cancel reminder:', error)
      return false
    }
  }

  async cancelAllReminders(): Promise<void> {
    for (const id of this.reminderIds) {
      try {
        await reminderAgent.cancelReminder(id)
      } catch (error) {
        console.error(`Failed to cancel reminder ${id}:`, error)
      }
    }
    this.reminderIds = []
    console.info('All reminders cancelled')
  }

  getActiveReminderCount(): number {
    return this.reminderIds.length
  }

  isReminderActive(reminderId: number): boolean {
    return this.reminderIds.includes(reminderId)
  }
}

interface FragmentReminderConfig {
  task: FragmentTask
  intervalMinutes: number
  isActive: boolean
  reminderId?: number
  createTime: string
}
