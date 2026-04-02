import { Constants } from '../common/Constants'
import { StorageManager } from '../common/StorageManager'
import { TodoItem } from '../common/Types'
import router from '@ohos.router'
import { common } from '@kit.AbilityKit'

interface PlanConflict {
  plan1: TodoItem
  plan2: TodoItem
  conflictType: string
  time1: string
  time2: string
  solution: string
}

interface AdjustmentOption {
  type: string
  title: string
  description: string
  icon: string
}

@Entry
@Component
struct FlexAdjustPage {
  @State conflicts: PlanConflict[] = []
  @State hasConflicts: boolean = false
  @State adjustmentOptions: AdjustmentOption[] = [
    { type: 'delay', title: '顺延到明天', description: '将冲突的任务推迟到明天完成', icon: '📅' },
    { type: 'compress', title: '压缩时长', description: '缩短任务时间以避免冲突', icon: '⏰' },
    { type: 'replace', title: '替换任务', description: '用其他同类任务替换', icon: '🔄' },
    { type: 'skip', title: '跳过今天', description: '今天暂时跳过该任务', icon: '⏭️' }
  ]
  
  private storageManager: StorageManager = StorageManager.getInstance()
  private plans: TodoItem[] = []

  async aboutToAppear(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await this.storageManager.init(context)
      
      await this.loadPlans()
      this.detectConflicts()
    } catch (error) {
      console.error('Failed to initialize FlexAdjustPage:', error)
    }
  }

  async loadPlans(): Promise<void> {
    try {
      this.plans = await this.storageManager.getTodoList()
    } catch (error) {
      console.error('Failed to load plans:', error)
      this.plans = []
    }
  }

  detectConflicts(): void {
    if (this.plans.length < 2) {
      this.hasConflicts = false
      this.conflicts = []
      return
    }

    const conflicts: PlanConflict[] = []
    const today = new Date().toISOString().split('T')[0]
    
    const todayPlans: TodoItem[] = []
    for (let i = 0; i < this.plans.length; i++) {
      const plan = this.plans[i]
      if (!plan.completed) {
        todayPlans.push(plan)
      }
    }
    
    for (let i = 0; i < todayPlans.length; i++) {
      for (let j = i + 1; j < todayPlans.length; j++) {
        const plan1 = todayPlans[i]
        const plan2 = todayPlans[j]
        
        const suggestion1 = this.suggestSolution(plan1, plan2)
        const suggestion2 = this.suggestSolution(plan2, plan1)
        
        conflicts.push({
          plan1: plan1,
          plan2: plan2,
          conflictType: '任务待处理',
          time1: '当前任务',
          time2: '后续任务',
          solution: suggestion1
        })
      }
    }

    this.conflicts = conflicts
    this.hasConflicts = conflicts.length > 0
  }

  suggestSolution(plan1: TodoItem, plan2: TodoItem): string {
    return `建议优先完成"${plan1.content}"，将"${plan2.content}"顺延或调整`
  }

  onBackClick(): void {
    try {
      router.replaceUrl({ url: 'pages/InnovationPage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }

  onAdjustClick(conflict: PlanConflict, adjustmentType: string): void {
    AlertDialog.show({
      title: '确认调整',
      message: `确定要${adjustmentType === 'delay' ? '顺延' : adjustmentType === 'compress' ? '压缩时长' : adjustmentType === 'replace' ? '替换' : '跳过'}"${conflict.plan1.content}"吗？`,
      primaryButton: {
        value: '确定',
        action: (): void => {
          this.applyAdjustment(conflict, adjustmentType)
        }
      },
      secondaryButton: {
        value: '取消',
        action: (): void => {}
      }
    })
  }

  async applyAdjustment(conflict: PlanConflict, adjustmentType: string): Promise<void> {
    try {
      const tomorrow = new Date()
      tomorrow.setDate(tomorrow.getDate() + 1)
      const tomorrowStr = tomorrow.toISOString().split('T')[0]

      switch (adjustmentType) {
        case 'delay':
          conflict.plan1.createTime = tomorrowStr
          break
        case 'skip':
          conflict.plan1.completed = true
          break
        case 'replace':
          conflict.plan1.content = conflict.plan1.content + ' (简化版)'
          break
        case 'compress':
          conflict.plan1.content = conflict.plan1.content + ' (快速版)'
          break
      }
      
      await this.saveAllPlans()
      
      this.detectConflicts()
      
      if (!this.hasConflicts) {
        AlertDialog.show({
          title: '调整完成',
          message: '所有冲突已解决！',
          primaryButton: { value: '太好了', action: (): void => {} }
        })
      }
    } catch (error) {
      console.error('Failed to apply adjustment:', error)
    }
  }

  async saveAllPlans(): Promise<void> {
    await this.storageManager.saveTodoList(this.plans)
  }

  runAutoAdjust(): void {
    for (let i = 0; i < this.conflicts.length; i++) {
      const conflict = this.conflicts[i]
      const tomorrow = new Date()
      tomorrow.setDate(tomorrow.getDate() + 1)
      conflict.plan1.createTime = tomorrow.toISOString().split('T')[0]
    }
    
    this.saveAllPlans().then((): void => {
      this.detectConflicts()
      AlertDialog.show({
        title: '自动调整完成',
        message: '已将部分任务顺延到明天',
        primaryButton: { value: '知道了', action: (): void => {} }
      })
    }).catch((error: Error): void => {
      console.error('Auto adjust failed:', error)
    })
  }

  build() {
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
        
        Text('智能弹性调整')
          .fontSize(Constants.FONT_SIZE_LARGE)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Text('')
          .width(24)
      }
      .width('100%')
      .height(Constants.HEADER_HEIGHT)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .expandSafeArea()

      Scroll() {
        Column() {
          Column() {
            Text('🔧 智能调整')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
            
            Text('自动检测计划冲突，提供顺延、压缩、替换等多种解决方案')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
          }
          .width('100%')
          .padding(20)
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(Color.White)
          .margin({ top: 12 })

          if (this.hasConflicts) {
            Column() {
              Text('⚠️ 待处理任务')
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FF6B6B')
                .margin({ bottom: 16 })
              
              ForEach(this.conflicts, (conflict: PlanConflict, index: number): void => {
                Column() {
                  Row() {
                    Column() {
                      Text(conflict.plan1.content)
                        .fontSize(Constants.FONT_SIZE_SMALL)
                        .fontColor(Constants.TEXT_PRIMARY)
                        .margin({ bottom: 4 })
                      Text(`状态: ${conflict.plan1.completed ? '已完成' : '待处理'}`)
                        .fontSize(12)
                        .fontColor(Constants.TEXT_SECONDARY)
                    }
                    .layoutWeight(1)
                    
                    Text('⚡')
                      .fontSize(20)
                    
                    Column() {
                      Text(conflict.plan2.content)
                        .fontSize(Constants.FONT_SIZE_SMALL)
                        .fontColor(Constants.TEXT_PRIMARY)
                        .margin({ bottom: 4 })
                      Text(`状态: ${conflict.plan2.completed ? '已完成' : '待处理'}`)
                        .fontSize(12)
                        .fontColor(Constants.TEXT_SECONDARY)
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.End)
                  }
                  .width('100%')
                  .margin({ bottom: 12 })
                  
                  Text(conflict.solution)
                    .fontSize(12)
                    .fontColor('#FF6B35')
                    .width('100%')
                    .padding(8)
                    .backgroundColor('#FFF3E0')
                    .borderRadius(8)
                  
                  Column() {
                    Text('选择调整方式')
                      .fontSize(Constants.FONT_SIZE_SMALL)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(Constants.TEXT_PRIMARY)
                      .margin({ bottom: 12 })
                    
                    ForEach(this.adjustmentOptions, (option: AdjustmentOption): void => {
                      Row() {
                        Text(option.icon)
                          .fontSize(24)
                          .margin({ right: 12 })
                        
                        Column() {
                          Text(option.title)
                            .fontSize(Constants.FONT_SIZE_SMALL)
                            .fontWeight(FontWeight.Medium)
                            .fontColor(Constants.TEXT_PRIMARY)
                            .margin({ bottom: 2 })
                          Text(option.description)
                            .fontSize(12)
                            .fontColor(Constants.TEXT_SECONDARY)
                        }
                        .layoutWeight(1)
                        .alignItems(HorizontalAlign.Start)
                        
                        Button('应用', { type: ButtonType.Normal })
                          .height(32)
                          .fontSize(12)
                          .fontColor(Color.White)
                          .backgroundColor(Constants.PRIMARY_COLOR)
                          .borderRadius(16)
                          .onClick((): void => this.onAdjustClick(conflict, option.type))
                      }
                      .width('100%')
                      .padding(12)
                      .backgroundColor('#F5F5F5')
                      .borderRadius(12)
                      .margin({ bottom: 8 })
                    })
                  }
                  .width('100%')
                  .margin({ top: 12 })
                }
                .width('100%')
                .padding(16)
                .backgroundColor(Color.White)
                .borderRadius(12)
                .margin({ bottom: 12 })
              })

              Button('✨ 一键自动调整', { type: ButtonType.Normal })
                .width('100%')
                .height(48)
                .fontColor(Color.White)
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .backgroundColor('#FF6B35')
                .borderRadius(24)
                .onClick((): void => this.runAutoAdjust())
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFF8F0')
            .margin({ top: 12 })
          } else {
            Column() {
              Image($r('app.media.ic_check'))
                .width(48)
                .height(48)
                .fillColor('#4CAF50')
                .margin({ bottom: 16 })
              
              Text('今日暂无待处理冲突')
                .fontSize(Constants.FONT_SIZE_MEDIUM)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ bottom: 8 })
              
              Text('您的任务安排很合理，继续保持！')
                .fontSize(Constants.FONT_SIZE_SMALL)
                .fontColor(Constants.TEXT_SECONDARY)
            }
            .width('100%')
            .padding(40)
            .backgroundColor(Color.White)
            .margin({ top: 12 })
          }

          Column() {
            Text('💡 使用技巧')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 12 })
              .textAlign(TextAlign.Start)
            
            Text('🔹 当多个任务需要处理时，系统会提供多种解决方案\n🔹 你可以选择顺延、压缩时长或替换任务\n🔹 点击"一键自动调整"可自动处理任务\n🔹 优先完成重要任务')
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
  }
}
