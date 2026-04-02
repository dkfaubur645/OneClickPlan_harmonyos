import { Constants } from '../common/Constants'
import { DataService } from '../common/DataService'
import { UserInfo } from '../common/Types'
import router from '@ohos.router'

@Entry
@Component
struct SettingsPage {
  @State userInfo: UserInfo | null = null
  
  aboutToAppear() {
    this.loadUserInfo()
  }
  
  loadUserInfo() {
    this.userInfo = DataService.getUserInfo()
  }
  
  onBackClick(): void {
    try {
      router.replaceUrl({ url: 'pages/ProfilePage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onSettingItemClick(setting: string): void {
    try {
      switch (setting) {
        case 'theme':
          this.showThemeDialog()
          break
        case 'profile':
          this.showProfileDialog()
          break
        case 'tasks':
          this.showTasksDialog()
          break
        case 'agreement':
          this.showAgreementDialog()
          break
        case 'privacy':
          this.showPrivacyDialog()
          break
        case 'logout':
          this.showLogoutDialog()
          break
        case 'delete':
          this.showDeleteDialog()
          break
        default:
          console.log('Unknown setting:', setting)
      }
    } catch (error) {
      console.error('Setting item click error:', error)
    }
  }
  
  showRiceGrainsInfo(): void {
    AlertDialog.show({
      title: '我的米粒',
      message: `当前米粒数量：${this.userInfo?.riceGrains || 0}`,
      primaryButton: {
        value: '确定',
        action: () => {
          console.info('用户确认米粒信息')
        }
      }
    })
  }
  
  showThemeDialog(): void {
    try {
      AlertDialog.show({
        title: '主题设置',
        message: '主题功能开发中...',
        primaryButton: {
          value: '确定',
          action: () => {
            console.log('Theme dialog confirmed')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }

  showProfileDialog(): void {
    try {
      AlertDialog.show({
        title: '个人资料',
        message: '个人资料功能开发中...',
        primaryButton: {
          value: '确定',
          action: () => {
            console.log('Profile dialog confirmed')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }

  showTasksDialog(): void {
    try {
      AlertDialog.show({
        title: '完成任务',
        message: '完成任务功能开发中...',
        primaryButton: {
          value: '确定',
          action: () => {
            console.log('Tasks dialog confirmed')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }

  showAgreementDialog(): void {
    try {
      AlertDialog.show({
        title: '用户协议',
        message: '用户协议内容...',
        primaryButton: {
          value: '确定',
          action: () => {
            console.log('Agreement dialog confirmed')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }

  showPrivacyDialog(): void {
    try {
      AlertDialog.show({
        title: '隐私政策',
        message: '隐私政策内容...',
        primaryButton: {
          value: '确定',
          action: () => {
            console.log('Privacy dialog confirmed')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }

  showLogoutDialog(): void {
    try {
      AlertDialog.show({
        title: '退出登录',
        message: '确定要退出登录吗？',
        primaryButton: {
          value: '确定',
          action: () => {
            console.log('Logout confirmed')
            this.onBackClick()
          }
        },
        secondaryButton: {
          value: '取消',
          action: () => {
            console.log('Logout cancelled')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }

  showDeleteDialog(): void {
    try {
      AlertDialog.show({
        title: '注销账号',
        message: '此操作不可恢复，确定要注销账号吗？',
        primaryButton: {
          value: '确定',
          action: () => {
            console.log('Account deletion confirmed')
            this.onBackClick()
          }
        },
        secondaryButton: {
          value: '取消',
          action: () => {
            console.log('Account deletion cancelled')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }
  
  build() {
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
        
        Text('设置')
          .fontSize(Constants.FONT_SIZE_LARGE)
          .fontWeight(FontWeight.Bold)
          .fontColor(Constants.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(Constants.HEADER_HEIGHT)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .expandSafeArea()
      
      // 主要内容区域
      Scroll() {
        Column() {
          // 用户信息区域
          Column() {
            Row() {
              Image(this.userInfo?.avatar || $r('app.media.avatar_default'))
                .width(50)
                .height(50)
                .borderRadius(25)
                .margin({ right: 16 })
              
              Column() {
                Text(this.userInfo?.name || '')
                  .fontSize(Constants.FONT_SIZE_MEDIUM)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .margin({ bottom: 4 })
                
                Text('这家伙')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 20, bottom: 20 })
            .backgroundColor(Color.White)
            .borderRadius(Constants.CARD_RADIUS)
            .margin({ bottom: 16 })
          }
          
          // 设置选项组1：账户相关
          Column() {
            Text('账户设置')
              .fontSize(Constants.FONT_SIZE_TINY)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ left: 20, bottom: 8 })
              .textAlign(TextAlign.Start)
            
            Column() {
              // 豆币充值
              Row() {
                Image($r('app.media.ic_flower'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('豆币充值')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('riceGrains'))
              .alignItems(VerticalAlign.Center)
              
              Divider()
                .color('#F0F0F0')
                .width('90%')
                .margin({ left: '5%' })
              
              // 我的米粒
              Row() {
                Image($r('app.media.ic_coin'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('我的米粒')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('riceGrains'))
              .alignItems(VerticalAlign.Center)
              
              Divider()
                .color('#F0F0F0')
                .width('90%')
                .margin({ left: '5%' })
              
              // 主题皮肤
              Row() {
                Image($r('app.media.ic_theme'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('主题皮肤')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('theme'))
              .alignItems(VerticalAlign.Center)
            }
            .backgroundColor(Color.White)
            .borderRadius(Constants.CARD_RADIUS)
            .margin({ bottom: 16 })
          }
          
          // 设置选项组2：个人信息
          Column() {
            Text('个人信息')
              .fontSize(Constants.FONT_SIZE_TINY)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ left: 20, bottom: 8 })
              .textAlign(TextAlign.Start)
            
            Column() {
              // 个人资料
              Row() {
                Image($r('app.media.ic_user'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('个人资料')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('profile'))
              .alignItems(VerticalAlign.Center)
              
              Divider()
                .color('#F0F0F0')
                .width('90%')
                .margin({ left: '5%' })
              
              // 完成的任务
              Row() {
                Image($r('app.media.ic_task'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('完成的任务')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('completedTasks'))
              .alignItems(VerticalAlign.Center)
            }
            .backgroundColor(Color.White)
            .borderRadius(Constants.CARD_RADIUS)
            .margin({ bottom: 16 })
          }
          
          // 设置选项组3：法律条款
          Column() {
            Text('法律条款')
              .fontSize(Constants.FONT_SIZE_TINY)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ left: 20, bottom: 8 })
              .textAlign(TextAlign.Start)
            
            Column() {
              // 用户协议
              Row() {
                Image($r('app.media.ic_document'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('用户协议')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('userAgreement'))
              .alignItems(VerticalAlign.Center)
              
              Divider()
                .color('#F0F0F0')
                .width('90%')
                .margin({ left: '5%' })
              
              // 隐私政策
              Row() {
                Image($r('app.media.ic_document'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('隐私政策')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('privacyPolicy'))
              .alignItems(VerticalAlign.Center)
            }
            .backgroundColor(Color.White)
            .borderRadius(Constants.CARD_RADIUS)
            .margin({ bottom: 16 })
          }
          
          // 设置选项组4：账户操作
          Column() {
            Text('账户操作')
              .fontSize(Constants.FONT_SIZE_TINY)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ left: 20, bottom: 8 })
              .textAlign(TextAlign.Start)
            
            Column() {
              // 退出登录
              Row() {
                Image($r('app.media.ic_logout'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('退出登录')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('logout'))
              .alignItems(VerticalAlign.Center)
              
              Divider()
                .color('#F0F0F0')
                .width('90%')
                .margin({ left: '5%' })
              
              // 注销账号
              Row() {
                Image($r('app.media.ic_power'))
                  .width(24)
                  .height(24)
                  .margin({ right: 16 })
                
                Text('注销账号')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Color.Red)
                  .layoutWeight(1)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(56)
              .padding({ left: 20, right: 20 })
              .backgroundColor(Color.White)
              .onClick(() => this.onSettingItemClick('deactivate'))
              .alignItems(VerticalAlign.Center)
            }
            .backgroundColor(Color.White)
            .borderRadius(Constants.CARD_RADIUS)
            .margin({ bottom: 16 })
          }
          
          // 底部信息
          Column() {
            Text('版本号 1.0.10')
              .fontSize(Constants.FONT_SIZE_TINY)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ bottom: 8 })
            
            Text('Copyright © 2025 不做计划')
              .fontSize(Constants.FONT_SIZE_TINY)
              .fontColor(Constants.TEXT_SECONDARY)
              .margin({ bottom: 8 })
            
            Text('YR公司 版权所有')
              .fontSize(Constants.FONT_SIZE_TINY)
              .fontColor(Constants.TEXT_SECONDARY)
          }
          .width('100%')
          .padding({ top: 20, bottom: 20 })
          .alignItems(HorizontalAlign.Center)
        }
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .backgroundColor(Constants.SECONDARY_COLOR)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Constants.SECONDARY_COLOR)
  }
}
