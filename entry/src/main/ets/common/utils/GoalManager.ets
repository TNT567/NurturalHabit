import { Goal } from '../bean/Goal';
import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { EventBus, EventNames, GoalUpdatedEvent } from './EventBus'; // 导入显式接口

export interface StoredGoal {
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

export class GoalManager {
  private static instance: GoalManager;
  private pref: preferences.Preferences | null = null;
  private goalsKey = 'user_goals';
  private eventBus: EventBus = EventBus.getInstance();

  private constructor() {}

  static getInstance(): GoalManager {
    if (!GoalManager.instance) {
      GoalManager.instance = new GoalManager();
    }
    return GoalManager.instance;
  }

  async initPreferences(context: common.Context): Promise<boolean> {
    try {
      const prefInstance: preferences.Preferences = await preferences.getPreferences(context, 'goal_storage');
      this.pref = prefInstance;
      return true;
    } catch (e) {
      console.error('GoalManager init error:', e);
      this.pref = null;
      return false;
    }
  }

  async saveGoals(goals: Array<Goal>): Promise<boolean> {
    if (!this.pref) return false;
    try {
      const storedGoals: Array<StoredGoal> = [];
      for (let i = 0; i < goals.length; i++) {
        const goal: Goal = goals[i];
        const goalItem: StoredGoal = {
          id: goal.id,
          title: goal.title,
          description: goal.description,
          icon: goal.icon,
          color: goal.color,
          targetDays: goal.targetDays,
          currentDays: goal.currentDays,
          createdTime: goal.createdTime,
          isActive: goal.isActive
        };
        storedGoals.push(goalItem);
      }
      const goalsStr: string = JSON.stringify(storedGoals);
      await this.pref.put(this.goalsKey, goalsStr);
      await this.pref.flush();
      return true;
    } catch (e) {
      console.error('Save goals error:', e);
      return false;
    }
  }

  async loadGoals(): Promise<Array<Goal>> {
    if (!this.pref) return [];
    try {
      const rawValue: preferences.ValueType = await this.pref.get(this.goalsKey, '[]');
      const goalsStr: string = typeof rawValue === 'string' ? rawValue : '[]';
      const rawGoals: Array<StoredGoal> = JSON.parse(goalsStr) as Array<StoredGoal>;
      const goals: Array<Goal> = [];
      for (let i = 0; i < rawGoals.length; i++) {
        const raw: StoredGoal = rawGoals[i];
        const goal: Goal = new Goal();
        goal.id = raw.id;
        goal.title = raw.title;
        goal.description = raw.description;
        goal.icon = raw.icon;
        goal.color = raw.color;
        goal.targetDays = raw.targetDays;
        goal.currentDays = raw.currentDays;
        goal.createdTime = raw.createdTime;
        goal.isActive = raw.isActive;
        goals.push(goal);
      }
      return goals;
    } catch (e) {
      console.error('Load goals error:', e);
      return [];
    }
  }

  async updateGoal(updatedGoal: Goal): Promise<boolean> {
    if (!this.pref) return false;
    try {
      const allGoals = await this.loadGoals();
      const updatedGoals = allGoals.map(goal => {
        if (goal.id === updatedGoal.id) {
          return updatedGoal;
        }
        return goal;
      });
      const result = await this.saveGoals(updatedGoals);

      const eventData: GoalUpdatedEvent = {
        goalId: updatedGoal.id,
        currentDays: updatedGoal.currentDays
      };
      this.eventBus.emit(EventNames.GOAL_UPDATED, eventData);

      console.log(`更新目标${updatedGoal.id}成功：${result}，新天数：${updatedGoal.currentDays}`);
      return result;
    } catch (e) {
      console.error('Update goal error:', e);
      return false;
    }
  }

  async getGoalById(goalId: number): Promise<Goal | null> {
    const goals: Array<Goal> = await this.loadGoals();
    for (let i = 0; i < goals.length; i++) {
      const goal: Goal = goals[i];
      if (goal.id === goalId) {
        return goal;
      }
    }
    return null;
  }
}
