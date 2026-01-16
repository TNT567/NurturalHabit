// common/CategoryManager.ets
export class Category {
  id: string = '';
  name: string = '';
  icon: string = '';
  color: string = '';

  constructor(id: string, name: string, icon: string, color: string) {
    this.id = id;
    this.name = name;
    this.icon = icon;
    this.color = color;
  }
}

export class CategoryManager {
  private static instance: CategoryManager;
  private categories: Category[] = [];
  private defaultCategoryId: string = 'general';

  private constructor() {
    this.initDefaultCategories();
  }

  public static getInstance(): CategoryManager {
    if (!CategoryManager.instance) {
      CategoryManager.instance = new CategoryManager();
    }
    return CategoryManager.instance;
  }

  // 初始化默认分类
  private initDefaultCategories(): void {
    this.categories = [
      new Category('general', '常规', '📝', '#34C759'),
      new Category('travel', '旅行', '✈️', '#FF9500'),
      new Category('education', '教育', '📚', '#34C759'),
      new Category('electronics', '电子设备', '📱', '#5856D6'),
      new Category('car', '汽车', '🚗', '#FF3B30'),
      new Category('house', '房产', '🏠', '#AF52DE'),
      new Category('health', '健康', '❤️', '#FF2D55'),
      new Category('investment', '投资', '📈', '#32D74B'),
      new Category('wedding', '婚礼', '💍', '#FFD60A'),
      new Category('others', '其他', '⭐️', '#8E8E93')
    ];
  }

  // 获取所有分类
  getCategories(): Category[] {
    return [...this.categories];
  }

  // 根据ID获取分类
  getCategoryById(id: string): Category | undefined {
    return this.categories.find(category => category.id === id);
  }

  // 获取默认分类
  getDefaultCategory(): Category {
    return this.getCategoryById(this.defaultCategoryId) || this.categories[0];
  }

  // 添加自定义分类
  addCustomCategory(name: string, icon: string = '⭐️', color: string = '#8E8E93'): boolean {
    try {
      const id = 'custom_' + Date.now();
      const newCategory = new Category(id, name, icon, color);
      this.categories.push(newCategory);
      return true;
    } catch (error) {
      console.error('添加分类失败:', JSON.stringify(error));
      return false;
    }
  }

  // 获取图标列表（用于选择）
  getIconList(): string[] {
    return [
      '📝', '💰', '🎯', '⭐️', '❤️', '🚀', '🏆', '🎁',
      '✈️', '🏠', '🚗', '📱', '💻', '⌚️', '📷', '🎧',
      '📚', '🎓', '🎨', '🎵', '⚽️', '🎮', '🍽', '🛍',
      '💊', '🌴', '🏖', '⛰', '🎪', '🎭', '📊', '💡'
    ];
  }

  // 获取颜色列表（用于选择）
  getColorList(): string[] {
    return [
      '#34C759', '#32D74B', '#FF9500', '#FF3B30',
      '#5856D6', '#AF52DE', '#FF2D55', '#FFD60A',
      '#32D74B', '#64D2FF', '#5AC8FA', '#0A84FF',
      '#5E5CE6', '#BF5AF2', '#FF375F', '#FF9F0A',
      '#30B0C7', '#40C8E0', '#48D0B0', '#6EDA80'
    ];
  }
}
