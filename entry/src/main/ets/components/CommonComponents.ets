import { Constants } from '../common/Constants'
import { PlanItem, PlanCategory } from '../common/Types'
import { DataService } from '../common/DataService'

// 搜索框组件
@Component
export struct SearchBar {
  @State searchText: string = ''
  onSearchChange?: (text: string) => void
  
  build() {
    Row() {
      Image($r('app.media.ic_search'))
        .width(20)
        .height(20)
        .margin({ right: 8 })
      
      TextInput({ placeholder: 'Q 关键词搜索' })
        .width('100%')
        .height(40)
        .backgroundColor(Constants.SECONDARY_COLOR)
        .borderRadius(20)
        .padding({ left: 16, right: 16 })
        .onChange((value: string) => {
          this.searchText = value
          if (this.onSearchChange) {
            this.onSearchChange(value)
          }
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }
}

// 分类标签组件
@Component
export struct CategoryTab {
  @Prop title: PlanCategory
  @Prop isSelected: boolean
  onTabClick?: () => void = () => {}
  
  build() {
    Text(this.title)
      .fontSize(Constants.FONT_SIZE_SMALL)
      .fontWeight(this.isSelected ? FontWeight.Bold : FontWeight.Normal)
      .backgroundColor(this.isSelected ? Constants.YELLOW_COLOR : '#F5F5F5')
      .fontColor(this.isSelected ? Color.Black : Constants.TEXT_SECONDARY)
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(20)
      .onClick(() => {
        if (this.onTabClick) {
          this.onTabClick()
        }
      })
  }
}



// 底部导航栏组件（4Tab版本：计划、创新、广场、我的）
@Component
export struct BottomNavigation {
  @Prop currentTab: number = 1
  onTabChange?: (tab: number) => void = () => {}
  onAddClick?: () => void = () => {}
  
  build() {
    Row() {
      // 计划
      Column() {
        Image($r('app.media.ic_plan'))
          .width(22)
          .height(22)
          .fillColor(this.currentTab === 0 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
        Text('计划')
          .fontSize(10)
          .fontColor(this.currentTab === 0 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
          .margin({ top: 2 })
      }
      .width('20%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.currentTab = 0
        if (this.onTabChange) {
          this.onTabChange(0)
        }
      })
      
      // 精选
      Column() {
        Image($r('app.media.ic_star'))
          .width(22)
          .height(22)
          .fillColor(this.currentTab === 3 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
        Text('精选')
          .fontSize(10)
          .fontColor(this.currentTab === 3 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
          .margin({ top: 2 })
      }
      .width('20%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.currentTab = 3
        if (this.onTabChange) {
          this.onTabChange(3)
        }
      })
      
      // 加号按钮
      Button() {
        Stack() {
          Column() {
            Image($r('app.media.ic_add'))
              .width(24)
              .height(24)
              .fillColor(Color.White)
          }
          .width(48)
          .height(48)
          .backgroundColor(Constants.PRIMARY_COLOR)
          .borderRadius(24)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
        .width(56)
        .height(56)
        .backgroundColor(Color.White)
        .borderRadius(28)
        .shadow({ radius: 6, color: '#00000030', offsetX: 0, offsetY: 3 })
      }
      .width(56)
      .height(56)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        if (this.onAddClick) {
          this.onAddClick()
        }
      })
      
      // 广场
      Column() {
        Image($r('app.media.ic_square'))
          .width(22)
          .height(22)
          .fillColor(this.currentTab === 1 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
        Text('广场')
          .fontSize(10)
          .fontColor(this.currentTab === 1 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
          .margin({ top: 2 })
      }
      .width('20%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.currentTab = 1
        if (this.onTabChange) {
          this.onTabChange(1)
        }
      })
      
      // 我的
      Column() {
        Image($r('app.media.ic_user'))
          .width(22)
          .height(22)
          .fillColor(this.currentTab === 2 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
        Text('我的')
          .fontSize(10)
          .fontColor(this.currentTab === 2 ? Constants.PRIMARY_COLOR : Constants.TEXT_SECONDARY)
          .margin({ top: 2 })
      }
      .width('20%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.currentTab = 2
        if (this.onTabChange) {
          this.onTabChange(2)
        }
      })
    }
    .width('100%')
    .height(Constants.BOTTOM_NAV_HEIGHT)
    .backgroundColor(Color.White)
    .padding({ left: 8, right: 8 })
    .shadow({ radius: 4, color: '#00000020', offsetX: 0, offsetY: -2 })
  }
}
