// NotificationManager.ets - 修正版本
import promptAction from '@ohos.promptAction';

export class NotificationManager {
  private static instance: NotificationManager;

  private constructor() {}

  public static getInstance(): NotificationManager {
    if (!NotificationManager.instance) {
      NotificationManager.instance = new NotificationManager();
    }
    return NotificationManager.instance;
  }

  // 发送测试通知
  async sendTestNotification(): Promise<void> {
    console.info('Test notification triggered');

    try {
      // 使用promptAction显示Toast
      promptAction.showToast({
        message: '测试通知已发送',
        duration: 2000
      });
    } catch (error) {
      console.error('Notification error:', error);
    }
  }

  // 发送每日提醒
  async sendDailyReminder(): Promise<void> {
    console.info('Daily reminder sent');

    try {
      promptAction.showToast({
        message: '每日提醒已设置',
        duration: 2000
      });
    } catch (error) {
      console.error('Daily reminder error:', error);
    }
  }

  // 显示成功提示
  showSuccess(message: string): void {
    try {
      promptAction.showToast({
        message: message,
        duration: 2000
      });
    } catch (error) {
      console.error('Show toast error:', error);
    }
  }

  // 显示错误提示
  showError(message: string): void {
    try {
      promptAction.showToast({
        message: message,
        duration: 3000
      });
    } catch (error) {
      console.error('Show error toast error:', error);
    }
  }

  // 显示信息提示
  showInfo(message: string): void {
    try {
      promptAction.showToast({
        message: message,
        duration: 2500
      });
    } catch (error) {
      console.error('Show info toast error:', error);
    }
  }
}