// DatabaseManager.ets - 使用具体类型
// 注意：根据实际路径调整导入
import { Goal } from '../../common/bean/Goal';

// 创建数据库专用的Goal接口
interface GoalRecord {
  id: number;
  title: string;
  description: string;
  icon: string;
  color: string;
  targetDays: number;
  currentDays: number;
  createdTime: string;
  isActive: boolean;
}

export class DatabaseManager {
  private static instance: DatabaseManager;

  public static getInstance(): DatabaseManager {
    if (!DatabaseManager.instance) {
      DatabaseManager.instance = new DatabaseManager();
    }
    return DatabaseManager.instance;
  }

  async init(): Promise<void> {
    console.info('Database initialized');
  }

  async getGoals(): Promise<Array<Goal>> {
    // 模拟数据 - 返回具体的Goal对象数组
    const mockGoalRecords: GoalRecord[] = [
      {
        id: 1,
        title: '每日阅读',
        description: '每天阅读30分钟',
        icon: '📚',
        color: '#34C759',
        targetDays: 30,
        currentDays: 15,
        createdTime: '2024-01-01',
        isActive: true
      },
      {
        id: 2,
        title: '坚持运动',
        description: '每周运动3次',
        icon: '🏃',
        color: '#34C759',
        targetDays: 90,
        currentDays: 20,
        createdTime: '2024-01-15',
        isActive: true
      }
    ];

    // 将数据库记录转换为Goal对象 - 明确指定返回类型
    const goals: Array<Goal> = mockGoalRecords.map((record: GoalRecord): Goal => {
      const goal = new Goal(record.title, record.description);
      goal.id = record.id;
      goal.icon = record.icon;
      goal.color = record.color;
      goal.targetDays = record.targetDays;
      goal.currentDays = record.currentDays;
      goal.createdTime = record.createdTime;
      goal.isActive = record.isActive;
      return goal;
    });

    return goals;
  }

  async addGoal(goal: Goal): Promise<number> {
    console.info('Goal added:', JSON.stringify(goal));

    // 在实际应用中，这里会将Goal对象转换为数据库记录
    const goalRecord: GoalRecord = {
      id: goal.id || Date.now(),
      title: goal.title,
      description: goal.description || '',
      icon: goal.icon || '🎯',
      color: goal.color || '#34C759',
      targetDays: goal.targetDays || 30,
      currentDays: goal.currentDays || 0,
      createdTime: goal.createdTime || new Date().toISOString().split('T')[0],
      isActive: goal.isActive !== false
    };

    // 模拟数据库插入并返回ID
    return goalRecord.id;
  }

  // 添加其他方法时也使用具体类型
  async updateGoal(goal: Goal): Promise<boolean> {
    console.info('Goal updated:', JSON.stringify(goal));
    return true;
  }

  async deleteGoal(id: number): Promise<boolean> {
    console.info('Goal deleted:', id);
    return true;
  }

  async getGoalById(id: number): Promise<Goal | null> {
    const goals: Array<Goal> = await this.getGoals();
    const foundGoal: Goal | undefined = goals.find((goal: Goal): boolean => goal.id === id);
    return foundGoal || null;
  }

  async incrementGoalDays(id: number): Promise<boolean> {
    console.info('Increment days for goal:', id);
    return true;
  }
}
