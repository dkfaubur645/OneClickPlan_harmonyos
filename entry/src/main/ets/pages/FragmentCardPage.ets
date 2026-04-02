import { Constants } from '../common/Constants'
import { FragmentTask, FragmentConfig } from '../common/Types'
import { FragmentService } from '../services/FragmentService'
import { StorageManager } from '../common/StorageManager'
import router from '@ohos.router'
import { common } from '@kit.AbilityKit'
import { CalendarService } from '../common/CalendarService'

interface FragmentTasksData {
  version: string
  updateTime: string
  tasks: CategoryData[]
}

interface CategoryData {
  type: string
  category: string
  tasks: TaskData[]
}

interface TaskData {
  id: string
  title: string
  content: string[]
  duration: number
  description: string
}

interface TaskTypeItem {
  type: string
  name: string
  icon: string
}

@Entry
@Component
struct FragmentCardPage {
  @State currentTab: number = 0
  @State selectedType: string = 'WORD'
  @State selectedInterval: number = 10
  @State isServiceRunning: boolean = false
  @State currentTask: FragmentTask | null = null
  @State showTaskCard: boolean = false
  @State countdownSeconds: number = 0
  @State countdownActive: boolean = false
  @State todayCompleted: number = 0
  @State activeConfigs: FragmentConfig[] = []
  @State availableTasks: FragmentTask[] = []
  @State customInterval: number = 10
  @State showCustomIntervalDialog: boolean = false
  @State taskTypes: TaskTypeItem[] = [
    { type: 'WORD', name: '单词学习', icon: '📚' },
    { type: 'STRETCH', name: '拉伸放松', icon: '🧘' },
    { type: 'KNOWLEDGE', name: '知识卡片', icon: '📖' }
  ]
  
  private fragmentService: FragmentService = FragmentService.getInstance()
  private storageManager: StorageManager = StorageManager.getInstance()
  private calendarService: CalendarService = CalendarService.getInstance()
  private countdownTimer: number = -1
  private reminderId: number = -1

  async aboutToAppear(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await this.fragmentService.init()
      await this.storageManager.init(context)
      await this.calendarService.init(context)
      
      this.loadTodayStats()
      this.loadActiveConfigs()
      this.loadTasks()
    } catch (error) {
      console.error('Failed to initialize FragmentCardPage:', error)
    }
  }

  async aboutToDisappear(): Promise<void> {
    this.stopCountdown()
  }

  async loadTasks(): Promise<void> {
    try {
      const jsonStr: string = await this.getFragmentTasksFromRawfile()
      const data: FragmentTasksData = JSON.parse(jsonStr)
      
      let allTasks: FragmentTask[] = []
      
      for (const category of data.tasks) {
        for (const task of category.tasks) {
          const newTask: FragmentTask = {
            id: task.id,
            type: category.type as 'WORD' | 'STRETCH' | 'KNOWLEDGE',
            category: category.category,
            title: task.title,
            content: task.content,
            duration: task.duration,
            description: task.description
          }
          allTasks.push(newTask)
        }
      }
      
      this.availableTasks = allTasks
    } catch (error) {
      console.error('Failed to load tasks:', error)
      this.loadDefaultTasks()
    }
  }

  loadDefaultTasks(): void {
    this.availableTasks = [
      {
        id: 'default_word_1',
        type: 'WORD',
        category: '高频词',
        title: '4个高频词',
        content: ['abandon', 'absorb', 'abundant', 'accelerate'],
        duration: 120,
        description: '每天4个高频词'
      },
      {
        id: 'default_stretch_1',
        type: 'STRETCH',
        category: '肩颈放松',
        title: '肩颈1分钟',
        content: ['左右转头各5次', '上下点头各5次'],
        duration: 60,
        description: '久坐办公必备'
      },
      {
        id: 'default_knowledge_1',
        type: 'KNOWLEDGE',
        category: '冷知识',
        title: '3个冷知识',
        content: [
          '章鱼有3颗心脏',
          '香蕉是浆果，草莓不是',
          '北极熊的毛其实是透明的'
        ],
        duration: 60,
        description: '每天3个冷知识'
      }
    ]
  }

  private async getFragmentTasksFromRawfile(): Promise<string> {
    try {
      const context = getContext(this)
      const rawFile = context.resourceManager.getRawFileContentSync('fragment_tasks.json')
      return rawFile.toString()
    } catch (error) {
      console.error('Failed to read rawfile:', error)
      return ''
    }
  }

  async loadTodayStats(): Promise<void> {
    try {
      const stats = await this.storageManager.getFragmentStats()
      const today = new Date().toISOString().split('T')[0]
      
      if (stats.date === today) {
        this.todayCompleted = stats.count
      } else {
        this.todayCompleted = 0
      }
    } catch (error) {
      console.error('Failed to load stats:', error)
    }
  }

  async loadActiveConfigs(): Promise<void> {
    try {
      const configs = await this.storageManager.getFragmentConfigs()
      this.activeConfigs = configs.filter((c: FragmentConfig) => c.isActive)
      this.isServiceRunning = this.activeConfigs.length > 0
    } catch (error) {
      console.error('Failed to load configs:', error)
    }
  }

  async startFragmentService(): Promise<void> {
    const task = this.getRandomTaskByType(this.selectedType)
    if (!task) {
      AlertDialog.show({
        title: '提示',
        message: '暂无可用任务，请选择其他类型',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
      return
    }

    try {
      const calendarContent = task.content.join('\n') || '碎片任务'
      const calendarTitle = this.getTypeName(task.type) + ': ' + task.title
      
      const now = new Date()
      let eventCount = 0
      const maxEvents = 12
      const intervalMs = this.selectedInterval * 60 * 1000
      
      for (let i = 0; i < maxEvents; i++) {
        const eventTime = new Date(now.getTime() + intervalMs * i)
        const startTime = eventTime.getTime()
        const endTime = eventTime.getTime() + 5 * 60 * 1000
        
        const result = await this.calendarService.addFragmentEvent(
          calendarTitle,
          calendarContent,
          startTime,
          endTime
        )
        
        if (result) {
          eventCount++
        }
      }
      
      if (eventCount > 0) {
        this.isServiceRunning = true
        
        const config: FragmentConfig = {
          taskId: task.id,
          type: this.selectedType,
          interval: this.selectedInterval,
          isActive: true,
          startTime: new Date().toISOString()
        }
        
        const configs: FragmentConfig[] = await this.storageManager.getFragmentConfigs()
        configs.push(config)
        await this.storageManager.saveFragmentConfigs(configs)
        
        this.activeConfigs.push(config)
        
        AlertDialog.show({
          title: '启动成功',
          message: `已成功创建 ${eventCount} 个日程提醒！\n每隔 ${this.selectedInterval} 分钟会提醒一次：${task.title}\n请在日历应用中查看和管理。`,
          primaryButton: { value: '知道了', action: (): void => {} }
        })
      } else {
        AlertDialog.show({
          title: '启动失败',
          message: '无法创建日历提醒，可能是以下原因：\n• 未授予日历读写权限\n• 模拟器不支持日历功能\n\n请前往系统设置中检查日历权限设置。',
          primaryButton: { value: '确定', action: (): void => {} }
        })
      }
    } catch (error) {
      console.error('Failed to start fragment service:', error)
      AlertDialog.show({
        title: '启动失败',
        message: '创建提醒时出现错误，请稍后重试。',
        primaryButton: { value: '确定', action: (): void => {} }
      })
    }
  }

  async stopFragmentService(): Promise<void> {
    try {
      if (this.reminderId > 0) {
        await this.fragmentService.cancelReminder(this.reminderId)
      }
      
      this.isServiceRunning = false
      this.reminderId = -1
      
      const configs: FragmentConfig[] = await this.storageManager.getFragmentConfigs()
      for (let i = 0; i < configs.length; i++) {
        configs[i].isActive = false
      }
      await this.storageManager.saveFragmentConfigs(configs)
      
      this.activeConfigs = []
      
      AlertDialog.show({
        title: '已停止',
        message: '碎片卡片提醒已关闭',
        primaryButton: { value: '确定', action: (): void => {} }
      })
    } catch (error) {
      console.error('Failed to stop fragment service:', error)
    }
  }

  getRandomTaskByType(type: string): FragmentTask | null {
    const tasks = this.availableTasks.filter((t: FragmentTask) => t.type === type)
    if (tasks.length === 0) return null
    
    const randomIndex = Math.floor(Math.random() * tasks.length)
    return tasks[randomIndex]
  }

  getTypeName(type: string): string {
    const typeMap: Record<string, string> = {
      'WORD': '单词学习',
      'STRETCH': '拉伸放松',
      'KNOWLEDGE': '知识卡片'
    }
    return typeMap[type] || '任务'
  }

  getTypeIcon(type: string): string {
    const iconMap: Record<string, string> = {
      'WORD': 'app.media.ic_star',
      'STRETCH': 'app.media.ic_flower',
      'KNOWLEDGE': 'app.media.ic_document'
    }
    return iconMap[type] || 'app.media.ic_plan'
  }

  showTask(): void {
    this.showTaskCard = true
  }

  hideTask(): void {
    this.showTaskCard = false
    this.stopCountdown()
  }

  startCountdown(): void {
    if (this.currentTask && this.countdownSeconds === 0) {
      this.countdownSeconds = this.currentTask.duration
    }
    
    if (this.countdownSeconds <= 0) return
    
    this.countdownActive = true
    this.countdownTimer = setInterval((): void => {
      this.countdownSeconds--
      
      if (this.countdownSeconds <= 0) {
        this.stopCountdown()
        this.completeTask()
      }
    }, 1000)
  }

  stopCountdown(): void {
    this.countdownActive = false
    if (this.countdownTimer > 0) {
      clearInterval(this.countdownTimer)
      this.countdownTimer = -1
    }
  }

  async completeTask(): Promise<void> {
    try {
      if (this.currentTask) {
        const calendarContent = this.currentTask.content.join('\n') || '碎片任务'
        const calendarTitle = this.getTypeName(this.currentTask.type) + ': ' + this.currentTask.title
        
        const calendarResult = await this.calendarService.addSimpleEvent(
          calendarTitle,
          calendarContent,
          5
        )
        
        if (!calendarResult) {
          console.warn('Failed to write to calendar, but continue with task completion')
        }
      }
      
      const stats = await this.storageManager.getFragmentStats()
      const today = new Date().toISOString().split('T')[0]
      
      if (stats.date === today) {
        stats.count++
      } else {
        stats.date = today
        stats.count = 1
      }
      
      await this.storageManager.saveFragmentStats(stats)
      this.todayCompleted++
      
      this.hideTask()
      
      AlertDialog.show({
        title: '🎉 任务完成！',
        message: `已完成今日第${this.todayCompleted}个碎片任务${this.currentTask ? '\n已记录到日历' : ''}`,
        primaryButton: { value: '太棒了', action: (): void => {} }
      })
    } catch (error) {
      console.error('Failed to complete task:', error)
      AlertDialog.show({
        title: '完成失败',
        message: '记录任务时出现错误，但任务已完成',
        primaryButton: { value: '确定', action: (): void => {} }
      })
    }
  }

  formatTime(seconds: number): string {
    const mins = Math.floor(seconds / 60)
    const secs = seconds % 60
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`
  }

  onBackClick(): void {
    try {
      router.replaceUrl({ url: 'pages/InnovationPage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }

  build() {
    Stack() {
      Column() {
        Row()
          .width('100%')
          .height(24)
          .backgroundColor(Color.Transparent)
        
        Row() {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .onClick((): void => this.onBackClick())
          
          Text('碎片卡片')
            .fontSize(Constants.FONT_SIZE_LARGE)
            .fontWeight(FontWeight.Bold)
            .fontColor(Constants.TEXT_PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
          
          Text(`今日完成 ${this.todayCompleted}`)
            .fontSize(Constants.FONT_SIZE_SMALL)
            .fontColor(Constants.TEXT_SECONDARY)
        }
        .width('100%')
        .height(Constants.HEADER_HEIGHT)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .expandSafeArea()
        
        Scroll() {
          Column() {
            Column() {
              Text('💡 碎片时间管理')
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ bottom: 8 })
              
              Text('设置提醒间隔，到点自动弹出微任务，充分利用零散时间')
                .fontSize(Constants.FONT_SIZE_SMALL)
                .fontColor(Constants.TEXT_SECONDARY)
                .lineHeight(20)
            }
            .width('100%')
            .padding(20)
            .alignItems(HorizontalAlign.Start)
            .backgroundColor(Color.White)
            .margin({ top: 12 })
            
            Column() {
              Text('选择任务类型')
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ bottom: 16 })
                .textAlign(TextAlign.Start)
              
              Row() {
                ForEach(this.taskTypes, (item: TaskTypeItem) => {
                  Column() {
                    Text(item.icon)
                      .fontSize(28)
                      .margin({ bottom: 8 })
                    
                    Text(item.name)
                      .fontSize(Constants.FONT_SIZE_SMALL)
                      .fontColor(this.selectedType === item.type ? Color.White : Constants.TEXT_PRIMARY)
                  }
                  .width('30%')
                  .height(80)
                  .backgroundColor(this.selectedType === item.type ? Constants.PRIMARY_COLOR : '#F5F5F5')
                  .borderRadius(12)
                  .justifyContent(FlexAlign.Center)
                  .onClick((): void => {
                    this.selectedType = item.type
                  })
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .margin({ top: 12 })
            
            Column() {
              Text('设置提醒间隔')
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ bottom: 16 })
                .textAlign(TextAlign.Start)
              
              Row() {
                ForEach([10, 20, 30, 45, 60], (interval: number) => {
                  Column() {
                    Text(`${interval}分钟`)
                      .fontSize(Constants.FONT_SIZE_SMALL)
                      .fontColor(this.selectedInterval === interval ? Color.White : Constants.TEXT_PRIMARY)
                  }
                  .width('18%')
                  .height(48)
                  .backgroundColor(this.selectedInterval === interval ? Constants.PRIMARY_COLOR : '#F5F5F5')
                  .borderRadius(8)
                  .justifyContent(FlexAlign.Center)
                  .onClick((): void => {
                    this.selectedInterval = interval
                  })
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              .margin({ bottom: 12 })
              
              Row() {
                Text('或自定义时间')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
                
                Blank()
                
                Text(`${this.customInterval}分钟`)
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.PRIMARY_COLOR)
                  .fontWeight(FontWeight.Bold)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .fillColor(Constants.TEXT_SECONDARY)
                  .margin({ left: 4 })
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .onClick((): void => {
                this.showCustomIntervalDialog = true
              })
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .margin({ top: 12 })
            
            Column() {
              Row() {
                Image($r('app.media.ic_check'))
                  .width(20)
                  .height(20)
                  .fillColor(Constants.PRIMARY_COLOR)
                  .margin({ right: 12 })
                
                Text('离线可用')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                
                Blank()
                
                Text('飞行模式也支持')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .width('100%')
              .padding(16)
              
              Divider()
                .color('#F0F0F0')
                .strokeWidth(1)
              
              Row() {
                Image($r('app.media.ic_flower'))
                  .width(20)
                  .height(20)
                  .fillColor('#FF6B35')
                  .margin({ right: 12 })
                
                Text('自动记录')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                
                Blank()
                
                Text('完成后写日历')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .width('100%')
              .padding(16)
            }
            .width('100%')
            .backgroundColor(Color.White)
            .margin({ top: 12 })
            
            if (this.isServiceRunning) {
              Column() {
                Text('⏰ 正在运行中')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FF6B35')
                  .margin({ bottom: 12 })
                
                Row() {
                  ForEach(this.activeConfigs, (config: FragmentConfig) => {
                    Text(`${this.getTypeName(config.type)} · ${config.interval}分钟`)
                      .fontSize(Constants.FONT_SIZE_SMALL)
                      .fontColor(Constants.TEXT_SECONDARY)
                      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                      .backgroundColor('#FFF3E0')
                      .borderRadius(16)
                  })
                }
                .margin({ bottom: 16 })
                
                Button('停止提醒', { type: ButtonType.Normal })
                  .width('100%')
                  .height(48)
                  .backgroundColor('#FF6B6B')
                  .fontColor(Color.White)
                  .borderRadius(24)
                  .onClick((): void => {
                    this.stopFragmentService().then().catch()
                  })
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#FFF8F0')
              .margin({ top: 12 })
              .borderRadius(12)
            } else {
              Button(this.isServiceRunning ? '运行中...' : '🚀 启动碎片卡片', { type: ButtonType.Normal })
                .width('100%')
                .height(56)
                .backgroundColor(Constants.PRIMARY_COLOR)
                .fontColor(Color.White)
                .fontSize(Constants.FONT_SIZE_LARGE)
                .fontWeight(FontWeight.Bold)
                .borderRadius(28)
                .margin({ top: 20, left: 20, right: 20 })
                .onClick((): void => {
                  this.startFragmentService().then().catch()
                })
            }
            
            Column() {
              Text('📖 使用说明')
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ bottom: 12 })
                .textAlign(TextAlign.Start)
              
              Text('① 点击上方"启动碎片卡片"按钮\n② 设置任务类型和时间间隔\n③ 到点后会自动弹出任务卡片（无需联网）\n④ 点击"开始"完成倒计时\n⑤ 完成后自动记录到日历')
                .fontSize(Constants.FONT_SIZE_SMALL)
                .fontColor(Constants.TEXT_SECONDARY)
                .lineHeight(22)
            }
            .width('100%')
            .padding(20)
            .backgroundColor(Color.White)
            .margin({ top: 12, bottom: 20 })
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Constants.SECONDARY_COLOR)
      
      if (this.showTaskCard) {
        Stack() {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0,0,0,0.5)')
            .onClick((): void => this.hideTask())
          
          Column() {
            Row() {
              Image($r('app.media.ic_back'))
                .width(24)
                .height(24)
                .fillColor(Constants.TEXT_SECONDARY)
                .onClick((): void => this.hideTask())
              
              Blank()
              
              Text(this.getTypeName(this.currentTask?.type || ''))
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
            }
            .width('100%')
            .padding(16)
            
            Column() {
              Text(this.currentTask?.title || '')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ bottom: 20 })
              
              if (this.currentTask?.content && this.currentTask.content.length > 0) {
                Column() {
                  ForEach(this.currentTask.content, (item: string, index: number) => {
                    Row() {
                      Text(`${index + 1}`)
                        .fontSize(14)
                        .fontWeight(FontWeight.Bold)
                        .fontColor(Color.White)
                        .width(24)
                        .height(24)
                        .backgroundColor(Constants.PRIMARY_COLOR)
                        .borderRadius(12)
                        .textAlign(TextAlign.Center)
                      
                      Text(item)
                        .fontSize(18)
                        .fontColor(Constants.TEXT_PRIMARY)
                        .margin({ left: 12 })
                    }
                    .width('100%')
                    .margin({ bottom: 12 })
                    .alignItems(VerticalAlign.Center)
                  })
                }
                .width('100%')
                .margin({ bottom: 20 })
              }
              
              if (this.countdownSeconds > 0) {
                Text(this.formatTime(this.countdownSeconds))
                  .fontSize(48)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.PRIMARY_COLOR)
                  .margin({ bottom: 20 })
              }
              
              if (!this.countdownActive) {
                Button('开始', { type: ButtonType.Normal })
                  .width('80%')
                  .height(48)
                  .backgroundColor(Constants.PRIMARY_COLOR)
                  .fontColor(Color.White)
                  .fontSize(Constants.FONT_SIZE_LARGE)
                  .fontWeight(FontWeight.Bold)
                  .borderRadius(24)
                  .onClick((): void => this.startCountdown())
              } else {
                Row() {
                  Button('完成', { type: ButtonType.Normal })
                    .width('40%')
                    .height(48)
                    .backgroundColor('#FF6B6B')
                    .fontColor(Color.White)
                    .fontSize(Constants.FONT_SIZE_MEDIUM)
                    .fontWeight(FontWeight.Bold)
                    .borderRadius(24)
                    .onClick((): void => {
                      this.completeTask().then().catch()
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
              }
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .padding(20)
          }
          .width('90%')
          .height('70%')
          .backgroundColor(Color.White)
          .borderRadius(20)
          .position({ x: '5%', y: '15%' })
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
      }

      if (this.showCustomIntervalDialog) {
        Stack() {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0,0,0,0.5)')
            .onClick((): void => {
              this.showCustomIntervalDialog = false
            })
          
          Column() {
            Text('自定义提醒间隔')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 20 })
            
            Text('设置每隔多少分钟提醒一次')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ bottom: 20 })
            
            Row() {
              TextInput({ text: this.customInterval.toString() })
                .type(InputType.Number)
                .width(100)
                .height(48)
                .backgroundColor('#F5F5F5')
                .borderRadius(8)
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .onChange((value: string) => {
                  const num = parseInt(value)
                  if (!isNaN(num) && num > 0 && num <= 120) {
                    this.customInterval = num
                  }
                })
              
              Text('分钟')
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ left: 12 })
            }
            .margin({ bottom: 24 })
            
            Row() {
              Button('取消', { type: ButtonType.Normal })
                .width(100)
                .height(44)
                .backgroundColor('#F5F5F5')
                .fontColor(Constants.TEXT_PRIMARY)
                .borderRadius(22)
                .onClick((): void => {
                  this.showCustomIntervalDialog = false
                })
              
              Button('确定', { type: ButtonType.Normal })
                .width(100)
                .height(44)
                .backgroundColor(Constants.PRIMARY_COLOR)
                .fontColor(Color.White)
                .borderRadius(22)
                .margin({ left: 16 })
                .onClick((): void => {
                  this.selectedInterval = this.customInterval
                  this.showCustomIntervalDialog = false
                })
            }
          }
          .width(280)
          .padding(24)
          .backgroundColor(Color.White)
          .borderRadius(16)
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.SECONDARY_COLOR)
  }
}
