import { Constants } from '../common/Constants'
import { StorageManager, UserPreferencesData } from '../common/StorageManager'
import router from '@ohos.router'
import { common } from '@kit.AbilityKit'

@Observed
class UserPreferences {
  timePreference: string = ''
  intensityLevel: string = ''
  focusAreas: string[] = []
  lastUpdated: string = ''
}

@Observed
class AdaptationSuggestion {
  originalPlan: string = ''
  adaptedPlan: string = ''
  reason: string = ''
  icon: string = ''
  applied: boolean = false
}

@Observed
class TimeOption {
  value: string = ''
  label: string = ''
  timeRange: string = ''
}

@Observed
class IntensityOption {
  value: string = ''
  label: string = ''
  multiplier: number = 1.0
}

@Observed
class FocusAreaOption {
  value: string = ''
  label: string = ''
  icon: string = ''
}

@Entry
@Component
struct PlanAdaptPage {
  @State selectedTime: string = '上午'
  @State selectedIntensity: string = '适中'
  @State selectedFocusAreas: string[] = []
  @State adaptationSuggestions: AdaptationSuggestion[] = []
  @State lastSavedTime: string = ''
  @State hasUnsavedChanges: boolean = false
  
  private storageManager: StorageManager = StorageManager.getInstance()
  private timeOptions: TimeOption[] = [
    { value: '上午', label: '上午', timeRange: '8:00-12:00' },
    { value: '下午', label: '下午', timeRange: '14:00-18:00' },
    { value: '晚上', label: '晚上', timeRange: '19:00-22:00' },
    { value: '灵活安排', label: '灵活安排', timeRange: '全天灵活' }
  ]
  private intensityOptions: IntensityOption[] = [
    { value: '轻松', label: '轻松', multiplier: 0.6 },
    { value: '适中', label: '适中', multiplier: 1.0 },
    { value: '紧张', label: '紧张', multiplier: 1.4 }
  ]
  private focusAreaOptions: FocusAreaOption[] = [
    { value: '学习', label: '学习', icon: '📚' },
    { value: '运动', label: '运动', icon: '🏃' },
    { value: '工作', label: '工作', icon: '💼' },
    { value: '生活', label: '生活', icon: '🏠' },
    { value: '休息', label: '休息', icon: '😴' },
    { value: '社交', label: '社交', icon: '👥' }
  ]

  async aboutToAppear(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await this.storageManager.init(context)
      
      await this.loadPreferences()
      this.generateSuggestions()
    } catch (error) {
      console.error('Failed to initialize PlanAdaptPage:', error)
    }
  }

  async loadPreferences(): Promise<void> {
    try {
      const prefs = await this.storageManager.getUserPreferences()
      this.selectedTime = prefs.timePreference
      this.selectedIntensity = prefs.intensityLevel
      this.selectedFocusAreas = prefs.focusAreas || []
      this.lastSavedTime = prefs.lastUpdated
    } catch (error) {
      console.error('Failed to load preferences:', error)
    }
  }

  generateSuggestions(): void {
    const timeConfig = this.timeOptions.find(t => t.value === this.selectedTime)
    const intensityConfig = this.intensityOptions.find(i => i.value === this.selectedIntensity)
    
    const timeRange = timeConfig ? timeConfig.timeRange : '全天灵活'
    const multiplier = intensityConfig ? intensityConfig.multiplier : 1.0
    
    const focusAreasText = this.selectedFocusAreas.length > 0 
      ? this.selectedFocusAreas.join('、') 
      : '未设置'
    
    this.adaptationSuggestions = [
      {
        originalPlan: '默认学习计划',
        adaptedPlan: `学习计划 → ${timeRange}安排（强度${this.selectedIntensity}）`,
        reason: `根据你的${this.selectedTime}偏好调整`,
        icon: '📚',
        applied: this.selectedTime !== '上午' || this.selectedIntensity !== '适中'
      },
      {
        originalPlan: '默认运动计划',
        adaptedPlan: `运动计划 → ${multiplier < 1 ? '减少' : '增加'}运动量${multiplier < 1 ? '30%' : '40%'}`,
        reason: `根据${this.selectedIntensity}强度调整`,
        icon: '🏃',
        applied: this.selectedIntensity !== '适中'
      },
      {
        originalPlan: '默认阅读计划',
        adaptedPlan: `阅读计划 → ${timeRange}时段`,
        reason: '适合你的作息',
        icon: '📖',
        applied: this.selectedTime !== '上午'
      },
      {
        originalPlan: '默认任务分配',
        adaptedPlan: `专注领域：${focusAreasText}`,
        reason: '根据你的兴趣推荐',
        icon: '🎯',
        applied: this.selectedFocusAreas.length > 0
      }
    ]
  }

  onBackClick(): void {
    if (this.hasUnsavedChanges) {
      AlertDialog.show({
        title: '提示',
        message: '有未保存的更改，是否放弃保存并返回？',
        primaryButton: {
          value: '不保存，直接返回',
          action: (): void => {
            router.replaceUrl({ url: 'pages/InnovationPage' }, router.RouterMode.Single)
          }
        },
        secondaryButton: {
          value: '取消',
          action: (): void => {}
        }
      })
    } else {
      router.replaceUrl({ url: 'pages/InnovationPage' }, router.RouterMode.Single)
    }
  }

  onTimeChange(value: string): void {
    this.selectedTime = value
    this.hasUnsavedChanges = true
    this.generateSuggestions()
  }

  onIntensityChange(value: string): void {
    this.selectedIntensity = value
    this.hasUnsavedChanges = true
    this.generateSuggestions()
  }

  toggleFocusArea(area: string): void {
    const index = this.selectedFocusAreas.indexOf(area)
    if (index > -1) {
      this.selectedFocusAreas.splice(index, 1)
    } else {
      if (this.selectedFocusAreas.length < 3) {
        this.selectedFocusAreas.push(area)
      }
    }
    this.hasUnsavedChanges = true
    this.generateSuggestions()
  }

  async savePreferences(): Promise<void> {
    try {
      const prefs = new UserPreferencesData()
      prefs.timePreference = this.selectedTime
      prefs.intensityLevel = this.selectedIntensity
      prefs.focusAreas = this.selectedFocusAreas
      prefs.lastUpdated = new Date().toISOString()

      await this.storageManager.saveUserPreferences(prefs)
      this.lastSavedTime = prefs.lastUpdated
      this.hasUnsavedChanges = false
      
      AlertDialog.show({
        title: '✅ 保存成功',
        message: `偏好设置已保存！\n\n📅 最佳时间段：${this.selectedTime}\n💪 计划强度：${this.selectedIntensity}\n🎯 专注领域：${this.selectedFocusAreas.join('、') || '未设置'}\n\n下次生成计划时会自动应用这些设置。`,
        primaryButton: { value: '知道了', action: (): void => {} }
      })
    } catch (error) {
      console.error('Failed to save preferences:', error)
      AlertDialog.show({
        title: '保存失败',
        message: '请稍后重试',
        primaryButton: { value: '确定', action: (): void => {} }
      })
    }
  }

  saveAndGoBack(): void {
    this.savePreferences().then((): void => {
      router.replaceUrl({ url: 'pages/InnovationPage' }, router.RouterMode.Single)
    })
  }

  getIntensityDescription(): string {
    const descriptions: Record<string, string> = {
      '轻松': '每天任务量较少，适合初学者',
      '适中': '每天任务量适中，适合大多数人',
      '紧张': '每天任务量较多，适合有经验的用户'
    }
    return descriptions[this.selectedIntensity] || ''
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
        
        Text('计划个性化适配')
          .fontSize(Constants.FONT_SIZE_LARGE)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        if (this.hasUnsavedChanges) {
          Text('未保存')
            .fontSize(12)
            .fontColor('#FF6B6B')
        } else {
          Text('')
            .width(24)
        }
      }
      .width('100%')
      .height(Constants.HEADER_HEIGHT)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])

      Scroll() {
        Column() {
          Column() {
            Text('🎯 个性化设置')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
            
            Text('根据你的偏好自动调整计划强度和场景适配')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ bottom: 12 })
            
            if (this.lastSavedTime) {
              Text(`上次保存：${new Date(this.lastSavedTime).toLocaleDateString()}`)
                .fontSize(12)
                .fontColor(Constants.TEXT_SECONDARY)
                .padding({ top: 8, bottom: 8 })
                .backgroundColor('#F5F5F5')
                .borderRadius(8)
                .width('100%')
                .textAlign(TextAlign.Center)
            }
          }
          .width('100%')
          .padding(20)
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(Color.White)
          .margin({ top: 12 })
          
          Column() {
            Text('⏰ 最佳时间段')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 12 })
              .textAlign(TextAlign.Start)
            
            Row() {
              ForEach(this.timeOptions, (time: TimeOption): void => {
                Column() {
                  Text(time.label)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(this.selectedTime === time.value ? Color.White : Constants.TEXT_PRIMARY)
                    .margin({ bottom: 4 })
                  Text(time.timeRange)
                    .fontSize(10)
                    .fontColor(this.selectedTime === time.value ? 'rgba(255,255,255,0.7)' : Constants.TEXT_SECONDARY)
                }
                .width(80)
                .height(56)
                .backgroundColor(this.selectedTime === time.value ? Constants.PRIMARY_COLOR : '#F5F5F5')
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .onClick((): void => this.onTimeChange(time.value))
              })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ bottom: 20 })
            
            Text('💪 计划强度')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 12 })
              .textAlign(TextAlign.Start)
            
            Row() {
              ForEach(this.intensityOptions, (intensity: IntensityOption): void => {
                Column() {
                  Text(intensity.label)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(this.selectedIntensity === intensity.value ? Color.White : Constants.TEXT_PRIMARY)
                    .margin({ bottom: 4 })
                  Text(`${Math.round(intensity.multiplier * 100)}%`)
                    .fontSize(10)
                    .fontColor(this.selectedIntensity === intensity.value ? 'rgba(255,255,255,0.7)' : Constants.TEXT_SECONDARY)
                }
                .layoutWeight(1)
                .height(56)
                .backgroundColor(this.selectedIntensity === intensity.value ? Constants.PRIMARY_COLOR : '#F5F5F5')
                .borderRadius(12)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .margin({ right: 8 })
                .onClick((): void => this.onIntensityChange(intensity.value))
              })
            }
            .width('100%')
            .margin({ bottom: 8 })
            
            Text(this.getIntensityDescription())
              .fontSize(12)
              .fontColor(Constants.TEXT_SECONDARY)
              .width('100%')
              .textAlign(TextAlign.Start)
              .margin({ bottom: 20 })
            
            Text('🎯 专注领域（可多选，最多3个）')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 12 })
              .textAlign(TextAlign.Start)
            
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.focusAreaOptions, (area: FocusAreaOption): void => {
                Row() {
                  Text(area.icon)
                    .fontSize(16)
                    .margin({ right: 4 })
                  Text(area.label)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(this.selectedFocusAreas.includes(area.value) ? Color.White : Constants.TEXT_PRIMARY)
                }
                .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                .backgroundColor(this.selectedFocusAreas.includes(area.value) ? Constants.PRIMARY_COLOR : '#F5F5F5')
                .borderRadius(20)
                .margin({ right: 8, bottom: 8 })
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .onClick((): void => this.toggleFocusArea(area.value))
              })
            }
            .width('100%')
            .margin({ top: 8 })
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .margin({ top: 12 })
          
          Column() {
            Text('📋 当前适配效果预览')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 16 })
              .textAlign(TextAlign.Start)
            
            ForEach(this.adaptationSuggestions, (suggestion: AdaptationSuggestion): void => {
              Row() {
                Text(suggestion.icon)
                  .fontSize(24)
                  .margin({ right: 12 })
                
                Column() {
                  Text(suggestion.originalPlan)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(Constants.TEXT_SECONDARY)
                    .decoration({ type: TextDecorationType.LineThrough })
                  
                  Text(suggestion.adaptedPlan)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(suggestion.applied ? Constants.PRIMARY_COLOR : Constants.TEXT_PRIMARY)
                    .margin({ top: 2 })
                  
                  Text(suggestion.reason)
                    .fontSize(11)
                    .fontColor(Constants.TEXT_SECONDARY)
                    .margin({ top: 2 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(suggestion.applied ? '#FFF3E0' : '#F5F5F5')
              .borderRadius(12)
              .margin({ bottom: 8 })
            })
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .margin({ top: 12 })
          
          Button(this.hasUnsavedChanges ? '💾 保存偏好设置' : '✅ 设置已保存', { type: ButtonType.Normal })
            .width('100%')
            .height(52)
            .fontColor(Color.White)
            .fontSize(Constants.FONT_SIZE_MEDIUM)
            .fontWeight(FontWeight.Bold)
            .backgroundColor(this.hasUnsavedChanges ? Constants.PRIMARY_COLOR : '#4CAF50')
            .borderRadius(26)
            .margin({ top: 20, left: 20, right: 20 })
            .onClick((): void => {
              this.savePreferences().then(() => {})
            })
          
          Column() {
            Text('💡 使用技巧')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 12 })
              .textAlign(TextAlign.Start)
            
            Text('🔹 根据你的作息习惯，选择最适合自己的时间段\n🔹 计划强度建议选择"适中"，避免过度压力\n🔹 选择1-3个专注领域，获得更精准的计划推荐\n🔹 点击保存后，下次生成计划时会自动应用这些偏好\n🔹 这些设置会影响一键计划和碎片卡片的推荐')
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
