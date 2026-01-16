// 定义事件类型接口（消除arkts-no-untyped-obj-literals）
export interface GoalUpdatedEvent {
  goalId: number;
  currentDays: number;
}

// 事件名称常量（显式类型）
export enum EventNames {
  GOAL_UPDATED = 'goal_updated'
}

// 单一事件回调类型
type GoalUpdatedCallback = (data: GoalUpdatedEvent) => void;

export class EventBus {
  private static instance: EventBus;
  private events: Map<EventNames, Array<GoalUpdatedCallback>> = new Map();

  private constructor() {}

  static getInstance(): EventBus {
    if (!EventBus.instance) {
      EventBus.instance = new EventBus();
    }
    return EventBus.instance;
  }

  on(eventName: EventNames, callback: GoalUpdatedCallback): void {
    if (!this.events.has(eventName)) {
      this.events.set(eventName, []);
    }
    this.events.get(eventName)?.push(callback);
  }

  off(eventName: EventNames, callback?: GoalUpdatedCallback): void {
    if (!this.events.has(eventName)) return;

    if (callback) {
      const callbacks = this.events.get(eventName)?.filter(cb => cb !== callback);
      this.events.set(eventName, callbacks || []);
    } else {
      this.events.delete(eventName);
    }
  }

  emit(eventName: EventNames, data: GoalUpdatedEvent): void {
    this.events.get(eventName)?.forEach(callback => {
      try {
        callback(data);
      } catch (e) {
        console.error(`EventBus执行回调失败:`, e);
      }
    });
  }
}
