import { Constants } from '../common/Constants'
import { PlanItem, PlanContent, ScheduleItem, PlanCategory, TodoItem } from '../common/Types'
import { DataService } from '../common/DataService'
import { StorageManager } from '../common/StorageManager'
import router from '@ohos.router'
import { common } from '@kit.AbilityKit'
import { CalendarService } from '../common/CalendarService'

interface RouteParams {
  planId: string
}

@Entry
@Component
struct PlanDetailPage {
  @State plan: PlanItem | null = null
  @State planContent: PlanContent | null = null
  @State isLiked: boolean = false
  @State isFavorited: boolean = false
  @State currentLikes: number = 0
  @State currentFavorites: number = 0
  @State currentCoins: number = 0
  @State showCoinAnimation: boolean = false
  @State showMoreMenu: boolean = false
  @State showDeleteDialog: boolean = false
  @State isOwnPlan: boolean = false
  @State addedToCalendar: boolean = false
  private storageManager: StorageManager = StorageManager.getInstance()
  private planId: string = ''
  private calendarService: CalendarService = CalendarService.getInstance()

  // 统一展示日程时间：将 "HH:mm-HH:mm" 或 "HH:mm:HH:mm" 标准化为 "HH:mm - HH:mm"
  private formatScheduleTime(raw: string): string {
    if (!raw) {
      return ''
    }
    const text = raw.replace(/\s+/g, '')
    const m = text.match(/^(\d{2}:\d{2})[-:](\d{2}:\d{2})$/)
    if (m) {
      return `${m[1]} - ${m[2]}`
    }
    const single = text.match(/^(\d{2}:\d{2})$/)
    if (single) {
      return single[1]
    }
    return raw
  }

  async aboutToAppear() {
    try {
      // 初始化存储管理器
      const context = getContext(this) as common.UIAbilityContext
      await this.storageManager.init(context)
      await this.calendarService.init(context)

      const params = router.getParams() as RouteParams | null
      if (params && params.planId) {
        this.planId = params.planId
        this.loadPlanDetail(this.planId)
        // 加载持久化数据
        await this.loadInteractionData()
        // 使用DataService的新方法获取点赞状态
        this.currentLikes = DataService.getPlanLikes(this.planId)
        this.isLiked = DataService.isLiked(this.planId)
      }
    } catch (error) {
      console.error('Failed to load plan details:', error)
    }
  }

  loadPlanDetail(planId: string): void {
    // 合并模拟数据和已发布的计划
    const mockPlans = DataService.getMockPlans()
    const publishedPlans = DataService.getPublishedPlans()
    const allPlans = [...mockPlans, ...publishedPlans]

    const foundPlan = allPlans.find(p => p.id === planId)
    if (foundPlan) {
      this.plan = foundPlan
      this.planContent = foundPlan.content || null
      // 设置基础点赞数（来自原始数据）
      this.currentLikes = foundPlan.likes
      // 检查是否是用户自己发布的计划
      this.isOwnPlan = publishedPlans.some(p => p.id === planId)
    }
  }

  // 加载用户交互数据
  async loadInteractionData(): Promise<void> {
    try {
      const data = await this.storageManager.getPlanInteractionData(this.planId)
      this.isLiked = data.isLiked
      this.isFavorited = data.isFavorited
      this.currentFavorites = data.favorites
      this.currentCoins = data.coins
      this.addedToCalendar = data.addedToCalendar

      // 如果用户点过赞，使用持久化的点赞数，否则使用原始数据
      if (data.isLiked && data.likes > 0) {
        this.currentLikes = (this.plan?.likes || 0) + (data.isLiked ? 1 : 0)
      }
    } catch (error) {
      console.error('Failed to load interaction data:', error)
    }
  }

  onBackClick(): void {
    try {
      router.replaceUrl({
        url: 'pages/HomePage'
      }, router.RouterMode.Single)
    } catch (error) {
      console.error('Back navigation error:', error)
    }
  }

  async onLikeClick(): Promise<void> {
    try {
      // 使用DataService的toggleLike方法实现跨页面同步
      const result = DataService.toggleLike(this.planId)
      this.isLiked = result.isLiked
      this.currentLikes = result.likes

      // 同时更新本地存储
      await this.storageManager.toggleLike(this.planId)
    } catch (error) {
      console.error('Failed to toggle like:', error)
    }
  }

  async onFavoriteClick(): Promise<void> {
    try {
      const data = await this.storageManager.toggleFavorite(this.planId)
      this.isFavorited = data.isFavorited
      this.currentFavorites = data.favorites

      // 同时更新DataService的收藏列表（保持兼容性）
      if (this.isFavorited && this.plan) {
        DataService.addToFavorites(this.plan)
        await this.storageManager.addToFavoritesList(this.planId)
      } else {
        DataService.removeFromFavorites(this.planId)
        await this.storageManager.removeFromFavoritesList(this.planId)
      }
    } catch (error) {
      console.error('Failed to toggle favorite:', error)
    }
  }

  async onCoinClick(): Promise<void> {
    try {
      const data = await this.storageManager.addCoin(this.planId)
      this.currentCoins = data.coins
      this.showCoinAnimation = true

      // 2秒后隐藏动画
      setTimeout(() => {
        this.showCoinAnimation = false
      }, 2000)
    } catch (error) {
      console.error('Failed to add coin:', error)
    }
  }

  onOneClickPlan(): void {
    try {
      if (this.addedToCalendar) {
        AlertDialog.show({
          title: '已添加到日历',
          message: '该计划已成功添加到系统日历，可在日历应用中查看。',
          primaryButton: {
            value: '再次添加',
            action: () => {
              this.addToCalendar()
            }
          },
          secondaryButton: {
            value: '取消计划',
            action: () => {
              this.cancelPlan()
            }
          }
        })
      } else {
        AlertDialog.show({
          title: '一键计划',
          message: '确定要将此计划添加到系统日历吗？添加后可在日历中查看并设置提醒。',
          primaryButton: {
            value: '确定',
            action: () => {
              this.addToCalendar()
            }
          },
          secondaryButton: {
            value: '取消',
            action: () => {
            }
          }
        })
      }
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }

  async addToCalendar(): Promise<void> {
    try {
      if (this.plan && this.planContent) {
        const result = await this.calendarService.addPlanToCalendar(this.plan, this.planContent)
        if (result.success) {
          await this.storageManager.setAddedToCalendar(this.planId, true)
          this.addedToCalendar = true

          // 同步计划清单到“执行中（待办列表）”，避免重复写入
          try {
            const todoList = await this.storageManager.getTodoList()
            const list: TodoItem[] = Array.isArray(todoList) ? (todoList as TodoItem[]) : []
            let changed: boolean = false

            const schedule: ScheduleItem[] = this.planContent?.schedule ?? []
            if (schedule.length > 0) {
              schedule.forEach((item: ScheduleItem, idx: number): void => {
                const todoId: string = `plan_${this.planId}_${idx}`
                if (!list.some((t: TodoItem): boolean => !!t && t.id === todoId)) {
                  list.push({
                    id: todoId,
                    content: item.activity || `${this.plan?.title || '计划'} - 项目${idx + 1}`,
                    completed: false,
                    createTime: new Date().toLocaleString()
                  })
                  changed = true
                }
              })
            } else {
              const todoId: string = `plan_${this.planId}_all`
              if (!list.some((t: TodoItem): boolean => !!t && t.id === todoId)) {
                list.push({
                  id: todoId,
                  content: this.plan?.title || '计划',
                  completed: false,
                  createTime: new Date().toLocaleString()
                })
                changed = true
              }
            }

            if (changed) {
              await this.storageManager.saveTodoList(list)
            }
          } catch (syncErr) {
            console.error('Sync todo failed:', syncErr)
          }
        } else {
          AlertDialog.show({
            title: '日历写入失败',
            message: result.message,
            primaryButton: {
              value: '确定', action: () => {
              }
            }
          })
        }
      }
    } catch (error) {
      console.error('Add to calendar error:', error)
    }
  }

  async cancelPlan(): Promise<void> {
    try {
      await this.storageManager.setAddedToCalendar(this.planId, false)
      this.addedToCalendar = false

      // 从“执行中（待办列表）”移除本计划写入的条目
      try {
        const todoList = await this.storageManager.getTodoList()
        const source: TodoItem[] = Array.isArray(todoList) ? (todoList as TodoItem[]) : []
        const filtered: TodoItem[] = source.filter((it: TodoItem): boolean => !(it && typeof it.id === 'string' &&
        it.id.startsWith(`plan_${this.planId}_`)))
        await this.storageManager.saveTodoList(filtered)
      } catch (rmErr) {
        console.error('Failed to remove in-progress items for plan:', rmErr)
      }

      AlertDialog.show({
        title: '已取消',
        message: '已取消计划标记（若已写入系统日历，请在日历应用中手动删除事件）。',
        primaryButton: {
          value: '知道了', action: () => {
          }
        }
      })
    } catch (error) {
      console.error('Failed to cancel plan:', error)
    }
  }

  // 删除计划
  deletePlan(): void {
    if (this.plan) {
      // 从已发布计划中删除
      DataService.deletePlan(this.plan.id)
      // 返回上一页
      router.back()
    }
  }

  // 编辑计划
  editPlan(): void {
    if (this.plan) {
      router.pushUrl({
        url: 'pages/AddPlanPage',
        params: {
          editPlan: this.plan,
          isEdit: true
        }
      })
    }
  }

  build() {
    Stack() {
      Column() {
        // 顶部状态栏占位
        Row()
          .width('100%')
          .height(24)
          .backgroundColor(Color.Transparent)

        // 头部导航栏
        Row() {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .onClick(() => this.onBackClick())

          Row() {
            Image($r('app.media.ic_plan'))
              .width(20)
              .height(20)
              .margin({ right: 8 })

            Text(this.plan?.title || '计划详情')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)

          Image($r('app.media.ic_more'))
            .width(24)
            .height(24)
            .onClick(() => {
              if (this.isOwnPlan) {
                this.showMoreMenu = true
              }
            })
        }
        .width('100%')
        .height(Constants.HEADER_HEIGHT)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)
        .expandSafeArea()

        // 主要内容区域
        Scroll() {
          Column() {
            // 封面图或文字封面
            if (this.plan?.coverImage) {
              Image(this.plan.coverImage)
                .width('100%')
                .height(200)
                .objectFit(ImageFit.Cover)
                .borderRadius({ topLeft: Constants.CARD_RADIUS, topRight: Constants.CARD_RADIUS })
            } else if (this.plan?.title) {
              // 文字封面
              Stack() {
                Text(this.plan.title)
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(DataService.generateTextCover(this.plan.title).textColor)
                  .textAlign(TextAlign.Center)
                  .maxLines(3)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .height(200)
              .backgroundColor(DataService.generateTextCover(this.plan.title).backgroundColor)
              .borderRadius({ topLeft: Constants.CARD_RADIUS, topRight: Constants.CARD_RADIUS })
              .alignContent(Alignment.Center)
            }

            // 计划信息
            Column() {
              // 标题
              Text(this.plan?.title || '')
                .fontSize(Constants.FONT_SIZE_LARGE)
                .fontWeight(FontWeight.Bold)
                .fontColor(Constants.TEXT_PRIMARY)
                .margin({ top: 20, bottom: 16 })
                .textAlign(TextAlign.Start)

              // 标签
              if (this.plan?.categories && this.plan.categories.length > 0) {
                Row() {
                  ForEach(this.plan.categories, (tag: string) => {
                    Text(`#${tag}`)
                      .fontSize(Constants.FONT_SIZE_SMALL)
                      .fontColor(Constants.TEXT_PRIMARY)
                      .backgroundColor('#F0F0F0')
                      .padding({
                        left: 12,
                        right: 12,
                        top: 6,
                        bottom: 6
                      })
                      .borderRadius(16)
                      .margin({ right: 8 })
                  })
                }
                .margin({ bottom: 16 })
              }

              // 发布时间
              Text(`发布于 ${this.plan?.publishDate || ''}`)
                .fontSize(Constants.FONT_SIZE_TINY)
                .fontColor(Constants.TEXT_SECONDARY)
                .margin({ bottom: 20 })

              // 计划介绍
              Column() {
                Text('计划介绍')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .margin({ bottom: 12 })
                  .textAlign(TextAlign.Center)

                if (this.plan?.description && this.plan.description.trim() !== '') {
                  Text(this.plan.description)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(Constants.TEXT_PRIMARY)
                    .lineHeight(22)
                    .textAlign(TextAlign.Start)
                } else {
                  Text('暂无介绍')
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(Constants.TEXT_SECONDARY)
                    .textAlign(TextAlign.Center)
                }
              }
              .width('100%')
              .alignItems(HorizontalAlign.Center)
              .margin({ bottom: 24 })

              // 方法说明
              if (this.planContent?.method && this.planContent.method.length > 0) {
                Column() {
                  ForEach(this.planContent.method, (method: string, index: number) => {
                    Row() {
                      Row() {
                        Text((index + 1).toString())
                          .fontSize(Constants.FONT_SIZE_SMALL)
                          .fontWeight(FontWeight.Bold)
                          .fontColor(Color.White)
                          .backgroundColor(Constants.PRIMARY_COLOR)
                          .width(24)
                          .height(24)
                          .borderRadius(12)
                          .textAlign(TextAlign.Center)
                          .margin({ right: 12 })
                      }

                      Text(method)
                        .fontSize(Constants.FONT_SIZE_SMALL)
                        .fontColor(Constants.TEXT_PRIMARY)
                        .layoutWeight(1)
                        .textAlign(TextAlign.Start)
                    }
                    .margin({ bottom: 16 })
                    .alignItems(VerticalAlign.Top)
                  })
                }
                .margin({ bottom: 24 })
              }

              // 计划清单
              Column() {
                Text('计划清单')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .margin({ bottom: 12 })
                  .textAlign(TextAlign.Center)

                if (this.planContent?.schedule && this.planContent.schedule.length > 0) {
                  ForEach(this.planContent.schedule, (item: ScheduleItem) => {
                    Row() {
                      Text(this.formatScheduleTime(item.time))
                        .fontSize(Constants.FONT_SIZE_SMALL)
                        .fontColor(Constants.TEXT_SECONDARY)
                        .width(120)
                        .textAlign(TextAlign.Start)

                      Text(item.activity)
                        .fontSize(Constants.FONT_SIZE_SMALL)
                        .fontColor(Constants.TEXT_PRIMARY)
                        .layoutWeight(1)
                        .textAlign(TextAlign.Start)
                    }
                    .margin({ bottom: 12 })
                    .alignItems(VerticalAlign.Center)
                  })
                } else {
                  Text('暂无计划清单')
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(Constants.TEXT_SECONDARY)
                    .textAlign(TextAlign.Center)
                    .margin({ top: 20 })
                }
              }
              .width('100%')
              .alignItems(HorizontalAlign.Center)
              .margin({ bottom: 24 })
            }
            .padding({ left: 20, right: 20 })
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        // 底部操作栏
        Row() {
          // 左侧三个功能按钮区域 - 占40%
          Row() {
            // 点赞按钮
            Column() {
              Image($r('app.media.ic_heart'))
                .width(20)
                .height(20)
                .fillColor(this.isLiked ? '#FF4757' : '#8E8E93')

              Text(this.currentLikes.toString())
                .fontSize(11)
                .fontColor(this.isLiked ? '#FF4757' : '#8E8E93')
                .fontWeight(FontWeight.Medium)
                .margin({ top: 2 })
            }
            .padding(8)
            .borderRadius(8)
            .backgroundColor(this.isLiked ? '#FFF5F5' : '#F8F9FA')
            .onClick(() => this.onLikeClick())

            // 收藏按钮
            Column() {
              Image($r('app.media.ic_star'))
                .width(20)
                .height(20)
                .fillColor(this.isFavorited ? '#FFD700' : '#8E8E93')

              Text(this.currentFavorites.toString())
                .fontSize(11)
                .fontColor(this.isFavorited ? '#FFD700' : '#8E8E93')
                .fontWeight(FontWeight.Medium)
                .margin({ top: 2 })
            }
            .padding(8)
            .borderRadius(8)
            .backgroundColor(this.isFavorited ? '#FFFBF0' : '#F8F9FA')
            .onClick(() => this.onFavoriteClick())

            // 投币按钮
            Stack() {
              Column() {
                Image($r('app.media.ic_flower'))
                  .width(20)
                  .height(20)
                  .fillColor('#FF6B35')

                Text(this.currentCoins.toString())
                  .fontSize(11)
                  .fontColor('#FF6B35')
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 2 })
              }
              .padding(8)
              .borderRadius(8)
              .backgroundColor('#FFF8F5')
              .onClick(() => this.onCoinClick())

              // 投币动画效果
              if (this.showCoinAnimation) {
                Column() {
                  Text('🪙')
                    .fontSize(16)
                    .animation({
                      duration: 800,
                      curve: Curve.EaseOut,
                      iterations: 1
                    })
                    .translate({ y: -30 })
                    .opacity(0.8)

                  Text('🎉')
                    .fontSize(14)
                    .animation({
                      duration: 1000,
                      curve: Curve.EaseOut,
                      iterations: 1
                    })
                    .scale({ x: 1.2, y: 1.2 })
                    .opacity(0.6)
                }
                .position({ x: 0, y: -20 })
              }
            }
          }
          .width('40%')
          .height('100%')
          .justifyContent(FlexAlign.SpaceEvenly)
          .alignItems(VerticalAlign.Center)

          // 右侧一键计划按钮区域 - 占60%
          Row() {
            Button(this.addedToCalendar ? '再次添加' : '一键计划', { type: ButtonType.Normal })
              .width('100%')
              .height(50)
              .backgroundColor(this.addedToCalendar ? '#FFE680' : Constants.YELLOW_COLOR)
              .borderRadius(25)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .onClick(() => this.onOneClickPlan())
          }
          .width('60%')
          .height('100%')
          .padding({ left: 12, right: 12 })
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .height(80)
        .padding({
          left: 16,
          right: 16,
          top: 8,
          bottom: 8
        })
        .backgroundColor(Color.White)
        .shadow({
          radius: 6,
          color: '#00000015',
          offsetX: 0,
          offsetY: -3
        })
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Color.White)

      // 更多菜单
      if (this.showMoreMenu) {
        Stack() {
          // 背景遮罩
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.3)')
            .onClick(() => {
              this.showMoreMenu = false
            })

          // 菜单内容
          Column() {
            Row() {
              Image($r('app.media.ic_delete'))
                .width(20)
                .height(20)
                .margin({ right: 12 })
              Text('删除')
                .fontSize(16)
                .fontColor('#333333')
            }
            .width('100%')
            .height(50)
            .padding({ left: 20, right: 20 })
            .justifyContent(FlexAlign.Start)
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.showMoreMenu = false
              this.showDeleteDialog = true
            })

            Divider()
              .color('#F0F0F0')
              .strokeWidth(1)

            Row() {
              Image($r('app.media.ic_edit'))
                .width(20)
                .height(20)
                .margin({ right: 12 })
              Text('编辑')
                .fontSize(16)
                .fontColor('#333333')
            }
            .width('100%')
            .height(50)
            .padding({ left: 20, right: 20 })
            .justifyContent(FlexAlign.Start)
            .alignItems(VerticalAlign.Center)
            .onClick(() => {
              this.showMoreMenu = false
              this.editPlan()
            })
          }
          .width(120)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .shadow({
            radius: 8,
            color: '#00000020',
            offsetX: 0,
            offsetY: 2
          })
          .position({ x: '100%', y: 60 })
          .translate({ x: -140, y: 0 })
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
      }

      // 删除确认对话框
      if (this.showDeleteDialog) {
        Stack() {
          // 背景遮罩
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.5)')

          // 对话框内容
          Column() {
            Text('提示')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            Text('删除后，该条计划将不可恢复，确认删除吗？')
              .fontSize(14)
              .fontColor('#666666')
              .textAlign(TextAlign.Center)
              .lineHeight(20)
              .margin({ bottom: 24 })

            Row() {
              Button('取消')
                .width(100)
                .height(40)
                .backgroundColor('#F5F5F5')
                .fontColor('#333333')
                .fontSize(14)
                .borderRadius(20)
                .onClick(() => {
                  this.showDeleteDialog = false
                })

              Button('删除')
                .width(100)
                .height(40)
                .backgroundColor('#FF4444')
                .fontColor(Color.White)
                .fontSize(14)
                .borderRadius(20)
                .margin({ left: 20 })
                .onClick(() => {
                  this.showDeleteDialog = false
                  this.deletePlan()
                })
            }
            .justifyContent(FlexAlign.SpaceEvenly)
          }
          .width(280)
          .padding(24)
          .backgroundColor(Color.White)
          .borderRadius(12)
          .shadow({
            radius: 12,
            color: '#00000030',
            offsetX: 0,
            offsetY: 4
          })
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
      }
    }
  }
}
