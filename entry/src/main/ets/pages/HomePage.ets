import { Constants } from '../common/Constants'
import { PlanItem, PlanCategory } from '../common/Types'
import { DataService } from '../common/DataService'
import { SearchBar, CategoryTab, BottomNavigation } from '../components/CommonComponents'
import { PlanCard } from '../components/PlanCard'
import router from '@ohos.router'

@Entry
@Component
struct HomePage {
  @State currentCategory: PlanCategory = PlanCategory.ALL
  @State plans: PlanItem[] = []
  @State currentTab: number = 1 // 广场页面
  @State searchText: string = ''
  @State allPlans: PlanItem[] = []
  
  aboutToAppear() {
    // 合并模拟数据和已发布的计划
    const mockPlans = DataService.getMockPlans()
    const publishedPlans = DataService.getPublishedPlans()
    this.allPlans = [...mockPlans, ...publishedPlans]
    this.loadPlans()
  }
  
  loadPlans(): void {
    // 获取所有计划（包括模拟数据和已发布的计划）
    const mockPlans = DataService.getMockPlans()
    const publishedPlans = DataService.getPublishedPlans()
    const allPlans = [...mockPlans, ...publishedPlans]
    
    let categoryPlans: PlanItem[] = []
    if (this.currentCategory === PlanCategory.ALL) {
      categoryPlans = allPlans
    } else {
      categoryPlans = allPlans.filter((plan: PlanItem): boolean => {
        return plan.categories.includes(this.currentCategory)
      })
    }
    
    if (this.searchText.trim() === '') {
      this.plans = categoryPlans
    } else {
      this.plans = categoryPlans.filter(plan => 
        plan.title.toLowerCase().includes(this.searchText.toLowerCase()) ||
        plan.description.toLowerCase().includes(this.searchText.toLowerCase())
      )
    }
  }
  
  refreshPlans(): void {
    // 重新加载计划数据以获取最新的点赞状态和发布的计划
    const mockPlans = DataService.getMockPlans()
    const publishedPlans = DataService.getPublishedPlans()
    this.allPlans = [...mockPlans, ...publishedPlans]
    this.loadPlans()
  }
  
  onCategoryChange(category: PlanCategory): void {
    this.currentCategory = category
    this.loadPlans()
  }
  
  onSearchChange(text: string): void {
    this.searchText = text
    this.loadPlans()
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
    // DataService已经自动管理点赞状态，这里只需要刷新显示
    this.refreshPlans()
  }
  
  onTabChange(tab: number): void {
    this.currentTab = tab
    try {
      if (tab === 0) {
        router.replaceUrl({ url: 'pages/PlanPage' }, router.RouterMode.Single)
      } else if (tab === 2) {
        router.replaceUrl({ url: 'pages/ProfilePage' }, router.RouterMode.Single)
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
  
  build() {
    Column() {
      // 顶部状态栏占位
      Row()
        .width('100%')
        .height(24)
        .backgroundColor(Color.Transparent)
      
      // 头部区域
      Row() {
        Text('广场')
          .fontSize(Constants.FONT_SIZE_LARGE)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.TEXT_PRIMARY)
        
        Blank()
        
        SearchBar({ onSearchChange: (text: string) => this.onSearchChange(text) })
          .width(200)
      }
      .width('100%')
      .height(Constants.HEADER_HEIGHT)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .expandSafeArea()
      
      // 分类标签栏
      Scroll() {
        Row() {
          ForEach(DataService.getCategories(), (category: PlanCategory) => {
            CategoryTab({
              title: category,
              isSelected: this.currentCategory === category,
              onTabClick: () => this.onCategoryChange(category)
            })
            .margin({ right: 12 })
          })
        }
        .padding({ left: 16, right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .width('100%')
      .height(60)
      .backgroundColor(Color.White)
      
      // 计划瀑布流
      WaterFlow() {
        ForEach(this.plans, (plan: PlanItem) => {
          FlowItem() {
            PlanCard({
              plan: plan,
              onCardClick: () => this.onPlanCardClick(plan),
              onLikeChange: (planId: string, likes: number) => this.onLikeChange(planId, likes)
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(12)
      .rowsGap(16)
      .padding({ left: 16, right: 16, bottom: 16 })
      .layoutWeight(1)
      
      // 底部导航栏
      BottomNavigation({
        currentTab: 1, // 广场页面
        onTabChange: (index: number): void => this.onTabChange(index),
        onAddClick: (): void => this.onAddClick()
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.SECONDARY_COLOR)
  }
}
