import { Constants } from '../common/Constants'
import { DataService } from '../common/DataService'
import { UserInfo, PlanStatus, PlanItem, TodoItem } from '../common/Types'
import { BottomNavigation } from '../components/CommonComponents'
import { PlanCard } from '../components/PlanCard'
import router from '@ohos.router'
import { StorageManager } from '../common/StorageManager'
import { common } from '@kit.AbilityKit'

@Entry
@Component
struct ProfilePage {
  @State userInfo: UserInfo | null = null
  @State currentTab: number = 2 // 我的页面
  @State currentStatus: PlanStatus = PlanStatus.PUBLISHED
  @State favoritesList: PlanItem[] = []
  @State isDragMode: boolean = false
  @State dragItemId: string = ''
  @State showDeleteZone: boolean = false
  @State dragOffsetX: number = 0
  @State dragOffsetY: number = 0
  @State isDragging: boolean = false
  
  @State inProgressList: TodoItem[] = []
  private storageManager: StorageManager = StorageManager.getInstance()
  
  async aboutToAppear() {
    this.loadUserInfo()
    this.loadFavoritesList()
    // 初始化本地存储并加载执行中列表
    try {
      const context = getContext(this) as common.UIAbilityContext
      await this.storageManager.init(context)
      await this.loadInProgressList()
    } catch (error) {
      console.error('Failed to init storage in ProfilePage:', error)
    }
  }
  
  loadUserInfo() {
    this.userInfo = DataService.getUserInfo()
  }
  
  loadFavoritesList() {
    this.favoritesList = DataService.getFavoritesList()
  }
  
  async loadInProgressList() {
    try {
      const list = await this.storageManager.getTodoList()
      this.inProgressList = Array.isArray(list) ? list : []
    } catch (error) {
      console.error('Failed to load in-progress list:', error)
      this.inProgressList = []
    }
  }
  
  async saveInProgressList() {
    try {
      await this.storageManager.saveTodoList(this.inProgressList)
    } catch (error) {
      console.error('Failed to save in-progress list:', error)
    }
  }
  
  async toggleInProgress(id: string) {
    const idx = this.inProgressList.findIndex(t => t.id === id)
    if (idx !== -1) {
      this.inProgressList[idx].completed = !this.inProgressList[idx].completed
      await this.saveInProgressList()
    }
  }
  
  async deleteInProgress(id: string) {
    const idx = this.inProgressList.findIndex(t => t.id === id)
    if (idx !== -1) {
      this.inProgressList.splice(idx, 1)
      await this.saveInProgressList()
    }
  }
  
  onTabChange(tab: number): void {
    this.currentTab = tab
    try {
      if (tab === 0) {
        router.replaceUrl({ url: 'pages/PlanPage' }, router.RouterMode.Single)
      } else if (tab === 1) {
        router.replaceUrl({ url: 'pages/HomePage' }, router.RouterMode.Single)
      } else if (tab === 3) {
        router.replaceUrl({ url: 'pages/InnovationPage' }, router.RouterMode.Single)
      }
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onAddClick(): void {
    try {
      router.pushUrl({ url: 'pages/AddPlanPage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onStatusChange(status: PlanStatus): void {
    this.currentStatus = status
    if (status === PlanStatus.IN_PROGRESS) {
      // 切换到“执行中”时刷新数据
      this.loadInProgressList()
    }
  }
  

  
  onPlanCardClick(plan: PlanItem): void {
    try {
      router.pushUrl({
        url: 'pages/PlanDetailPage',
        params: { planId: plan.id }
      }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onLikeChange(planId: string, likes: number): void {
    // DataService已经自动管理点赞状态，重新加载收藏列表
    this.loadFavoritesList()
  }

  onFavoriteChange(planId: string, isFavorited: boolean): void {
    if (!isFavorited) {
      // 如果取消收藏，重新加载收藏列表
      this.loadFavoritesList()
    }
  }

  onDeleteFavorite(planId: string): void {
    // 从收藏列表中删除
    DataService.removeFavorite(planId)
    this.loadFavoritesList()
    this.exitDragMode()
  }

  onLongPress(planId: string): void {
    this.isDragMode = true
    this.dragItemId = planId
    this.showDeleteZone = true
    this.isDragging = false
    this.dragOffsetX = 0
    this.dragOffsetY = 0
  }

  exitDragMode(): void {
    this.isDragMode = false
    this.showDeleteZone = false
    this.dragItemId = ''
    this.isDragging = false
    this.dragOffsetX = 0
    this.dragOffsetY = 0
  }
  
  build() {
    Column() {
      // 顶部状态栏占位
      Row()
        .width('100%')
        .height(24)
        .backgroundColor(Color.Transparent)
      
      // 用户信息头部
      Column() {
        Row() {
          Image($r('app.media.avatar1'))
            .width(60)
            .height(60)
            .borderRadius(30)
            .margin({ right: 16 })
          
          Column() {
            Text('一键计划官方')
              .fontSize(Constants.FONT_SIZE_LARGE)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
            
            Text('我的计划，一键计划')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_SECONDARY)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 20, bottom: 20 })
      }
      .width('100%')
      .backgroundColor(Constants.YELLOW_COLOR)
      .expandSafeArea()
      
      // 状态标签栏
      Row() {
        ForEach([
          PlanStatus.PUBLISHED,
          PlanStatus.COLLECTED,
          PlanStatus.IN_PROGRESS,
          PlanStatus.DRAFT
        ], (status: PlanStatus) => {
          Text(status)
            .fontSize(Constants.FONT_SIZE_SMALL)
            .fontWeight(this.currentStatus === status ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentStatus === status ? Constants.TEXT_PRIMARY : Constants.TEXT_SECONDARY)
            .padding({ left: 20, right: 20, top: 16, bottom: 16 })
            .backgroundColor(this.currentStatus === status ? Color.White : Color.Transparent)
            .borderRadius({ topLeft: 12, topRight: 12 })
            .onClick(() => this.onStatusChange(status))
        })
      }
      .width('100%')
      .backgroundColor(Color.White)
      .justifyContent(FlexAlign.SpaceAround)
      
      // 内容区域
      Column() {
        if (this.currentStatus === PlanStatus.PUBLISHED) {
          // 发布的内容
          this.renderPublishedContent()
        } else if (this.currentStatus === PlanStatus.COLLECTED) {
          // 收藏的内容
          this.renderCollectedContent()
        } else if (this.currentStatus === PlanStatus.IN_PROGRESS) {
          // 执行中的内容
          this.renderInProgressContent()
        } else if (this.currentStatus === PlanStatus.DRAFT) {
          // 草稿内容
          this.renderDraftContent()
        }
      }
      .layoutWeight(1)
      .backgroundColor(Color.White)
      
      // 底部导航栏
      BottomNavigation({
        currentTab: 2, // 我的页面
        onTabChange: (index: number): void => this.onTabChange(index),
        onAddClick: (): void => this.onAddClick()
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.SECONDARY_COLOR)
  }
  
  @Builder
  renderPublishedContent() {
    Column() {
      if (DataService.getPublishedPlans().length === 0) {
        // 暂无数据提示
        Column() {
          Image($r('app.media.ic_empty'))
            .width(120)
            .height(120)
            .margin({ bottom: 16 })
          
          Text('暂无发布')
            .fontSize(Constants.FONT_SIZE_MEDIUM)
            .fontColor(Constants.TEXT_SECONDARY)
            .margin({ top: 20 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        // 已发布计划列表
        List() {
          ForEach(DataService.getPublishedPlans(), (plan: PlanItem) => {
            ListItem() {
              PlanCard({
                plan: plan,
                onCardClick: () => this.onPublishedPlanClick(plan),
                onLikeChange: () => {}
              })
            }
            .margin({ bottom: 16 })
          })
        }
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 16 })
        .divider({ strokeWidth: 1, color: '#F0F0F0' })
      }
    }
    .width('100%')
    .height('100%')
  }
  
  @Builder
  renderCollectedContent() {
    Stack() {
      Column() {
        if (this.favoritesList.length === 0) {
          // 暂无数据提示
          Column() {
            Image($r('app.media.ic_empty'))
              .width(120)
              .height(120)
              .margin({ bottom: 16 })
            
            Text('暂无收藏')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ top: 20 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          // 收藏列表
          Scroll() {
            WaterFlow() {
              ForEach(this.favoritesList, (plan: PlanItem) => {
                FlowItem() {
                  PlanCard({
                    plan: plan,
                    onCardClick: () => {
                      if (!this.isDragMode) {
                        this.onPlanCardClick(plan)
                      }
                    },
                    onLikeChange: (planId: string, likes: number) => this.onLikeChange(planId, likes)
                  })
                  .scale({ 
                    x: this.dragItemId === plan.id && this.isDragging ? 1.1 : (this.dragItemId === plan.id ? 1.05 : 1), 
                    y: this.dragItemId === plan.id && this.isDragging ? 1.1 : (this.dragItemId === plan.id ? 1.05 : 1) 
                  })
                  .opacity(this.dragItemId === plan.id && this.isDragging ? 0.7 : (this.dragItemId === plan.id ? 0.9 : 1))
                  .translate({ 
                    x: this.dragItemId === plan.id ? this.dragOffsetX : 0, 
                    y: this.dragItemId === plan.id ? this.dragOffsetY : 0 
                  })
                  .zIndex(this.dragItemId === plan.id && this.isDragging ? 999 : 1)
                  .shadow({
                    radius: this.dragItemId === plan.id && this.isDragging ? 20 : 4,
                    color: this.dragItemId === plan.id && this.isDragging ? '#00000040' : '#00000020',
                    offsetX: this.dragItemId === plan.id && this.isDragging ? 0 : 0,
                    offsetY: this.dragItemId === plan.id && this.isDragging ? 8 : 2
                  })
                  .animation({
                    duration: this.isDragging ? 0 : 200,
                    curve: Curve.EaseInOut
                  })
                  .gesture(
                    LongPressGesture({ repeat: false, duration: 500 })
                      .onAction(() => {
                        this.onLongPress(plan.id)
                      })
                  )
                  .gesture(
                    PanGesture()
                      .onActionStart(() => {
                        if (this.dragItemId === plan.id) {
                          this.isDragging = true
                        }
                      })
                      .onActionUpdate((event) => {
                        if (this.dragItemId === plan.id && this.isDragging) {
                          this.dragOffsetX = event.offsetX
                          this.dragOffsetY = event.offsetY
                        }
                      })
                      .onActionEnd((event) => {
                        if (this.dragItemId === plan.id && this.isDragging) {
                          // 检查是否拖拽到删除区域
                          const deleteZoneY = 60 // 删除区域的高度
                          if (this.dragOffsetY < -deleteZoneY && this.showDeleteZone) {
                            this.onDeleteFavorite(plan.id)
                          } else {
                            this.exitDragMode()
                          }
                        }
                      })
                  )
                }
              })
            }
            .columnsTemplate('1fr 1fr')
            .columnsGap(12)
            .rowsGap(16)
            .padding({ left: 16, right: 16, top: 16, bottom: 16 })
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')

      // 删除区域
      if (this.showDeleteZone) {
        Row() {
          Image($r('app.media.ic_delete'))
            .width(32)
            .height(32)
            .fillColor(Color.White)
          
          Text('拖拽到此处删除')
            .fontSize(14)
            .fontColor(Color.White)
            .margin({ left: 8 })
        }
        .width('100%')
        .height(60)
        .backgroundColor('#FF4757')
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)
        .position({ x: 0, y: 0 })
        .zIndex(999)
        .animation({
          duration: 300,
          curve: Curve.EaseInOut
        })
      }
    }
    .width('100%')
    .height('100%')
  }
  
  @Builder
  renderInProgressContent() {
    Column() {
      if (this.inProgressList.length > 0) {
        Scroll() {
          Column() {
            ForEach(this.inProgressList, (todo: TodoItem) => {
              Row() {
                // 复选框
                Stack() {
                  if (todo.completed) {
                    Image($r('app.media.ic_check'))
                      .width(16)
                      .height(16)
                      .fillColor(Color.White)
                  }
                }
                .width(24)
                .height(24)
                .backgroundColor(todo.completed ? Constants.PRIMARY_COLOR : Color.Transparent)
                .border({ width: 2, color: Constants.PRIMARY_COLOR })
                .borderRadius(12)
                .alignContent(Alignment.Center)
                .onClick(() => this.toggleInProgress(todo.id))
                
                // 内容
                Column() {
                  Text(todo.content)
                    .fontSize(Constants.FONT_SIZE_MEDIUM)
                    .fontColor(todo.completed ? Constants.TEXT_SECONDARY : Constants.TEXT_PRIMARY)
                    .decoration({
                      type: todo.completed ? TextDecorationType.LineThrough : TextDecorationType.None
                    })
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  
                  Text(todo.createTime)
                    .fontSize(Constants.FONT_SIZE_TINY)
                    .fontColor(Constants.TEXT_SECONDARY)
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .margin({ left: 12, right: 12 })
                .alignItems(HorizontalAlign.Start)
                
                // 删除按钮
                Image($r('app.media.ic_delete'))
                  .width(20)
                  .height(20)
                  .fillColor('#FF6B6B')
                  .onClick(() => this.deleteInProgress(todo.id))
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .margin({ bottom: 8 })
              .shadow({ radius: 2, color: '#00000010', offsetX: 0, offsetY: 1 })
            })
          }
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
      } else {
        // 暂无数据提示
        Column() {
          Image($r('app.media.ic_empty'))
            .width(120)
            .height(120)
            .margin({ bottom: 16 })
          
          Text('暂无数据')
            .fontSize(Constants.FONT_SIZE_MEDIUM)
            .fontColor(Constants.TEXT_SECONDARY)
            .margin({ top: 20 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
  
  @Builder
  renderDraftContent() {
    Column() {
      if (DataService.getDraftsList().length === 0) {
        // 暂无数据提示
        Column() {
          Image($r('app.media.ic_empty'))
            .width(120)
            .height(120)
            .margin({ bottom: 16 })
          
          Text('暂无草稿')
            .fontSize(Constants.FONT_SIZE_MEDIUM)
            .fontColor(Constants.TEXT_SECONDARY)
            .margin({ top: 20 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        // 草稿列表
        List() {
          ForEach(DataService.getDraftsList(), (plan: PlanItem) => {
            ListItem() {
              Row() {
                PlanCard({
                  plan: plan,
                  onCardClick: () => this.onDraftClick(plan),
                  onLikeChange: () => {}
                })
                .layoutWeight(1)
                
                // 操作按钮
                Column() {
                  Button('发布', { type: ButtonType.Normal })
                    .width(60)
                    .height(32)
                    .backgroundColor(Constants.PRIMARY_COLOR)
                    .borderRadius(16)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(Color.White)
                    .onClick(() => this.publishDraft(plan.id))
                  
                  Button('删除', { type: ButtonType.Normal })
                    .width(60)
                    .height(32)
                    .backgroundColor('#FF6B6B')
                    .borderRadius(16)
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(Color.White)
                    .margin({ top: 8 })
                    .onClick(() => this.deleteDraft(plan.id))
                }
                .margin({ left: 12 })
              }
              .width('100%')
              .padding(16)
            }
          })
        }
        .layoutWeight(1)
        .divider({ strokeWidth: 1, color: '#F0F0F0' })
      }
    }
    .width('100%')
    .height('100%')
  }
  
  onDraftClick(plan: PlanItem): void {
    // 编辑草稿 - 跳转到添加页面并传递草稿数据
    try {
      router.pushUrl({
        url: 'pages/AddPlanPage',
        params: { draftPlan: plan }
      })
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onPublishedPlanClick(plan: PlanItem): void {
    try {
      router.pushUrl({
        url: 'pages/PlanDetailPage',
        params: { planId: plan.id }
      })
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  publishDraft(planId: string): void {
    const success = DataService.publishDraft(planId)
    if (success) {
      AlertDialog.show({
        title: '发布成功',
        message: '草稿已发布到广场',
        primaryButton: {
          value: '确定',
          action: (): void => {
            // 刷新页面数据
            this.loadFavoritesList()
          }
        }
      })
    } else {
      AlertDialog.show({
        title: '发布失败',
        message: '发布失败，请重试',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
    }
  }
  
  deleteDraft(planId: string): void {
    AlertDialog.show({
      title: '确认删除',
      message: '确定要删除这个草稿吗？',
      primaryButton: {
        value: '取消',
        action: (): void => {}
      },
      secondaryButton: {
        value: '删除',
        action: (): void => {
          const success = DataService.deleteDraft(planId)
          if (success) {
            this.loadFavoritesList() // 刷新页面数据
          }
        }
      }
    })
  }
}
