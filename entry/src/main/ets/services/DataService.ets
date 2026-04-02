import { PlanItem, PlanCategory, TextCover, UserInfo } from '../common/Types'

export class DataService {
  private static instance: DataService
  private draftPlans: PlanItem[] = []
  private publishedPlans: PlanItem[] = []

  private constructor() {}

  static getInstance(): DataService {
    if (!DataService.instance) {
      DataService.instance = new DataService()
    }
    return DataService.instance
  }

  // 生成唯一ID
  private generateId(): string {
    return Date.now().toString() + Math.random().toString(36).substr(2, 9)
  }

  // 保存草稿
  saveDraft(plan: PlanItem): boolean {
    try {
      plan.id = this.generateId()
      plan.isDraft = true
      plan.publishTime = new Date().toISOString()
      this.draftPlans.push(plan)
      return true
    } catch (error) {
      console.error('保存草稿失败:', error)
      return false
    }
  }

  // 发布计划
  publishPlan(plan: PlanItem): boolean {
    try {
      plan.id = this.generateId()
      plan.isDraft = false
      plan.publishTime = new Date().toISOString()
      this.publishedPlans.push(plan)
      return true
    } catch (error) {
      console.error('发布计划失败:', error)
      return false
    }
  }

  // 获取草稿列表
  getDraftPlans(): PlanItem[] {
    return this.draftPlans
  }

  // 获取已发布计划列表
  getPublishedPlans(): PlanItem[] {
    return this.publishedPlans
  }

  // 根据分类获取已发布计划
  getPublishedPlansByCategory(category: PlanCategory): PlanItem[] {
    if (category === PlanCategory.ALL) {
      return this.publishedPlans
    }
    return this.publishedPlans.filter(plan => 
      plan.categories.includes(category)
    )
  }

  // 删除草稿
  deleteDraft(planId: string): boolean {
    try {
      const index = this.draftPlans.findIndex(plan => plan.id === planId)
      if (index !== -1) {
        this.draftPlans.splice(index, 1)
        return true
      }
      return false
    } catch (error) {
      console.error('删除草稿失败:', error)
      return false
    }
  }

  // 将草稿发布
  publishDraft(planId: string): boolean {
    try {
      const draftIndex = this.draftPlans.findIndex(plan => plan.id === planId)
      if (draftIndex !== -1) {
        const plan = this.draftPlans[draftIndex]
        plan.isDraft = false
        plan.publishTime = new Date().toISOString()
        this.publishedPlans.push(plan)
        this.draftPlans.splice(draftIndex, 1)
        return true
      }
      return false
    } catch (error) {
      console.error('发布草稿失败:', error)
      return false
    }
  }

  // 获取所有分类标签
  static getCategories(): string[] {
    return [
      '全部', '轻计划', '健身', '日常', '学习',
      '城市探险', '美食', '萌宠', '撒野',
      '旅游', '生活', '工作', '运动', '自律',
      '咖啡', '玩乐', '读书', '音乐', '摄影',
      '绘画', '手工', '烹饪', '园艺', '瑜伽',
      '冥想', '写作', '编程', '设计', '投资'
    ]
  }

  // 获取模拟数据（用于兼容现有代码）
  static getMockPlans(): PlanItem[] {
    return []
  }

  // 获取用户信息（用于兼容现有代码）
  static getUserInfo(): UserInfo {
    return {
      id: 'current_user',
      name: '当前用户',
      avatar: '',
      motto: '这家伙很懒,什么都没留下~',
      riceGrains: 1000
    }
  }

  // 获取收藏列表（用于兼容现有代码）
  static getFavoritesList(): PlanItem[] {
    return []
  }

  // 移除收藏（用于兼容现有代码）
  static removeFavorite(planId: string): void {
    // 这里可以添加移除收藏的逻辑
    console.log('移除收藏:', planId)
  }

  // 生成文字封面
  static generateTextCover(title: string): TextCover {
    const colors: TextCover[] = [
      { backgroundColor: '#FF6B6B', textColor: '#FFFFFF' },
      { backgroundColor: '#4ECDC4', textColor: '#FFFFFF' },
      { backgroundColor: '#45B7D1', textColor: '#FFFFFF' },
      { backgroundColor: '#96CEB4', textColor: '#FFFFFF' },
      { backgroundColor: '#FFEAA7', textColor: '#2D3436' },
      { backgroundColor: '#DDA0DD', textColor: '#FFFFFF' },
      { backgroundColor: '#98D8C8', textColor: '#2D3436' },
      { backgroundColor: '#F7DC6F', textColor: '#2D3436' }
    ]
    
    const hash = title.split('').reduce((acc, char) => acc + char.charCodeAt(0), 0)
    const colorIndex = hash % colors.length
    return colors[colorIndex]
  }
}