import { PlanItem, PlanCategory, PlanStatus, Publisher, PlanContent, ScheduleItem, UserInfo, TextCover, LikeResult } from './Types'
// 新增：文件系统与上下文支持
import { fileIo as fs } from '@kit.CoreFileKit'
import { buffer } from '@kit.ArkTS'
import { common } from '@kit.AbilityKit'

export class DataService {
  // 持久化：应用私有目录与文件名
  private static filesDir: string | null = null
  private static readonly DRAFT_FILE: string = 'draft_plans.json'
  private static readonly PUBLISHED_FILE: string = 'published_plans.json'

  // 初始化：加载 JSON 到内存
  static init(context: common.UIAbilityContext): void {
    try {
      DataService.filesDir = context.filesDir
      DataService.ensureJsonFile(DataService.DRAFT_FILE)
      DataService.ensureJsonFile(DataService.PUBLISHED_FILE)
      DataService.draftsList = DataService.readJsonArray<PlanItem>(DataService.DRAFT_FILE)
      DataService.publishedPlans = DataService.readJsonArray<PlanItem>(DataService.PUBLISHED_FILE)
    } catch (e) {
      console.error('DataService.init error:', e)
    }
  }

  // 组装文件路径
  private static getFilePath(fileName: string): string | null {
    return DataService.filesDir ? `${DataService.filesDir}/${fileName}` : null
  }

  // 确保文件存在
  private static ensureJsonFile(fileName: string): void {
    const fp = DataService.getFilePath(fileName)
    if (!fp) return
    try {
      let exists = true
      try { fs.accessSync(fp) } catch (_) { exists = false }
      if (!exists) {
        const file = fs.openSync(fp, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
        fs.writeSync(file.fd, JSON.stringify([]), { offset: 0, length: JSON.stringify([]).length, encoding: 'utf-8' })
        fs.closeSync(file)
      }
    } catch (err) {
      console.error('ensureJsonFile error:', err)
    }
  }

  // 读取数组 JSON
  private static readJsonArray<T>(fileName: string): T[] {
    const fp = DataService.getFilePath(fileName)
    if (!fp) return []
    try {
      const file = fs.openSync(fp, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
      const st = fs.statSync(fp)
      const len = Math.max(2, st.size)
      const ab = new ArrayBuffer(len)
      const readLen = fs.readSync(file.fd, ab, { offset: 0, length: len })
      fs.closeSync(file)
      const buf = buffer.from(ab, 0, readLen)
      const text = buf.toString()
      return JSON.parse(text || '[]') as T[]
    } catch (err) {
      console.error('readJsonArray error:', err)
      return []
    }
  }

  // 写入数组 JSON
  private static writeJsonArray<T>(fileName: string, data: T[]): void {
    const fp = DataService.getFilePath(fileName)
    if (!fp) return
    try {
      try { fs.unlinkSync(fp) } catch (_) {}
      const file = fs.openSync(fp, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE)
      fs.writeSync(file.fd, JSON.stringify(data), { offset: 0, length: JSON.stringify(data).length, encoding: 'utf-8' })
      fs.closeSync(file)
    } catch (err) {
      console.error('writeJsonArray error:', err)
    }
  }

  // 生成文字封面颜色配置
  static generateTextCover(title: string): TextCover {
    // 背景颜色数组
    const backgroundColors = [
      '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7',
      '#DDA0DD', '#98D8C8', '#F7DC6F', '#BB8FCE', '#85C1E9',
      '#F8C471', '#82E0AA', '#F1948A', '#85C1E9', '#D7BDE2',
      '#FF8A80', '#80CBC4', '#81C784', '#FFB74D', '#F06292',
      '#9575CD', '#64B5F6', '#4DB6AC', '#AED581', '#FFD54F'
    ]
    
    // 文字颜色数组（深色系，确保在浅色背景上可读）
    const textColors = [
      '#2C3E50', '#34495E', '#7F8C8D', '#8E44AD', '#2980B9',
      '#16A085', '#27AE60', '#F39C12', '#E67E22', '#E74C3C',
      '#9B59B6', '#3498DB', '#1ABC9C', '#F1C40F', '#E67E22'
    ]
    
    // 使用标题长度和字符码生成随机索引
    const titleHash = title.split('').reduce((acc, char) => acc + char.charCodeAt(0), 0)
    const bgIndex = titleHash % backgroundColors.length
    const textIndex = (titleHash + title.length) % textColors.length
    
    return {
      backgroundColor: backgroundColors[bgIndex],
      textColor: textColors[textIndex]
    } as TextCover
  }

  // 模拟计划数据
  static getMockPlans(): PlanItem[] {
    return [
      {
        id: '1',
        title: '《陷入我们的热恋》',
        description: '同款清单给你们扒来了',
        coverImage: $r('app.media.cover1'),
        categories: [PlanCategory.HOT],
        publisher: {
          id: 'p1',
          name: '不做计划',
          avatar: $r('app.media.avatar1')
        },
        likes: 24,
        publishDate: '2025-01-15',
        tasks: ['日常', '生活'],
        content: {
          method: [
            '高考结束必做10件事!',
            '《陷入我们的热恋》版'
          ],
          schedule: [],
          tips: []
        }
      },
      {
        id: '2',
        title: '玩一小时学一小时adhd学习法',
        description: '高效学习方法',
        coverImage: $r('app.media.cover2'),
        categories: [PlanCategory.STUDY],
        publisher: {
          id: 'p2',
          name: 'NDP_TFIURB',
          avatar: $r('app.media.avatar2')
        },
        likes: 904,
        publishDate: '2025-01-14',
        tasks: ['学习', '方法'],
        content: {
          method: [
            '因为每次进入学习状态都需要一定时间,这样划分可以减少被休息打断的时间。',
            '为了暗示自己每天只用进入2-3次学习状态',
            '告诉自己,如果能在8-9小时内完成所有工作,剩下时间就可以自行安排。'
          ],
          schedule: [
            { time: '00:00 -00:30', activity: '洗漱睡觉' },
            { time: '07:30', activity: '起床洗漱、做早饭' },
            { time: '08:30', activity: '吃早饭、刷手机' },
            { time: '09:00 -13:00', activity: '学4个小时' },
            { time: '13:00 -15:00', activity: '做午饭、家务' },
            { time: '15:00 -19:00', activity: '学4个小时' },
            { time: '19:00 -20:30', activity: '晚饭' },
            { time: '20:30 -21:30', activity: '学一个小时' },
            { time: '21:30 -24:00', activity: '休闲时间' }
          ],
          tips: []
        }
      },
      {
        id: '3',
        title: '生理期一周计划',
        description: '轻松实现双倍瘦!!!',
        coverImage: $r('app.media.cover3'),
        categories: [PlanCategory.DAILY],
        publisher: {
          id: 'p3',
          name: '莫哈哈',
          avatar: $r('app.media.avatar3')
        },
        likes: 610,
        publishDate: '2025-01-13',
        tasks: ['日常', '健康'],
        content: {
          method: [],
          schedule: [],
          tips: []
        }
      },
      {
        id: '4',
        title: '小基数一周高效运动计划,亲测有效!!!',
        description: '高效运动方法',
        coverImage: $r('app.media.cover4'),
        categories: [PlanCategory.FITNESS],
        publisher: {
          id: 'p4',
          name: '莫哈哈',
          avatar: $r('app.media.avatar4')
        },
        likes: 642,
        publishDate: '2025-01-12',
        tasks: ['健身', '运动'],
        content: {
          method: [],
          schedule: [],
          tips: []
        }
      },
      {
        id: '5',
        title: '早起计划',
        description: '养成早起的好习惯，提升生活质量',
        coverImage: '',
        categories: [PlanCategory.DAILY],
        publisher: {
          id: 'user1',
          name: '小明',
          avatar: $r('app.media.avatar_1')
        },
        likes: 128,
        publishDate: '2024-01-15',
        tasks: ['早起', '健康', '习惯'],
        content: {
          method: [
            '设定固定的睡觉时间',
            '准备舒适的睡眠环境',
            '避免睡前使用电子设备'
          ],
          schedule: [
            { time: '21:30', activity: '准备睡觉' },
            { time: '22:00', activity: '上床休息' },
            { time: '06:00', activity: '起床' },
            { time: '06:30', activity: '晨练' }
          ],
          tips: [
            '坚持21天形成习惯',
            '可以设置多个闹钟'
          ]
        }
      },
      {
        id: '6',
        title: '健身计划',
        description: '科学健身，塑造完美身材',
        coverImage: '',
        categories: [PlanCategory.FITNESS],
        publisher: {
          id: 'user2',
          name: '健身达人',
          avatar: $r('app.media.avatar_2')
        },
        likes: 256,
        publishDate: '2024-01-10',
        tasks: ['健身', '减肥', '塑形'],
        content: {
          method: [
            '制定合理的训练计划',
            '注意饮食搭配',
            '保证充足休息'
          ],
          schedule: [
            { time: '07:00', activity: '热身运动' },
            { time: '07:15', activity: '力量训练' },
            { time: '08:00', activity: '有氧运动' },
            { time: '08:30', activity: '拉伸放松' }
          ],
          tips: [
            '循序渐进，避免受伤',
            '坚持记录训练数据'
          ]
        }
      },
      {
        id: '7',
        title: '学习计划',
        description: '高效学习方法，提升学习效率',
        coverImage: '',
        categories: [PlanCategory.STUDY],
        publisher: {
          id: 'user3',
          name: '学霸小王',
          avatar: $r('app.media.avatar_3')
        },
        likes: 89,
        publishDate: '2024-01-08',
        tasks: ['学习', '效率', '方法'],
        content: {
          method: [
            '制定学习目标',
            '选择合适的学习环境',
            '使用番茄工作法'
          ],
          schedule: [
            { time: '19:00', activity: '复习今日内容' },
            { time: '19:30', activity: '预习明日课程' },
            { time: '20:30', activity: '完成作业' },
            { time: '21:30', activity: '总结反思' }
          ],
          tips: [
            '定期复习巩固',
            '保持学习兴趣'
          ]
        }
      },
      {
        id: '8',
        title: '阅读计划',
        description: '培养阅读习惯，丰富知识储备',
        coverImage: '',
        categories: [PlanCategory.LIGHT],
        publisher: {
          id: 'user4',
          name: '书虫小李',
          avatar: $r('app.media.avatar_4')
        },
        likes: 167,
        publishDate: '2024-01-05',
        tasks: ['阅读', '知识', '习惯'],
        content: {
          method: [
            '选择感兴趣的书籍',
            '制定阅读计划',
            '做好读书笔记'
          ],
          schedule: [],
          tips: []
        }
      },
      {
        id: '9',
        title: '冥想练习',
        description: '通过冥想放松身心，提升专注力',
        coverImage: '',
        categories: [PlanCategory.LIGHT],
        publisher: {
          id: 'user5',
          name: '禅心',
          avatar: $r('app.media.avatar_5')
        },
        likes: 203,
        publishDate: '2024-01-20',
        tasks: ['冥想', '放松', '专注'],
        content: {
          method: [
            '找一个安静的环境',
            '保持舒适的坐姿',
            '专注于呼吸'
          ],
          schedule: [
            { time: '06:00', activity: '晨间冥想' },
            { time: '12:00', activity: '午休冥想' },
            { time: '21:00', activity: '睡前冥想' }
          ],
          tips: [
            '从5分钟开始练习',
            '保持规律的练习时间'
          ]
        }
      },
      {
        id: '10',
        title: '减肥瘦身',
        description: '科学减肥，健康瘦身不反弹',
        coverImage: '',
        categories: [PlanCategory.FITNESS],
        publisher: {
          id: 'user6',
          name: '瘦身教练',
          avatar: $r('app.media.avatar_1')
        },
        likes: 445,
        publishDate: '2024-01-18',
        tasks: ['减肥', '瘦身', '健康'],
        content: {
          method: [
            '控制饮食热量',
            '增加有氧运动',
            '保证充足睡眠'
          ],
          schedule: [
            { time: '07:00', activity: '晨跑30分钟' },
            { time: '12:00', activity: '健康午餐' },
            { time: '18:00', activity: '力量训练' },
            { time: '20:00', activity: '轻食晚餐' }
          ],
          tips: [
            '每周称重记录',
            '拍照对比效果'
          ]
        }
      },
      {
        id: '11',
        title: '英语学习',
        description: '每日英语练习，提升口语水平',
        coverImage: '',
        categories: [PlanCategory.STUDY],
        publisher: {
          id: 'user7',
          name: 'English Teacher',
          avatar: $r('app.media.avatar_2')
        },
        likes: 312,
        publishDate: '2024-01-16',
        tasks: ['英语', '口语', '学习'],
        content: {
          method: [
            '每日单词背诵',
            '听力练习',
            '口语对话练习'
          ],
          schedule: [
            { time: '07:30', activity: '背诵20个单词' },
            { time: '12:30', activity: '听力练习30分钟' },
            { time: '19:00', activity: '口语练习' },
            { time: '21:00', activity: '复习当日内容' }
          ],
          tips: [
            '使用英语学习APP',
            '找语伴练习对话'
          ]
        }
      },
      {
        id: '12',
        title: '护肤保养',
        description: '科学护肤，保持肌肤年轻状态',
        coverImage: '',
        categories: [PlanCategory.DAILY],
        publisher: {
          id: 'user8',
          name: '美肌达人',
          avatar: $r('app.media.avatar_3')
        },
        likes: 189,
        publishDate: '2024-01-14',
        tasks: ['护肤', '保养', '美容'],
        content: {
          method: [
            '温和清洁',
            '补水保湿',
            '防晒保护'
          ],
          schedule: [
            { time: '07:00', activity: '晨间护肤' },
            { time: '12:00', activity: '补涂防晒' },
            { time: '22:00', activity: '晚间护肤' }
          ],
          tips: [
            '根据肌肤类型选择产品',
            '坚持使用防晒霜'
          ]
        }
      },
      {
        id: '13',
        title: '理财规划',
        description: '合理理财，实现财务自由',
        coverImage: '',
        categories: [PlanCategory.LIGHT],
        publisher: {
          id: 'user9',
          name: '理财专家',
          avatar: $r('app.media.avatar_4')
        },
        likes: 278,
        publishDate: '2024-01-12',
        tasks: ['理财', '投资', '储蓄'],
        content: {
          method: [
            '制定预算计划',
            '分散投资风险',
            '定期储蓄'
          ],
          schedule: [
            { time: '09:00', activity: '查看投资收益' },
            { time: '12:00', activity: '学习理财知识' },
            { time: '20:00', activity: '记录当日支出' }
          ],
          tips: [
            '不要把鸡蛋放在一个篮子里',
            '长期投资更稳健'
          ]
        }
      },
      {
        id: '14',
        title: '烹饪学习',
        description: '学会做菜，享受美食生活',
        coverImage: '',
        categories: [PlanCategory.DAILY],
        publisher: {
          id: 'user10',
          name: '厨艺大师',
          avatar: $r('app.media.avatar_5')
        },
        likes: 156,
        publishDate: '2024-01-11',
        tasks: ['烹饪', '美食', '生活'],
        content: {
          method: [
            '学习基础刀工',
            '掌握调味技巧',
            '练习经典菜谱'
          ],
          schedule: [
            { time: '11:00', activity: '准备食材' },
            { time: '11:30', activity: '烹饪练习' },
            { time: '12:30', activity: '品尝总结' }
          ],
          tips: [
            '从简单菜谱开始',
            '注意食品安全'
          ]
        }
      },
      {
        id: '15',
        title: '瑜伽练习',
        description: '柔韧身体，平静心灵',
        coverImage: '',
        categories: [PlanCategory.FITNESS],
        publisher: {
          id: 'user11',
          name: '瑜伽老师',
          avatar: $r('app.media.avatar_1')
        },
        likes: 234,
        publishDate: '2024-01-09',
        tasks: ['瑜伽', '柔韧', '放松'],
        content: {
          method: [
            '热身准备',
            '基础体式练习',
            '冥想放松'
          ],
          schedule: [
            { time: '06:30', activity: '晨间瑜伽' },
            { time: '18:30', activity: '晚间瑜伽' }
          ],
          tips: [
            '循序渐进，不要勉强',
            '保持呼吸顺畅'
          ]
        }
      },
      {
        id: '16',
        title: '写作练习',
        description: '提升文笔，记录生活点滴',
        coverImage: '',
        categories: [PlanCategory.STUDY],
        publisher: {
          id: 'user12',
          name: '文字工作者',
          avatar: $r('app.media.avatar_2')
        },
        likes: 145,
        publishDate: '2024-01-07',
        tasks: ['写作', '文笔', '记录'],
        content: {
          method: [
            '每日写作练习',
            '阅读优秀作品',
            '积累素材'
          ],
          schedule: [
            { time: '08:00', activity: '晨间写作' },
            { time: '14:00', activity: '阅读学习' },
            { time: '20:00', activity: '整理素材' }
          ],
          tips: [
            '坚持每日写作',
            '多读多写多思考'
          ]
        }
      },
      {
        id: '17',
        title: '摄影技巧',
        description: '掌握摄影技巧，记录美好瞬间',
        coverImage: '',
        categories: [PlanCategory.LIGHT],
        publisher: {
          id: 'user13',
          name: '摄影师',
          avatar: $r('app.media.avatar_3')
        },
        likes: 198,
        publishDate: '2024-01-06',
        tasks: ['摄影', '技巧', '艺术'],
        content: {
          method: [
            '学习构图技巧',
            '掌握光线运用',
            '后期处理技巧'
          ],
          schedule: [
            { time: '09:00', activity: '理论学习' },
            { time: '14:00', activity: '实拍练习' },
            { time: '19:00', activity: '后期处理' }
          ],
          tips: [
            '多拍多练多总结',
            '关注光线变化'
          ]
        }
      },
      {
        id: '18',
        title: '音乐学习',
        description: '学习乐器，陶冶情操',
        coverImage: '',
        categories: [PlanCategory.LIGHT],
        publisher: {
          id: 'user14',
          name: '音乐老师',
          avatar: $r('app.media.avatar_4')
        },
        likes: 167,
        publishDate: '2024-01-04',
        tasks: ['音乐', '乐器', '艺术'],
        content: {
          method: [
            '基础乐理学习',
            '指法练习',
            '曲目练习'
          ],
          schedule: [
            { time: '19:00', activity: '乐理学习' },
            { time: '19:30', activity: '指法练习' },
            { time: '20:00', activity: '曲目练习' }
          ],
          tips: [
            '每日坚持练习',
            '从简单曲目开始'
          ]
        }
      },
      {
        id: '19',
        title: '跑步训练',
        description: '科学跑步，提升体能',
        coverImage: '',
        categories: [PlanCategory.FITNESS],
        publisher: {
          id: 'user15',
          name: '跑步达人',
          avatar: $r('app.media.avatar_5')
        },
        likes: 289,
        publishDate: '2024-01-03',
        tasks: ['跑步', '体能', '健康'],
        content: {
          method: [
            '制定跑步计划',
            '选择合适装备',
            '注意跑步姿势'
          ],
          schedule: [
            { time: '06:00', activity: '热身准备' },
            { time: '06:15', activity: '跑步训练' },
            { time: '07:00', activity: '拉伸放松' }
          ],
          tips: [
            '循序渐进增加距离',
            '注意补充水分'
          ]
        }
      }
    ]
  }

  // 获取用户信息
  static getUserInfo(): UserInfo {
    return {
      id: 'NDP_SUIA7J',
      name: 'NDP_SUIA7J',
      avatar: $r('app.media.avatar_default'),
      motto: '这家伙很懒,什么都没留下~',
      riceGrains: 1000
    }
  }

  // 获取分类列表
  static getCategories(): PlanCategory[] {
    return [
      PlanCategory.HOT,
      PlanCategory.ALL,
      PlanCategory.LIGHT,
      PlanCategory.FITNESS,
      PlanCategory.DAILY,
      PlanCategory.STUDY,
      PlanCategory.ADVENTURE,
      PlanCategory.FOOD,
      PlanCategory.PET,
      PlanCategory.WILD,
      PlanCategory.TRAVEL,
      PlanCategory.LIFE,
      PlanCategory.WORK,
      PlanCategory.SPORT,
      PlanCategory.DISCIPLINE,
      PlanCategory.COFFEE,
      PlanCategory.FUN,
      PlanCategory.READING,
      PlanCategory.MUSIC,
      PlanCategory.PHOTOGRAPHY,
      PlanCategory.PAINTING,
      PlanCategory.HANDCRAFT,
      PlanCategory.COOKING,
      PlanCategory.GARDENING,
      PlanCategory.YOGA,
      PlanCategory.MEDITATION,
      PlanCategory.WRITING,
      PlanCategory.PROGRAMMING,
      PlanCategory.DESIGN,
      PlanCategory.INVESTMENT
    ]
  }

  // 根据分类筛选计划
  static getPlansByCategory(category: PlanCategory): PlanItem[] {
    // 合并模拟数据和已发布的计划
    const mockPlans = DataService.getMockPlans()
    const publishedPlans = DataService.getPublishedPlans()
    const allPlans = [...mockPlans, ...publishedPlans]
    
    if (category === PlanCategory.ALL) {
      return allPlans
    }
    return allPlans.filter(plan => plan.categories && plan.categories.includes(category))
  }
  
  // 收藏列表存储
  private static favoritesList: PlanItem[] = []
  
  // 添加到收藏
  static addToFavorites(plan: PlanItem): void {
    const existingIndex = DataService.favoritesList.findIndex(item => item.id === plan.id)
    if (existingIndex === -1) {
      DataService.favoritesList.push(plan)
    }
  }
  
  // 从收藏移除
  static removeFromFavorites(planId: string): void {
    const index = DataService.favoritesList.findIndex(item => item.id === planId)
    if (index !== -1) {
      DataService.favoritesList.splice(index, 1)
    }
  }
  
  // 获取收藏列表
  static getFavoritesList(): PlanItem[] {
    return DataService.favoritesList
  }
  
  // 检查是否已收藏
  static isFavorited(planId: string): boolean {
    return DataService.favoritesList.some(item => item.id === planId)
  }
  
  // 移除收藏
  static removeFavorite(planId: string): void {
    DataService.favoritesList = DataService.favoritesList.filter(item => item.id !== planId)
  }
  
  // 用户点赞状态存储
  private static likedPlans: Set<string> = new Set()
  
  // 更新计划点赞数
  static updatePlanLikes(planId: string, likes: number): void {
    const plans = DataService.getMockPlans()
    const plan = plans.find(p => p.id === planId)
    if (plan) {
      plan.likes = likes
    }
  }
  
  // 切换点赞状态
  static toggleLike(planId: string): LikeResult {
    // 合并模拟数据和已发布的计划
    const mockPlans = DataService.getMockPlans()
    const publishedPlans = DataService.getPublishedPlans()
    const allPlans = [...mockPlans, ...publishedPlans]
    
    const plan = allPlans.find(p => p.id === planId)
    if (!plan) {
      const result: LikeResult = { isLiked: false, likes: 0 }
      return result
    }
    
    const wasLiked = DataService.likedPlans.has(planId)
    if (wasLiked) {
      DataService.likedPlans.delete(planId)
      plan.likes = Math.max(0, plan.likes - 1)
    } else {
      DataService.likedPlans.add(planId)
      plan.likes += 1
    }
    
    const result: LikeResult = { isLiked: !wasLiked, likes: plan.likes }
    return result
  }
  
  // 检查是否已点赞
  static isLiked(planId: string): boolean {
    return DataService.likedPlans.has(planId)
  }
  
  // 获取计划的当前点赞数
  static getPlanLikes(planId: string): number {
    // 合并模拟数据和已发布的计划
    const mockPlans = DataService.getMockPlans()
    const publishedPlans = DataService.getPublishedPlans()
    const allPlans = [...mockPlans, ...publishedPlans]
    
    const plan = allPlans.find(p => p.id === planId)
    return plan ? plan.likes : 0
  }
  
  // 草稿存储
  private static draftsList: PlanItem[] = []
  
  // 保存草稿（写回 JSON）
  static saveDraft(plan: PlanItem): void {
    plan.status = PlanStatus.DRAFT
    plan.id = 'draft_' + Date.now().toString()
    plan.publishDate = new Date().toISOString().split('T')[0]

    const existingIndex = DataService.draftsList.findIndex(draft => draft.title === plan.title)
    if (existingIndex !== -1) {
      DataService.draftsList[existingIndex] = plan
    } else {
      DataService.draftsList.push(plan)
    }
    DataService.writeJsonArray<PlanItem>(DataService.DRAFT_FILE, DataService.draftsList)
  }

  // 获取草稿列表
  static getDraftsList(): PlanItem[] {
    return DataService.draftsList
  }

  // 删除草稿（写回 JSON）
  static deleteDraft(draftId: string): boolean {
    const index = DataService.draftsList.findIndex(draft => draft.id === draftId)
    if (index !== -1) {
      DataService.draftsList.splice(index, 1)
      DataService.writeJsonArray<PlanItem>(DataService.DRAFT_FILE, DataService.draftsList)
      return true
    }
    return false
  }

  // 发布的计划存储
  private static publishedPlans: PlanItem[] = []

  // 发布计划（写回 JSON）
  static publishPlan(plan: PlanItem): void {
    plan.status = PlanStatus.PUBLISHED
    plan.id = 'published_' + Date.now().toString()
    plan.publishDate = new Date().toISOString().split('T')[0]

    DataService.publishedPlans.push(plan)
    DataService.writeJsonArray<PlanItem>(DataService.PUBLISHED_FILE, DataService.publishedPlans)
  }

  // 获取已发布计划列表
  static getPublishedPlans(): PlanItem[] {
    return DataService.publishedPlans
  }

  // 发布草稿（写回 JSON）
  static publishDraft(draftId: string): boolean {
    const draftIndex = DataService.draftsList.findIndex(draft => draft.id === draftId)
    if (draftIndex === -1) {
      return false
    }

    const draft = DataService.draftsList[draftIndex]
    draft.status = PlanStatus.PUBLISHED
    draft.publishDate = new Date().toISOString().split('T')[0]

    DataService.publishedPlans.push(draft)
    DataService.draftsList.splice(draftIndex, 1)

    DataService.writeJsonArray<PlanItem>(DataService.PUBLISHED_FILE, DataService.publishedPlans)
    DataService.writeJsonArray<PlanItem>(DataService.DRAFT_FILE, DataService.draftsList)
    return true
  }

  // 删除已发布的计划（写回 JSON）
  static deletePlan(planId: string): boolean {
    const index = DataService.publishedPlans.findIndex(plan => plan.id === planId)
    if (index !== -1) {
      DataService.publishedPlans.splice(index, 1)
      DataService.writeJsonArray<PlanItem>(DataService.PUBLISHED_FILE, DataService.publishedPlans)
      return true
    }
    return false
  }

  // 更新已发布的计划（写回 JSON）
  static updatePlan(updatedPlan: PlanItem): boolean {
    const index = DataService.publishedPlans.findIndex(plan => plan.id === updatedPlan.id)
    if (index !== -1) {
      DataService.publishedPlans[index] = updatedPlan
      DataService.writeJsonArray<PlanItem>(DataService.PUBLISHED_FILE, DataService.publishedPlans)
      return true
    }
    return false
  }
}
