import { Constants } from '../common/Constants'
import { Medal } from '../common/Types'
import { StorageManager } from '../common/StorageManager'
import router from '@ohos.router'
import { common } from '@kit.AbilityKit'

interface HeatmapCell {
  date: string
  count: number
  level: number
}

@Entry
@Component
struct HabitHeatmapPage {
  @State currentTab: number = 0
  @State heatmapData: HeatmapCell[] = []
  @State currentStreak: number = 0
  @State longestStreak: number = 0
  @State totalDays: number = 0
  @State todayCount: number = 0
  @State medals: Medal[] = []
  @State weeklySummary: string = ''
  
  private storageManager: StorageManager = StorageManager.getInstance()

  async aboutToAppear() {
    try {
      const context = getContext(this) as common.UIAbilityContext
      await this.storageManager.init(context)
      
      this.loadHeatmapData()
      this.loadStatistics()
      this.loadMedals()
      this.generateWeeklySummary()
    } catch (error) {
      console.error('Failed to initialize HabitHeatmapPage:', error)
    }
  }

  async loadHeatmapData() {
    try {
      const stats = await this.storageManager.getFragmentStats()
      const today = new Date().toISOString().split('T')[0]
      
      const cells: HeatmapCell[] = []
      const todayDate = new Date()
      
      for (let i = 364; i >= 0; i--) {
        const date = new Date(todayDate)
        date.setDate(date.getDate() - i)
        const dateStr = date.toISOString().split('T')[0]
        
        let count = 0
        let level = 0
        
        if (stats.date === dateStr) {
          count = stats.count
        }
        
        if (count === 0) {
          level = 0
        } else if (count <= 2) {
          level = 1
        } else if (count <= 4) {
          level = 2
        } else if (count <= 6) {
          level = 3
        } else {
          level = 4
        }
        
        cells.push({ date: dateStr, count, level })
      }
      
      this.heatmapData = cells
    } catch (error) {
      console.error('Failed to load heatmap data:', error)
      this.generateMockHeatmapData()
    }
  }

  generateMockHeatmapData() {
    const cells: HeatmapCell[] = []
    const todayDate = new Date()
    
    for (let i = 364; i >= 0; i--) {
      const date = new Date(todayDate)
      date.setDate(date.getDate() - i)
      const dateStr = date.toISOString().split('T')[0]
      
      const random = Math.random()
      let level = 0
      if (random > 0.5) level = Math.floor(random * 5)
      
      cells.push({ date: dateStr, count: level * 2, level })
    }
    
    this.heatmapData = cells
  }

  async loadStatistics() {
    try {
      const stats = await this.storageManager.getHabitStats()
      this.currentStreak = stats.currentStreak
      this.longestStreak = stats.longestStreak
      this.totalDays = stats.totalDays
    } catch (error) {
      console.error('Failed to load statistics:', error)
      this.currentStreak = 7
      this.longestStreak = 21
      this.totalDays = 45
    }
  }

  async loadMedals() {
    try {
      const medalData = await this.storageManager.getMedals()
      this.medals = medalData
    } catch (error) {
      console.error('Failed to load medals:', error)
      this.loadDefaultMedals()
    }
  }

  loadDefaultMedals() {
    this.medals = [
      {
        id: 'first_step',
        name: '第一步',
        description: '完成第一个碎片任务',
        icon: $r('app.media.ic_star'),
        unlocked: true,
        unlockDate: '2025-01-01'
      },
      {
        id: 'streak_7',
        name: '连续7天',
        description: '连续打卡7天',
        icon: $r('app.media.ic_heart'),
        unlocked: this.currentStreak >= 7,
        unlockDate: this.currentStreak >= 7 ? '2025-01-08' : undefined
      },
      {
        id: 'streak_21',
        name: '21天习惯',
        description: '连续打卡21天',
        icon: $r('app.media.ic_flower'),
        unlocked: this.currentStreak >= 21,
        unlockDate: this.currentStreak >= 21 ? '2025-01-22' : undefined
      },
      {
        id: 'streak_50',
        name: '50天达人',
        description: '连续打卡50天',
        icon: $r('app.media.ic_plan'),
        unlocked: this.currentStreak >= 50,
        unlockDate: this.currentStreak >= 50 ? '2025-02-20' : undefined
      },
      {
        id: 'fragment_master',
        name: '碎片大师',
        description: '累计完成100个碎片任务',
        icon: $r('app.media.ic_document'),
        unlocked: this.totalDays >= 100,
        unlockDate: this.totalDays >= 100 ? '2025-02-25' : undefined
      },
      {
        id: 'early_bird',
        name: '早起鸟',
        description: '早上7点前完成5次任务',
        icon: $r('app.media.ic_star'),
        unlocked: false
      },
      {
        id: 'night_owl',
        name: '夜猫子',
        description: '晚上11点后完成5次任务',
        icon: $r('app.media.ic_star'),
        unlocked: false
      },
      {
        id: 'word_master',
        name: '单词王',
        description: '完成50个单词任务',
        icon: $r('app.media.ic_star'),
        unlocked: false
      },
      {
        id: 'stretch_master',
        name: '拉伸达人',
        description: '完成30个拉伸任务',
        icon: $r('app.media.ic_flower'),
        unlocked: false
      },
      {
        id: 'knowledge_seeker',
        name: '知识探索者',
        description: '完成30个知识任务',
        icon: $r('app.media.ic_document'),
        unlocked: false
      }
    ]
  }

  async generateWeeklySummary() {
    try {
      const stats = await this.storageManager.getFragmentStats()
      const today = new Date().toISOString().split('T')[0]
      
      if (stats.date === today) {
        this.weeklySummary = `今天已完成 ${stats.count} 个任务，继续加油！💪`
      } else {
        this.weeklySummary = `今天还没有完成任务，快去启动碎片卡片吧！`
      }
    } catch (error) {
      this.weeklySummary = '今天已完成 3 个任务，比昨天多 1 个！🎉'
    }
  }

  getLevelColor(level: number): string {
    const colors = ['#EBEDF0', '#9BE9A8', '#40C463', '#30A14E', '#216E39']
    return colors[level] || colors[0]
  }

  formatDate(dateStr: string): string {
    const date = new Date(dateStr)
    return `${date.getMonth() + 1}/${date.getDate()}`
  }

  onBackClick(): void {
    try {
      router.replaceUrl({ url: 'pages/InnovationPage' }, router.RouterMode.Single)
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
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => this.onBackClick())
        
        Text('习惯打卡')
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
            Text('🏆 连续打卡')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 16 })
            
            Row() {
              Column() {
                Text(this.currentStreak.toString())
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FF6B35')
                
                Text('当前连续')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
              
              Column() {
                Text(this.longestStreak.toString())
                  .fontSize(32)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.PRIMARY_COLOR)
                
                Text('最长连续')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
              
              Column() {
                Text(this.totalDays.toString())
                  .fontSize(32)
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
            Text('📅 打卡热力图')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 16 })
              .textAlign(TextAlign.Start)
            
            Text('过去365天的打卡记录')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ bottom: 16 })
              .textAlign(TextAlign.Start)
            
            Flex({ wrap: FlexWrap.Wrap, direction: FlexDirection.Row, alignContent: FlexAlign.Start }) {
              ForEach(this.heatmapData, (cell: HeatmapCell, index: number) => {
                Column()
                  .width(14)
                  .height(14)
                  .backgroundColor(this.getLevelColor(cell.level))
                  .borderRadius(2)
                  .margin({ right: 2, bottom: 2 })
              })
            }
            .width('100%')
            .height(380)
            
            Row() {
              Text('少')
                .fontSize(10)
                .fontColor(Constants.TEXT_SECONDARY)
                .margin({ right: 4 })
              
              Column()
                .width(12)
                .height(12)
                .backgroundColor('#EBEDF0')
                .borderRadius(2)
                .margin({ right: 2 })
              
              Column()
                .width(12)
                .height(12)
                .backgroundColor('#9BE9A8')
                .borderRadius(2)
                .margin({ right: 2 })
              
              Column()
                .width(12)
                .height(12)
                .backgroundColor('#40C463')
                .borderRadius(2)
                .margin({ right: 2 })
              
              Column()
                .width(12)
                .height(12)
                .backgroundColor('#30A14E')
                .borderRadius(2)
                .margin({ right: 2 })
              
              Column()
                .width(12)
                .height(12)
                .backgroundColor('#216E39')
                .borderRadius(2)
                .margin({ right: 4 })
              
              Text('多')
                .fontSize(10)
                .fontColor(Constants.TEXT_SECONDARY)
            }
            .margin({ top: 12 })
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .padding(20)
          .backgroundColor(Color.White)
          .margin({ top: 12 })
          
          Column() {
            Text('🎖️ 我的勋章')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 16 })
              .textAlign(TextAlign.Start)
            
            Text(this.weeklySummary)
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ bottom: 16 })
              .textAlign(TextAlign.Start)
            
            Grid() {
              ForEach(this.medals, (medal: Medal, index: number) => {
                GridItem() {
                  Column() {
                    Stack() {
                      Column() {
                        Text(medal.unlocked ? this.getMedalEmoji(medal.id) : '🔒')
                          .fontSize(32)
                          .margin({ bottom: 8 })
                      }
                      .width(56)
                      .height(56)
                      .backgroundColor(medal.unlocked ? '#FFF8E1' : '#F5F5F5')
                      .borderRadius(28)
                      .justifyContent(FlexAlign.Center)
                      .alignItems(HorizontalAlign.Center)
                      
                      if (medal.unlocked) {
                        Column()
                          .width(16)
                          .height(16)
                          .backgroundColor('#FFD700')
                          .borderRadius(8)
                          .position({ x: '100%', y: 0 })
                      }
                    }
                    
                    Text(medal.name)
                      .fontSize(Constants.FONT_SIZE_SMALL)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(medal.unlocked ? Constants.TEXT_PRIMARY : Constants.TEXT_SECONDARY)
                      .margin({ bottom: 4 })
                    
                    Text(medal.description)
                      .fontSize(10)
                      .fontColor(Constants.TEXT_SECONDARY)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .width('100%')
                  .padding(8)
                }
              })
            }
            .columnsTemplate('1fr 1fr 1fr 1fr')
            .columnsGap(8)
            .rowsGap(8)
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

  generateWeeklyRows(): HeatmapCell[][] {
    const rows: HeatmapCell[][] = []
    let currentRow: HeatmapCell[] = []
    
    for (let i = 0; i < this.heatmapData.length; i++) {
      currentRow.push(this.heatmapData[i])
      
      if (currentRow.length === 7) {
        rows.push(currentRow)
        currentRow = []
      }
    }
    
    if (currentRow.length > 0) {
      while (currentRow.length < 7) {
        currentRow.push({ date: '', count: 0, level: 0 })
      }
      rows.push(currentRow)
    }
    
    return rows
  }

  getMedalEmoji(medalId: string): string {
    const emojiMap: Record<string, string> = {
      'first_step': '🌱',
      'streak_7': '🔥',
      'streak_21': '⭐',
      'streak_50': '🏆',
      'fragment_master': '👑',
      'early_bird': '🐦',
      'night_owl': '🦉',
      'word_master': '📚',
      'stretch_master': '🧘',
      'knowledge_seeker': '🔍'
    }
    return emojiMap[medalId] || '🎖️'
  }
}
