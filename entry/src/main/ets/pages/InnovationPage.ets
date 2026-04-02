import { Constants } from '../common/Constants'
import { StorageManager } from '../common/StorageManager'
import { FragmentConfig } from '../common/Types'
import { BottomNavigation } from '../components/CommonComponents'
import router from '@ohos.router'
import { common } from '@kit.AbilityKit'

@Entry
@Component
struct InnovationPage {
  @State currentTab: number = 3
  @State todayCompleted: number = 0
  @State currentStreak: number = 0
  @State totalTasks: number = 0
  @State activeFeatures: number = 0
  
  private storageManager: StorageManager = StorageManager.getInstance()

  async aboutToAppear(): Promise<void> {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await this.storageManager.init(context)
      
      this.loadStats()
    } catch (error) {
      console.error('Failed to initialize InnovationPage:', error)
    }
  }

  async loadStats(): Promise<void> {
    try {
      const fragmentStats = await this.storageManager.getFragmentStats()
      const habitStats = await this.storageManager.getHabitStats()
      const fragmentConfigs = await this.storageManager.getFragmentConfigs()
      
      const today = new Date().toISOString().split('T')[0]
      if (fragmentStats.date === today) {
        this.todayCompleted = fragmentStats.count
      }
      
      this.currentStreak = habitStats.currentStreak
      this.totalTasks = habitStats.totalDays
      this.activeFeatures = fragmentConfigs.filter((c: FragmentConfig) => c.isActive).length
    } catch (error) {
      console.error('Failed to load stats:', error)
    }
  }

  onTabChange(tab: number): void {
    this.currentTab = tab
    try {
      if (tab === 0) {
        router.replaceUrl({ url: 'pages/PlanPage' }, router.RouterMode.Single)
      } else if (tab === 1) {
        router.replaceUrl({ url: 'pages/HomePage' }, router.RouterMode.Single)
      } else if (tab === 2) {
        router.replaceUrl({ url: 'pages/ProfilePage' }, router.RouterMode.Single)
      }
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }

  onFragmentCardClick(): void {
    try {
      router.pushUrl({ url: 'pages/FragmentCardPage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }

  onHabitHeatmapClick(): void {
    try {
      router.pushUrl({ url: 'pages/HabitHeatmapPage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }

  onFlexAdjustClick(): void {
    try {
      router.pushUrl({ url: 'pages/FlexAdjustPage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }

  onPlanAdaptClick(): void {
    try {
      router.pushUrl({ url: 'pages/PlanAdaptPage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }

  build() {
    Column() {
      Row()
        .width('100%')
        .height(24)
        .backgroundColor(Color.Transparent)
      
      Row() {
        Text('✨ 精选功能')
          .fontSize(Constants.FONT_SIZE_LARGE)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Image($r('app.media.ic_star'))
          .width(20)
          .height(20)
          .fillColor(Constants.YELLOW_COLOR)
      }
      .width('100%')
      .height(Constants.HEADER_HEIGHT)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .expandSafeArea()
      
      Scroll() {
        Column() {
          Column() {
            Text('🚀 智能计划助手')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
            
            Text('基于AI的个性化计划生成与调整')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
          }
          .width('100%')
          .padding(20)
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(Color.White)
          .margin({ top: 12 })
          
          Column() {
            Row() {
              Image($r('app.media.ic_plan'))
                .width(48)
                .height(48)
                .fillColor('#FF6B35')
                .margin({ right: 16 })
              
              Column() {
                Text('碎片卡片')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .margin({ bottom: 4 })
                
                Text('离线微任务提醒，充分利用零散时间')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              
              Row() {
                Text(this.activeFeatures > 0 ? '运行中' : '未启动')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(this.activeFeatures > 0 ? '#FF6B35' : Constants.TEXT_SECONDARY)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor(this.activeFeatures > 0 ? '#FFF3E0' : '#F5F5F5')
                  .borderRadius(12)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .fillColor(Constants.TEXT_SECONDARY)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFF8F0')
            .borderRadius(12)
            .onClick(() => this.onFragmentCardClick())
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          
          Column() {
            Row() {
              Image($r('app.media.ic_star'))
                .width(48)
                .height(48)
                .fillColor('#9B59B6')
                .margin({ right: 16 })
              
              Column() {
                Text('习惯打卡')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .margin({ bottom: 4 })
                
                Text('热力图展示，勋章激励系统')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              
              Row() {
                Text(`${this.currentStreak}天`)
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor('#9B59B6')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor('#F3E5F5')
                  .borderRadius(12)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .fillColor(Constants.TEXT_SECONDARY)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F3E5F5')
            .borderRadius(12)
            .onClick(() => this.onHabitHeatmapClick())
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .backgroundColor(Color.White)
          
          Column() {
            Row() {
              Image($r('app.media.ic_flower'))
                .width(48)
                .height(48)
                .fillColor('#3498DB')
                .margin({ right: 16 })
              
              Column() {
                Text('智能弹性调整')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .margin({ bottom: 4 })
                
                Text('计划冲突？一键顺延/压缩/替换')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              
              Row() {
                Text('🔥 新功能')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor('#3498DB')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor('#EBF5FB')
                  .borderRadius(12)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .fillColor(Constants.TEXT_SECONDARY)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#EBF5FB')
            .borderRadius(12)
            .onClick(() => this.onFlexAdjustClick())
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 8 })
          .backgroundColor(Color.White)
          
          Column() {
            Row() {
              Image($r('app.media.ic_document'))
                .width(48)
                .height(48)
                .fillColor('#2ECC71')
                .margin({ right: 16 })
              
              Column() {
                Text('计划个性化适配')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .margin({ bottom: 4 })
                
                Text('自动调整计划强度和场景适配')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
              
              Row() {
                Text('🔥 新功能')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor('#2ECC71')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor('#E8F8F5')
                  .borderRadius(12)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .fillColor(Constants.TEXT_SECONDARY)
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#E8F8F5')
            .borderRadius(12)
            .onClick(() => this.onPlanAdaptClick())
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 16 })
          .backgroundColor(Color.White)
          
          Column() {
            Text('📊 今日数据')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 16 })
              .textAlign(TextAlign.Start)
            
            Row() {
              Column() {
                Text(this.todayCompleted.toString())
                  .fontSize(28)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.PRIMARY_COLOR)
                
                Text('今日完成任务')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
              
              Column() {
                Text(this.currentStreak.toString())
                  .fontSize(28)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FF6B35')
                
                Text('连续打卡')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
              
              Column() {
                Text(this.totalTasks.toString())
                  .fontSize(28)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#9B59B6')
                
                Text('累计天数')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
            }
            .width('100%')
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .margin({ top: 12 })
          
          Column() {
            Text('💡 使用技巧')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 12 })
              .textAlign(TextAlign.Start)
            
            Text('💌 开启碎片卡片提醒，零散时间也能学习\n🎖️ 坚持打卡解锁专属勋章\n📅 定期查看热力图，了解自己的习惯规律\n⚡ 遇到计划冲突，使用弹性调整功能')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
              .lineHeight(24)
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .margin({ top: 12, bottom: 20 })
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      
      BottomNavigation({
        currentTab: this.currentTab,
        onTabChange: (tab: number) => this.onTabChange(tab)
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.SECONDARY_COLOR)
  }
}
