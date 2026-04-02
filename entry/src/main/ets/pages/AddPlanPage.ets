import { Constants } from '../common/Constants'
import { PlanCategory, PlanItem, Publisher, PlanStatus, ScheduleItem, PlanContent } from '../common/Types'
import { DataService } from '../common/DataService'
import router from '@ohos.router'
import picker from '@ohos.file.picker'
import { cameraPicker, camera } from '@kit.CameraKit'

@Entry
@Component
struct AddPlanPage {
  @State title: string = ''
  @State description: string = ''
  @State selectedCategories: string[] = []
  @State coverImage: ResourceStr | null = null
  // 兼容旧逻辑的纯文本列表（用于少量依赖的地方），实际以 scheduleList 为准
  @State planList: string[] = ['早起锻炼', '学习新技能', '阅读30分钟']
  // 新增：带时间的计划清单
  @State scheduleList: ScheduleItem[] = [
    { time: '', activity: '早起锻炼' } as ScheduleItem,
    { time: '', activity: '学习新技能' } as ScheduleItem,
    { time: '', activity: '阅读30分钟' } as ScheduleItem
  ]

  // 时间选择弹层状态
  @State showTimePicker: boolean = false
  @State pickingIndex: number = -1
  @State pickingField: 'start' | 'end' = 'start'
  @State tempHour: string = '07'
  @State tempMinute: string = '30'
  
  aboutToAppear() {
    // 页面初始化
    console.log('AddPlanPage aboutToAppear')
    
    // 接收页面参数
    const params = router.getParams() as Record<string, Object>
    
    // 处理编辑计划数据
    if (params?.editPlan && params?.isEdit) {
      const editPlan = params.editPlan as PlanItem
      this.title = editPlan.title
      this.description = editPlan.description
      this.coverImage = editPlan.coverImage
      this.selectedCategories = editPlan.categories.map(cat => cat.toString())
      // 优先使用已有的日程表；否则从 tasks 迁移
      if (editPlan.content?.schedule && editPlan.content.schedule.length > 0) {
        this.scheduleList = editPlan.content.schedule.map((item: ScheduleItem, idx: number) => ({ time: item.time || '', activity: item.activity || '' } as ScheduleItem))
      } else {
        const tasks = (editPlan.tasks && editPlan.tasks.length > 0) ? editPlan.tasks : ['']
        this.scheduleList = tasks.map((t: string, idx: number) => ({ time: '', activity: t } as ScheduleItem))
      }
      this.planList = this.scheduleList.map(s => s.activity)
    }
    // 处理草稿数据
    else if (params?.draftPlan) {
      const draft = params.draftPlan as PlanItem
      this.title = draft.title
      this.description = draft.description
      this.coverImage = draft.coverImage
      this.selectedCategories = draft.categories.map(cat => cat.toString())
      if (draft.content?.schedule && draft.content.schedule.length > 0) {
        this.scheduleList = draft.content.schedule.map((item: ScheduleItem, idx: number) => ({ time: item.time || '', activity: item.activity || '' } as ScheduleItem))
      } else {
        const tasks = (draft.tasks && draft.tasks.length > 0) ? draft.tasks : ['']
        this.scheduleList = tasks.map((t: string, idx: number) => ({ time: '', activity: t } as ScheduleItem))
      }
      this.planList = this.scheduleList.map(s => s.activity)
    }
    
    // 处理分类选择页面返回的参数
    if (params?.selectedCategories) {
      this.selectedCategories = params.selectedCategories as string[]
    }
    
    // 从AppStorage读取选中的分类
    const storedCategories = AppStorage.get<string[]>('selectedCategories')
    if (storedCategories && storedCategories.length > 0) {
      this.selectedCategories = storedCategories
    }
  }
  
  onPageShow() {
    // 页面显示时检查是否有新的分类选择
    const storedCategories = AppStorage.get<string[]>('selectedCategories')
    if (storedCategories && storedCategories.length > 0) {
      this.selectedCategories = storedCategories
      // 清除AppStorage中的数据，避免影响下次使用
      AppStorage.delete('selectedCategories')
    }
  }

  onScheduleActivityBlur(index: number): void {
    // Do nothing
  }
  
  // 拆分 "HH:mm-HH:mm" / "HH:mm" -> [start, end]
  private splitTime(range: string): [string, string] {
    if (!range) return ['', '']
    const text = range.replace(/\s+/g, '')
    const m = text.match(/^(\d{2}:\d{2})(?:-(\d{2}:\d{2}))?$/)
    if (!m) return ['', '']
    return [m[1] || '', m[2] || '']
  }

  private composeTime(start: string, end: string): string {
    const s = (start || '').trim()
    const e = (end || '').trim()
    if (s && e) return `${s}-${e}`
    if (s && !e) return s
    if (!s && e) return e
    return ''
  }
  
  onBackClick(): void {
    try {
      router.replaceUrl({ url: 'pages/HomePage' }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onPublishRulesClick(): void {
    // 显示发布规则
    try {
      AlertDialog.show({
        title: '发布规则',
        message: '请确保内容健康、积极向上，遵守相关法律法规。',
        primaryButton: {
          value: '确定',
          action: (): void => {
            console.info('用户确认了发布规则')
          }
        }
      })
    } catch (error) {
      console.error('Dialog error:', error)
    }
  }
  
  onAddCoverImage(): void {
    // 显示选择方式弹窗
    AlertDialog.show({
      title: '选择封面',
      message: '请选择获取封面的方式',
      primaryButton: {
          value: '拍照',
          action: (): void => {
            this.takePhoto()
          }
        },
        secondaryButton: {
          value: '从相册选择',
          action: (): void => {
            this.selectFromAlbum()
          }
        },
        cancel: (): void => {
          console.log('用户取消选择封面')
        }
    })
  }



  // 拍照功能
  async takePhoto(): Promise<void> {
    try {
      const cameraPickerProfile: cameraPicker.PickerProfile = {
        cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK,
        videoDuration: 30
      }
      const cameraPickerResult: cameraPicker.PickerResult = await cameraPicker.pick(getContext(), 
        [cameraPicker.PickerMediaType.PHOTO], cameraPickerProfile)
      
      if (cameraPickerResult && cameraPickerResult.resultUri) {
        this.coverImage = cameraPickerResult.resultUri
        AlertDialog.show({
          title: '拍照成功',
          message: '照片已设置为封面',
          primaryButton: {
            value: '确定',
            action: (): void => {}
          }
        })
      }
    } catch (error) {
      console.error('拍照失败:', error)
      AlertDialog.show({
        title: '拍照失败',
        message: '请重试',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
    }
  }

  // 从相册选择
  async selectFromAlbum(): Promise<void> {
    try {
      const photoSelectOptions = new picker.PhotoSelectOptions()
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE
      photoSelectOptions.maxSelectNumber = 1
      
      const photoPicker = new picker.PhotoViewPicker()
      const result = await photoPicker.select(photoSelectOptions)
      
      if (result.photoUris && result.photoUris.length > 0) {
        this.coverImage = result.photoUris[0]
        AlertDialog.show({
          title: '选择成功',
          message: '图片已设置为封面',
          primaryButton: {
            value: '确定',
            action: (): void => {}
          }
        })
      }
    } catch (error) {
      console.error('选择图片失败:', error)
    }
  }
  
  onCategorySelect(): void {
    // 跳转到分类选择页面
    try {
      router.pushUrl({
        url: 'pages/CategorySelectorPage',
        params: {
          selectedCategories: this.selectedCategories,
          returnPage: 'AddPlanPage'
        }
      })
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  showCategoryPicker(): void {
    try {
      router.pushUrl({
        url: 'pages/CategorySelectorPage',
        params: { 
          selectedCategories: this.selectedCategories,
          returnPage: 'AddPlanPage'
        }
      }, router.RouterMode.Single)
    } catch (error) {
      console.error('Navigation error:', error)
    }
  }
  
  onAddPlanItem(): void {
    // 兼容旧按钮，转到新增 schedule 项
    this.onAddScheduleItem()
  }
  
  onPlanItemChange(index: number, value: string): void {
    // 兼容旧方法：仅更新 activity
    if (this.scheduleList[index]) {
      this.scheduleList[index].activity = value
      this.planList[index] = value
    }
  }

  // 新增：新增一行带时间的计划
  onAddScheduleItem(): void {
    const newId = `sch_${Date.now()}_${Math.floor(Math.random() * 100000)}`
    const newItem: ScheduleItem = { time: '', activity: '' }
    this.scheduleList = this.scheduleList.concat([newItem])
    this.planList = this.planList.concat([''])
  }

  private onScheduleStartChange(index: number, value: string): void {
    const parts = this.splitTime(this.scheduleList[index]?.time || '')
    const end = parts[1]
    const newTime = this.composeTime(value, end)
    const next: ScheduleItem[] = this.scheduleList.slice()
    const prev = next[index]
    next[index] = { time: newTime, activity: prev?.activity ?? '' }
    this.scheduleList = next
  }

  private onScheduleEndChange(index: number, value: string): void {
    const parts = this.splitTime(this.scheduleList[index]?.time || '')
    const start = parts[0]
    const newTime = this.composeTime(start, value)
    const next: ScheduleItem[] = this.scheduleList.slice()
    const prev = next[index]
    next[index] = { time: newTime, activity: prev?.activity ?? '' }
    this.scheduleList = next
  }

  private onScheduleActivityChange(index: number, value: string): void {
    const next: ScheduleItem[] = this.scheduleList.slice()
    const prev = next[index]
    next[index] = { time: prev?.time ?? '', activity: value }
    this.scheduleList = next
    const planNext: string[] = this.planList.slice()
    planNext[index] = value
    this.planList = planNext
  }

  private getScheduleStartText(index: number): string {
    const parts = this.splitTime(this.scheduleList[index]?.time || '')
    return parts[0]
  }

  private getScheduleEndText(index: number): string {
    const parts = this.splitTime(this.scheduleList[index]?.time || '')
    return parts[1]
  }
  onSaveDraft(): void {
    if (!this.title.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入计划标题',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
      return
    }
    
    try {
      // 生成任务与日程（保留唯一 id）
      const cleanedSchedule: ScheduleItem[] = this.scheduleList
        .map(s => ({ time: (s.time || '').trim(), activity: (s.activity || '').trim() } as ScheduleItem))
        .filter(s => s.activity !== '')
      const taskList: string[] = cleanedSchedule.map(s => s.activity)

      // 创建草稿计划对象
      const draftPlan: PlanItem = {
        id: Date.now().toString(),
        title: this.title,
        description: this.description,
        coverImage: this.coverImage || '',
        categories: this.selectedCategories.map(cat => cat as PlanCategory),
        status: PlanStatus.DRAFT,
        likes: 0,
        publishDate: new Date().toISOString().split('T')[0],
        publisher: {
          id: 'current_user',
          name: '当前用户',
          avatar: ''
        } as Publisher,
        tasks: taskList,
        content: ({
          method: taskList,
          schedule: cleanedSchedule,
          tips: [] as string[]
        } as PlanContent)
      }
      
      // 保存草稿到本地存储
      DataService.saveDraft(draftPlan)
      
      AlertDialog.show({
        title: '保存成功',
        message: '草稿已保存到个人中心',
        primaryButton: {
          value: '确定',
          action: (): void => {
            this.onBackClick()
          }
        }
      })
    } catch (error) {
      console.error('Save draft error:', error)
      AlertDialog.show({
        title: '保存失败',
        message: '草稿保存失败，请重试',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
    }
  }
  
  onPublishTemplate(): void {
    if (!this.title.trim()) {
      AlertDialog.show({
        title: '提示',
        message: '请输入计划标题',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
      return
    }
    
    if (this.selectedCategories.length === 0) {
      AlertDialog.show({
        title: '提示',
        message: '请选择至少一个分类标签',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
      return
    }
    
    if (this.scheduleList.filter(item => (item.activity || '').trim() !== '').length === 0) {
      AlertDialog.show({
        title: '提示',
        message: '请添加至少一个计划项目',
        primaryButton: {
          value: '确定',
          action: (): void => {}
        }
      })
      return
    }
    
    try {
      const params = router.getParams() as Record<string, Object>
      const isEditMode = params?.isEdit && params?.editPlan
      const cleanedSchedule: ScheduleItem[] = this.scheduleList
        .map(s => ({ time: (s.time || '').trim(), activity: (s.activity || '').trim() } as ScheduleItem))
        .filter(s => s.activity !== '')
      const taskList: string[] = cleanedSchedule.map(s => s.activity)
      
      if (isEditMode) {
        // 编辑模式：更新现有计划
        const originalPlan = params.editPlan as PlanItem
        const updatedPlan: PlanItem = {
          id: originalPlan.id,
          title: this.title,
          description: this.description,
          coverImage: this.coverImage || originalPlan.coverImage,
          categories: this.selectedCategories.map(cat => cat as PlanCategory),
          publisher: originalPlan.publisher,
          likes: originalPlan.likes,
          publishDate: originalPlan.publishDate,
          tasks: taskList,
          content: ({
            method: taskList,
            schedule: cleanedSchedule,
            tips: (originalPlan.content?.tips || ([] as string[])) as string[]
          } as PlanContent),
          status: originalPlan.status,
          isDraft: originalPlan.isDraft,
          publishTime: originalPlan.publishTime
        }
        DataService.updatePlan(updatedPlan)
      } else {
        // 新建发布
        const newPlan: PlanItem = {
          id: Date.now().toString(),
          title: this.title,
          description: this.description,
          coverImage: this.coverImage || '',
          categories: this.selectedCategories.map(cat => cat as PlanCategory),
          publisher: {
            id: 'current_user',
            name: '当前用户',
            avatar: ''
          } as Publisher,
          likes: 0,
          publishDate: new Date().toISOString().split('T')[0],
          tasks: taskList,
          content: ({
            method: taskList,
            schedule: cleanedSchedule,
            tips: [] as string[]
          } as PlanContent),
          status: PlanStatus.PUBLISHED,
          isDraft: false,
          publishTime: new Date().toISOString()
        }
        DataService.publishPlan(newPlan)
      }

      AlertDialog.show({
        title: '发布成功',
        message: '模板已发布，快去计划广场看看吧！',
        primaryButton: {
          value: '确定',
          action: (): void => {
            this.onBackClick()
          }
        }
      })
    } catch (error) {
      console.error('Publish template error:', error)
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
          .onClick((): void => this.onBackClick())
        
        Blank()
        
        Row() {
          Text('发布规则')
            .fontSize(Constants.FONT_SIZE_SMALL)
            .fontColor(Constants.TEXT_SECONDARY)
            .margin({ right: 8 })
          
          Image($r('app.media.ic_help'))
            .width(20)
            .height(20)
        }
        .onClick((): void => this.onPublishRulesClick())
      }
      .width('100%')
      .height(Constants.HEADER_HEIGHT)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .expandSafeArea()
      
      // 主要内容区域
      Scroll() {
        Column() {
          // 封面图上传
          Column() {
            Text('添加封面图')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontColor(Constants.TEXT_PRIMARY)
              .fontWeight(FontWeight.Medium)
              .margin({ bottom: 16 })
              .textAlign(TextAlign.Start)
            
            // 封面图预览区域
            if (this.coverImage) {
              // 已有封面图
              Image(this.coverImage)
                .width('100%')
                .height(200)
                .objectFit(ImageFit.Cover)
                .borderRadius(Constants.CARD_RADIUS)
                .onClick((): void => this.onAddCoverImage())
            } else {
              // 文字封面预览或默认添加图标
              if (this.title.trim() !== '') {
                // 显示文字封面预览
                Stack() {
                  Column() {
                    Text(this.title)
                      .fontSize(20)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(DataService.generateTextCover(this.title).textColor)
                      .textAlign(TextAlign.Center)
                      .maxLines(3)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .padding(20)
                    
                    Text('文字封面')
                      .fontSize(12)
                      .fontColor(DataService.generateTextCover(this.title).textColor)
                      .opacity(0.7)
                      .margin({ top: 8 })
                  }
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                }
                .width('100%')
                .height(200)
                .backgroundColor(DataService.generateTextCover(this.title).backgroundColor)
                .borderRadius(Constants.CARD_RADIUS)
                .alignContent(Alignment.Center)
                 .onClick((): void => this.onAddCoverImage())
              } else {
                // 默认添加图标
                Column() {
                  Image($r('app.media.ic_add'))
                    .width(48)
                    .height(48)
                    .fillColor(Constants.TEXT_SECONDARY)
                    .margin({ bottom: 12 })
                  
                  Text('点击添加封面图')
                    .fontSize(Constants.FONT_SIZE_SMALL)
                    .fontColor(Constants.TEXT_SECONDARY)
                  
                  Text('未上传时将自动生成文字封面')
                    .fontSize(10)
                    .fontColor(Constants.TEXT_SECONDARY)
                    .opacity(0.7)
                    .margin({ top: 4 });
                }
                .width('100%')
                .height(200)
                .backgroundColor('#F8F9FA')
                .borderRadius(Constants.CARD_RADIUS)
                .border({ width: 2, color: '#E9ECEF', style: BorderStyle.Dashed })
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .onClick((): void => this.onAddCoverImage())
              }
            }
          }
          .margin({ bottom: 24 })
        
        // 标题输入
          Column() {
            Text('添加标题')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
              .textAlign(TextAlign.Start)
            
            TextInput({ placeholder: '请输入计划标题' })
              .width('100%')
              .height(48)
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .backgroundColor('#F5F5F5')
              .borderRadius(Constants.CARD_RADIUS)
              .padding({ left: 16, right: 16 })
              .onChange((value: string): void => {
                this.title = value
              });
          }
          .margin({ bottom: 24 })
          
          // 介绍输入
          Column() {
            Text('添加介绍')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
              .textAlign(TextAlign.Start)
            
            TextArea({ placeholder: '请输入计划介绍' })
              .width('100%')
              .height(80)
              .fontSize(Constants.FONT_SIZE_SMALL)
              .backgroundColor('#F5F5F5')
              .borderRadius(Constants.CARD_RADIUS)
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .onChange((value: string): void => {
                this.description = value
              })
          }
          .margin({ bottom: 24 })
          
          // 分类选择
          Column() {
            Text('选择分类')
              .fontSize(Constants.FONT_SIZE_MEDIUM)
              .fontWeight(FontWeight.Bold)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
              .textAlign(TextAlign.Start)
            
            Column() {
              Row() {
                Text(this.selectedCategories.length > 0 ? `已选择${this.selectedCategories.length}个` : '请选择')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(this.selectedCategories.length > 0 ? Constants.PRIMARY_COLOR : Constants.TEXT_PRIMARY)
                  .layoutWeight(1)
                  .textAlign(TextAlign.Start)
                
                Image($r('app.media.ic_arrow_right'))
                  .width(20)
                  .height(20)
              }
              .width('100%')
              .height(48)
              .padding({ left: 16, right: 16 })
              .alignItems(VerticalAlign.Center)
              
              // 显示选中的分类
              if (this.selectedCategories.length > 0) {
                Flex({ 
                  direction: FlexDirection.Row, 
                  wrap: FlexWrap.Wrap,
                  justifyContent: FlexAlign.Start
                }) {
                  ForEach(this.selectedCategories, (category: string) => {
                    Text(category)
                      .fontSize(Constants.FONT_SIZE_SMALL)
                      .fontColor(Constants.PRIMARY_COLOR)
                      .backgroundColor('#F0F8FF')
                      .borderRadius(12)
                      .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                      .margin({ right: 8, bottom: 8 })
                  })
                }
                .padding({ left: 16, right: 16, bottom: 12 })
              }
            }
            .width('100%')
            .backgroundColor('#F5F5F5')
            .borderRadius(Constants.CARD_RADIUS)
            .onClick((): void => this.showCategoryPicker())
          }
          .margin({ bottom: 24 })
          
          // 计划清单（带时间）
          Column() {
            Text('计划清单')
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontColor(Constants.TEXT_PRIMARY)
              .margin({ bottom: 8 })
              .textAlign(TextAlign.Start)
            
            ForEach(this.scheduleList, (item: ScheduleItem, index: number) => {
              // 解析出开始/结束时间文本
              Row() {
                // 开始时间按钮，点击弹出时间选择器
                Button(this.getScheduleStartText(index) || '开始 07:30')
                  .width(96)
                  .height(40)
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .backgroundColor('#FF4D4F')
                  .fontColor(Color.White)
                  .borderRadius(10)
                  .padding({ left: 12, right: 12 })
                  .onClick(() => {
                    this.showTimePicker = true
                    this.pickingIndex = index
                    this.pickingField = 'start'
                    const parts = this.splitTime(this.scheduleList[index]?.time || '')
                    const tm = (parts[0] || '07:30').split(':')
                    const h = tm.length > 0 ? tm[0] : '07'
                    const m = tm.length > 1 ? tm[1] : '30'
                    this.tempHour = h
                    this.tempMinute = m
                  })
                
                Text('—')
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .fontColor(Constants.TEXT_SECONDARY)
                  .margin({ left: 6, right: 6 })
                
                // 结束时间按钮，点击弹出时间选择器
                Button(this.getScheduleEndText(index) || '结束 08:30')
                  .width(96)
                  .height(40)
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .backgroundColor('#FF4D4F')
                  .fontColor(Color.White)
                  .borderRadius(10)
                  .padding({ left: 12, right: 12 })
                  .onClick(() => {
                    this.showTimePicker = true
                    this.pickingIndex = index
                    this.pickingField = 'end'
                    const parts = this.splitTime(this.scheduleList[index]?.time || '')
                    const tm = (parts[1] || '08:30').split(':')
                    const h = tm.length > 0 ? tm[0] : '08'
                    const m = tm.length > 1 ? tm[1] : '30'
                    this.tempHour = h
                    this.tempMinute = m
                  })
                
                // 事项内容
                TextInput({ placeholder: '请输入计划内容', text: item.activity })
                  .key(`text-${index}`)
                  .layoutWeight(1)
                  .height(40)
                  .fontSize(Constants.FONT_SIZE_SMALL)
                  .backgroundColor('#F5F5F5')
                  .borderRadius(10)
                  .padding({ left: 12, right: 12 })
                  .margin({ left: 8 })
                  .onChange((value: string): void => {
                    const planNext: string[] = this.planList.slice()
                    planNext[index] = value
                    this.planList = planNext
                  })
                  .onBlur((): void => this.onScheduleActivityBlur(index))
              }
              .key(index.toString())
              .margin({ bottom: 12 })
            })
            
            Button('新增', { type: ButtonType.Normal })
              .width('100%')
              .height(48)
              .backgroundColor(Constants.PRIMARY_COLOR)
              .borderRadius(Constants.CARD_RADIUS)
              .fontSize(Constants.FONT_SIZE_SMALL)
              .fontWeight(FontWeight.Bold)
              .onClick((): void => this.onAddScheduleItem())
          }
          .margin({ bottom: 24 })
        }
        .padding({ left: 20, right: 20, top: 20, bottom: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      
      // 底部操作按钮
      Row() {
        Button('存草稿', { type: ButtonType.Normal })
          .width('48%')
          .height(Constants.BUTTON_HEIGHT)
          .backgroundColor(Color.White)
          .borderRadius(Constants.CARD_RADIUS)
          .fontSize(Constants.FONT_SIZE_MEDIUM)
          .fontColor(Constants.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .border({ width: 1, color: '#E0E0E0' })
          .onClick((): void => this.onSaveDraft());
        
        Button('发布模版', { type: ButtonType.Normal })
          .width('48%')
          .height(Constants.BUTTON_HEIGHT)
          .backgroundColor(Constants.PRIMARY_COLOR)
          .borderRadius(Constants.CARD_RADIUS)
          .fontSize(Constants.FONT_SIZE_MEDIUM)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .onClick((): void => this.onPublishTemplate());
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 20 })
      .justifyContent(FlexAlign.SpaceBetween)
      .backgroundColor(Color.White)
    }
    
    // 时间选择弹层
    if (this.showTimePicker) {
      Stack() {
        // 半透明遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.5)')
          .onClick(() => { this.showTimePicker = false })
        
        // 弹层内容
        Column() {
          Text('选择时间')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 12 })
            .fontColor('#333333')
          
          Row() {
            // 小时列（00-23）
            Column() {
              Text('小时')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })
              // 滚动选择小时
              Scroll() {
                Column() {
                  ForEach(['00','01','02','03','04','05','06','07','08','09','10','11','12','13','14','15','16','17','18','19','20','21','22','23'], (h: string) => {
                    Button(h)
                      .width(80)
                      .height(36)
                      .backgroundColor(this.tempHour === h ? Constants.PRIMARY_COLOR : '#F5F5F5')
                      .fontColor(this.tempHour === h ? Color.White : '#333333')
                      .borderRadius(8)
                      .margin({ bottom: 6 })
                      .onClick(() => { this.tempHour = h })
                  })
                }
              }
              .width(100)
              .height(160)
            }
            .margin({ right: 12 })
            
            Text(':')
              .fontSize(18)
              .fontColor('#333333')
              .margin({ right: 12 })
            
            // 分钟列（00, 05, 10, ..., 55）
            Column() {
              Text('分钟')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })
              Scroll() {
                Column() {
                  ForEach(['00','05','10','15','20','25','30','35','40','45','50','55'], (m: string) => {
                    Button(m)
                      .width(80)
                      .height(36)
                      .backgroundColor(this.tempMinute === m ? Constants.PRIMARY_COLOR : '#F5F5F5')
                      .fontColor(this.tempMinute === m ? Color.White : '#333333')
                      .borderRadius(8)
                      .margin({ bottom: 6 })
                      .onClick(() => { this.tempMinute = m })
                  })
                }
              }
              .width(100)
              .height(160)
            }
          }
          .margin({ bottom: 16 })
          
          Row() {
            Button('取消')
              .width(100)
              .height(40)
              .backgroundColor('#F5F5F5')
              .fontColor('#333333')
              .borderRadius(10)
              .onClick(() => { this.showTimePicker = false })
            
            Button('确定')
              .width(100)
              .height(40)
              .backgroundColor(Constants.PRIMARY_COLOR)
              .fontColor(Color.White)
              .borderRadius(10)
              .margin({ left: 12 })
              .onClick(() => {
                const timeStr = `${this.tempHour}:${this.tempMinute}`
                const parts = this.splitTime(this.scheduleList[this.pickingIndex]?.time || '')
                const next: ScheduleItem[] = this.scheduleList.slice()
                const prev = next[this.pickingIndex]
                if (this.pickingField === 'start') {
                  next[this.pickingIndex] = { time: this.composeTime(timeStr, parts[1]), activity: prev?.activity ?? '' } as ScheduleItem
                } else {
                  next[this.pickingIndex] = { time: this.composeTime(parts[0], timeStr), activity: prev?.activity ?? '' } as ScheduleItem
                }
                this.scheduleList = next
                this.showTimePicker = false
              })
          }
          .justifyContent(FlexAlign.Center)
        }
        .width(320)
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius(12)
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
    }
    }
      .width('100%')
      .height('100%')
      .backgroundColor(Constants.SECONDARY_COLOR)
  }
}
