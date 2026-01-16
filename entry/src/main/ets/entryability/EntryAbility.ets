// EntryAbility.ets - 简化版本（推荐）
import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import Want from '@ohos.app.ability.Want';
import { BusinessError } from '@ohos.base';
import { NotificationManager } from '../common/NotificationManager';
import { AbilityConstant } from '@kit.AbilityKit';

export default class EntryAbility extends UIAbility {
  // UIAbility生命周期方法
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    console.info('EntryAbility onCreate');
  }

  onDestroy(): void {
    console.info('EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    console.info('EntryAbility onWindowStageCreate');

    // 加载页面内容
    windowStage.loadContent('pages/Index', (err: BusinessError) => {
      if (err.code) {
        console.error('Failed to load the content. Cause: ' + JSON.stringify(err));
        return;
      }
      console.info('Succeeded in loading the content.');

      // 延迟初始化其他模块
      setTimeout(() => {
        this.initModules();
      }, 1000);
    });
  }

  onWindowStageDestroy(): void {
    console.info('EntryAbility onWindowStageDestroy');
  }

  onForeground(): void {
    console.info('EntryAbility onForeground');
  }

  onBackground(): void {
    console.info('EntryAbility onBackground');
  }

  // 初始化所有模块
  private async initModules(): Promise<void> {
    try {
      await this.initNotification();
      await this.initDatabase();
      await this.initOtherServices();
    } catch (error) {
      console.error('Failed to init modules:', JSON.stringify(error));
    }
  }

  // 初始化通知
  private async initNotification(): Promise<void> {
    try {
      const notificationManager = NotificationManager.getInstance();
      console.info('Notification manager initialized');

      // 发送欢迎通知
      await notificationManager.sendTestNotification();

    } catch (error) {
      console.error('Failed to init notification:', JSON.stringify(error));
    }
  }

  // 初始化数据库
  private async initDatabase(): Promise<void> {
    try {
      console.info('Database initialized');
    } catch (error) {
      console.error('Failed to init database:', JSON.stringify(error));
    }
  }

  // 初始化其他服务
  private async initOtherServices(): Promise<void> {
    try {
      console.info('Other services initialized');
    } catch (error) {
      console.error('Failed to init other services:', JSON.stringify(error));
    }
  }

  // 可选：处理应用跳转
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    console.info('EntryAbility onNewWant');
    if (want.parameters) {
      console.info('Received parameters:', JSON.stringify(want.parameters));
    }
  }
}