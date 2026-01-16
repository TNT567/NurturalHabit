// pages/Profile.ets
import { UserManager } from '../common/UserManager';
import { User } from '../common/bean/User';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import common from '@ohos.app.ability.common';

// 1. 定义显式接口：替代匿名对象（解决 untyped-obj-literals 错误）
interface MenuItem {
  title: string;
  onClick: () => void;
  isDanger: boolean;
}

@Entry
@Component
struct Profile {
  @State currentUser: User | null = null;
  @State isLoading: boolean = false;

  // 2. 数组指定显式类型（解决 noninferrable-arr-literals 错误）
  private menuItems: Array<MenuItem> = [
    { title: '🎯 我的目标', onClick: () => this.goToIndex(), isDanger: false },
    { title: '❓ 帮助中心', onClick: () => this.showHelp(), isDanger: false },
    { title: 'ℹ️ 关于应用', onClick: () => this.showAbout(), isDanger: false },
    { title: '🚪 退出登录', onClick: () => this.logout(), isDanger: true }
  ];

  private userManager: UserManager = UserManager.getInstance();
  private context: common.Context = getContext(this) as common.Context;

  aboutToAppear(): void {
    // 初始化UserManager
    this.initUserManager();
    // 校验登录状态
    this.checkLoginStatus();
    // 获取当前用户信息
    this.currentUser = this.userManager.getCurrentUser();
  }

  // 初始化UserManager
  private async initUserManager(): Promise<void> {
    this.userManager.setContext(this.context);
    await this.userManager.init();
  }

  build() {
    Column() {
      // 顶部用户信息栏
      Column() {
        Row() {
          // 用户头像
          Column() {
            Text(this.currentUser?.avatar || '👤')
              .fontSize(40)
          }
          .width(80)
          .height(80)
          .backgroundColor('#E6F2FF')
          .borderRadius(40)
          .justifyContent(FlexAlign.Center) // 5.0.5 内置枚举，无需导入
          .margin({ right: 16 })

          // 用户信息
          Column() {
            Text(this.currentUser?.getDisplayName() || '未登录')
              .fontSize(20)
              .fontWeight(FontWeight.Bold) // 5.0.5 内置枚举，无需导入
              .fontColor('#333333')
            Text(`邮箱: ${this.currentUser?.email || '未绑定'}`)
              .fontSize(14)
              .fontColor('#666666')
              .margin({ top: 4 })
            Text(`最后登录: ${this.formatTime(this.currentUser?.lastLoginTime || 0)}`)
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 2 })
          }
          .layoutWeight(1)

          // 编辑资料按钮
          Button('✏️')
            .fontSize(16)
            .width(40)
            .height(40)
            .backgroundColor('#E6F2FF')
            .borderRadius(20)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/UserProfile',
                params: { user: this.currentUser }
              });
            })
        }
        .padding(16)
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({ radius: 8, color: '#0F000000', offsetX: 0, offsetY: 2 })
      .margin({ top: 16, left: 16, right: 16, bottom: 12 })

      // 功能菜单（修复：ForEach 中 item 指定显式类型，解决 any 错误）
      Column() {
        ForEach(
          this.menuItems,
          (item: MenuItem, index: number) => { // 3. 显式指定 item 类型（解决 no-any-unknown 错误）
            this.buildMenuItem(item.title, item.onClick, item.isDanger, index === this.menuItems.length - 1);
          },
          (item: MenuItem) => item.title // 唯一标识也指定类型
        )
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({ radius: 6, color: '#0F000000', offsetX: 0, offsetY: 1 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F2F2F7')
    .padding(16)
  }

  // 构建菜单选项（修复：borderBottom属性）
  @Builder
  private buildMenuItem(title: string, onClick: () => void, isDanger = false, isLast = false): void {
    Row() {
      Text(title)
        .fontSize(16)
        .fontColor(isDanger ? '#FF3B30' : '#333333')
        .layoutWeight(1)

      Text('>')
        .fontSize(16)
        .fontColor('#E5E5EA')
    }
    .width('100%')
    .padding(16)
    // 修复：使用border属性替代borderBottom，最后一项无边框
    .border({
      width: { bottom: isLast ? 0 : 1 },
      color: { bottom: '#F7F8FA' }
    })
    .onClick(onClick)
  }

  // 菜单点击事件处理
  private goToIndex(): void {
    router.pushUrl({ url: 'pages/Index' });
  }

  private showHelp(): void {
    promptAction.showToast({ message: '帮助中心功能暂未开放', duration: 1500 });
  }

  private showAbout(): void {
    promptAction.showToast({ message: '目标进度记录工具 v1.0.0', duration: 1500 });
  }

  // 格式化时间戳
  private formatTime(timestamp: number): string {
    if (!timestamp) return '未知';
    const date = new Date(timestamp);
    return `${date.getFullYear()}-${this.padZero(date.getMonth() + 1)}-${this.padZero(date.getDate())} ${this.padZero(date.getHours())}:${this.padZero(date.getMinutes())}`;
  }

  // 补零
  private padZero(num: number): string {
    return num < 10 ? `0${num}` : num.toString();
  }

  // 校验登录状态
  private checkLoginStatus(): void {
    const isLoggedIn = this.userManager.isLoggedIn();
    if (!isLoggedIn) {
      router.replaceUrl({ url: 'pages/Login' });
    }
  }

  // 退出登录
  private async logout(): Promise<void> {
    this.isLoading = true;
    try {
      await this.userManager.logout();
      promptAction.showToast({ message: '退出登录成功！', duration: 2000 });

      setTimeout(() => {
        router.replaceUrl({ url: 'pages/Login' });
      }, 1000);
    } catch (error) {
      const err: Error = error as Error;
      console.error('Logout error:', err.message);
      promptAction.showToast({ message: '退出登录失败，请重试', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }
}
