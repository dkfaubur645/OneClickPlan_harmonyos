import { PlanItem } from '../common/Types'
import { DataService } from '../common/DataService'
import { Constants } from '../common/Constants'

@Component
export struct PlanCard {
  @Prop plan: PlanItem
  onCardClick?: () => void
  onLikeChange?: (planId: string, likes: number) => void
  @State private isLiked: boolean = false
  @State private currentLikes: number = 0

  aboutToAppear() {
    this.currentLikes = DataService.getPlanLikes(this.plan.id)
    this.isLiked = DataService.isLiked(this.plan.id)
  }

  private onLikeClick() {
    const result = DataService.toggleLike(this.plan.id)
    this.isLiked = result.isLiked
    this.currentLikes = result.likes
    this.onLikeChange?.(this.plan.id, this.currentLikes)
  }

  build() {
    Column() {
      // 封面图片或文字封面
      Stack() {
        if (this.plan.coverImage) {
          Image(this.plan.coverImage)
            .width('100%')
            .height(160)
            .borderRadius({ topLeft: Constants.CARD_RADIUS, topRight: Constants.CARD_RADIUS })
            .objectFit(ImageFit.Cover)
        } else {
          // 文字封面
          Column() {
            Text(this.plan.title)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(DataService.generateTextCover(this.plan.title).textColor)
              .textAlign(TextAlign.Center)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .height(160)
          .backgroundColor(DataService.generateTextCover(this.plan.title).backgroundColor)
          .borderRadius({ topLeft: Constants.CARD_RADIUS, topRight: Constants.CARD_RADIUS })
          .justifyContent(FlexAlign.Center)
          .padding(16)
        }
      }
      .width('100%')
      .height(160)

      // 卡片内容
      Column() {
        // 标题
        Text(this.plan.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(Constants.TEXT_PRIMARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: 8 })

        // 描述
        Text(this.plan.description)
          .fontSize(14)
          .fontColor(Constants.TEXT_SECONDARY)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ bottom: 12 })

        // 底部信息
        Row() {
          // 发布者信息
          Row() {
            Image(this.plan.publisher.avatar)
              .width(16)
              .height(16)
              .borderRadius(8)
              .margin({ right: 4 })

            Text(this.plan.publisher.name)
              .fontSize(10)
              .fontColor(Constants.TEXT_SECONDARY)
          }

          Blank()

          // 点赞按钮
          Row() {
            Text(this.isLiked ? '❤️' : '🤍')
              .fontSize(14)
              .margin({ right: 3 })

            Text(this.currentLikes.toString())
              .fontSize(10)
              .fontColor(this.isLiked ? '#FF4757' : Constants.TEXT_SECONDARY)
          }
          .onClick(() => this.onLikeClick())
        }
        .width('100%')
      }
      .padding(16)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(Constants.CARD_RADIUS)
    .shadow({
      radius: 8,
      color: '#1A000000',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => this.onCardClick?.())
  }
}