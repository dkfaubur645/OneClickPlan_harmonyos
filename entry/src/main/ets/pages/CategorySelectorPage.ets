import { Constants } from '../common/Constants'
import { PlanCategory } from '../common/Types'
import { DataService } from '../common/DataService'
import router from '@ohos.router'

@Entry
@Component
struct CategorySelectorPage {
  @State selectedCategories: string[] = []
  @State returnPage: string = 'AddPlanPage'
  
  // 获取分类列表（与广场页面保持一致）
  private categories: string[] = DataService.getCategories()
    .filter(category => category !== PlanCategory.HOT && category !== PlanCategory.ALL)
    .map(category => category.toString())
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>
    if (params) {
      this.returnPage = params.returnPage as string || 'AddPlanPage'
      const selectedCategories = params.selectedCategories as string[]
      if (selectedCategories && selectedCategories.length > 0) {
        this.selectedCategories = [...selectedCategories]
      }
    }
  }
  
  onBackClick(): void {
    try {
      router.back()
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onCategoryClick(category: string): void {
    const index = this.selectedCategories.indexOf(category)
    if (index > -1) {
      // 如果已选中，则取消选中
      this.selectedCategories.splice(index, 1)
    } else {
      // 如果未选中，则添加到选中列表（最多选择3个）
      if (this.selectedCategories.length < 3) {
        this.selectedCategories.push(category)
      } else {
        AlertDialog.show({
          title: '提示',
          message: '最多只能选择3个分类',
          primaryButton: {
            value: '确定',
            action: () => {}
          }
        })
      }
    }
  }
  
  onConfirm(): void {
    if (this.selectedCategories.length === 0) {
      AlertDialog.show({
        title: '提示',
        message: '请至少选择一个分类',
        primaryButton: {
          value: '确定',
          action: () => {}
        }
      })
      return
    }
    
    try {
      // 使用AppStorage存储选中的分类，避免页面重新创建
      AppStorage.setOrCreate('selectedCategories', this.selectedCategories)
      router.back()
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
        Image($r('app.media.ic_back'))
          .width(24)
          .height(24)
          .onClick(() => this.onBackClick())
        
        Text('标签分类')
          .fontSize(Constants.FONT_SIZE_LARGE)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Blank()
        
        Text('确定')
          .fontSize(Constants.FONT_SIZE_MEDIUM)
          .fontColor(Constants.PRIMARY_COLOR)
          .onClick(() => this.onConfirm())
      }
      .width('100%')
      .height(Constants.HEADER_HEIGHT)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      
      // 提示文字
      Text('您可以设置与您计划最匹配的3个标签')
        .fontSize(Constants.FONT_SIZE_SMALL)
        .fontColor(Constants.TEXT_SECONDARY)
        .margin({ top: 20, bottom: 20 })
        .textAlign(TextAlign.Center)
      
      // 分类网格
      Scroll() {
        Flex({ 
          direction: FlexDirection.Row, 
          wrap: FlexWrap.Wrap,
          justifyContent: FlexAlign.Start,
          alignItems: ItemAlign.Start
        }) {
          ForEach(this.categories, (category: string) => {
            Button(category)
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(this.selectedCategories.includes(category) ? Color.White : Constants.TEXT_PRIMARY)
              .backgroundColor(this.selectedCategories.includes(category) ? Constants.PRIMARY_COLOR : '#F5F5F5')
              .borderRadius(20)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .margin({ right: 12, bottom: 12 })
              .onClick(() => this.onCategoryClick(category))
          })
        }
        .padding({ left: 20, right: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      
      // 底部空白
      Row()
        .height(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.SECONDARY_COLOR)
  }
}