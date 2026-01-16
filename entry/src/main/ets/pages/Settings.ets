// pages/Settings.ets
import { UserManager } from '../common/UserManager';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct Settings {
  @State notificationsEnabled: boolean = true;
  @State darkMode: boolean = false;
  @State autoSync: boolean = true;
  @State dataUsage: string = 'standard'; // 'standard' or 'save'
  @State language: string = 'zh';
  @State fontSize: number = 16;
  @State showConfirmDialog: boolean = false;
  @State dialogType: string = ''; // 'logout' or 'clearData'
  @State showResetDialog: boolean = false;

  private userManager: UserManager = UserManager.getInstance();

  aboutToAppear(): void {
    this.loadSettings();
  }

  // 加载保存的设置
  async loadSettings(): Promise<void> {
    try {
      // 这里可以从Preferences加载保存的设置
      // 暂时使用默认值
      console.info('Loading settings...');
    } catch (error) {
      console.error('Failed to load settings:', JSON.stringify(error));
    }
  }

  build() {
    Column() {
      // 返回按钮和标题
      Row() {
        Button('< 返回')
          .fontSize(16)
          .fontColor('#34C759')
          .backgroundColor('transparent')
          .onClick(() => {
            router.back();
          })

        Text('设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column() {
          // 账户设置
          Column() {
            Text('账户设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 账户信息
            Row() {
              Column() {
                Text('当前账户')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ bottom: 4 })

                Text(this.userManager.getCurrentUser()?.username || '未登录')
                  .fontSize(16)
                  .fontColor('#333333')
              }
              .layoutWeight(1)

              // 使用文本替代图片
              Text('>')
                .fontSize(16)
                .fontColor('#999999')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/UserProfile'
              });
            })
            .margin({ bottom: 12 })
          }
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })

          // 通知设置
          Column() {
            Text('通知设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 通知开关
            Row() {
              Text('启用通知')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Toggle({ type: ToggleType.Switch, isOn: this.notificationsEnabled })
                .onChange((isOn: boolean) => {
                  this.notificationsEnabled = isOn;
                  this.saveSettings();
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .margin({ bottom: 12 })

            // 每日提醒
            Row() {
              Text('每日提醒')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Toggle({ type: ToggleType.Switch, isOn: true })
                .onChange((isOn: boolean) => {
                  // 处理每日提醒设置
                  console.info('每日提醒设置：', isOn);
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
          }
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })

          // 显示设置
          Column() {
            Text('显示设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 深色模式
            Row() {
              Text('深色模式')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Toggle({ type: ToggleType.Switch, isOn: this.darkMode })
                .onChange((isOn: boolean) => {
                  this.darkMode = isOn;
                  this.saveSettings();
                  this.showRestartPrompt();
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .margin({ bottom: 12 })

            // 字体大小
            Column() {
              Row() {
                Text('字体大小')
                  .fontSize(16)
                  .fontColor('#333333')
                  .layoutWeight(1)

              Text(`${this.fontSize}px`)
                .fontSize(14)
                .fontColor('#34C759')
              }
              .margin({ bottom: 12 })

              Slider({
                value: this.fontSize,
                min: 12,
                max: 24,
                step: 1,
                style: SliderStyle.OutSet
              })
                .onChange((value: number) => {
                  this.fontSize = value;
                  this.saveSettings();
                })
                .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
          }
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })

          // 数据设置
          Column() {
            Text('数据设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 自动同步
            Row() {
              Text('自动同步')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Toggle({ type: ToggleType.Switch, isOn: this.autoSync })
                .onChange((isOn: boolean) => {
                  this.autoSync = isOn;
                  this.saveSettings();
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .margin({ bottom: 12 })

            // 数据使用模式 - 修正为使用Radio
            Column() {
              Text('数据使用模式')
                .fontSize(16)
                .fontColor('#333333')
                .margin({ bottom: 12 })

              Column() {
                // 标准模式
                Row() {
                  Text('标准模式')
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)
                    .onClick(() => {
                      this.dataUsage = 'standard';
                      this.saveSettings();
                    })

                  Radio({ group: 'dataUsage', value: 'standard' })
                    .checked(this.dataUsage === 'standard')
                    .onChange((checked: boolean) => {
                      if (checked) {
                        this.dataUsage = 'standard';
                        this.saveSettings();
                      }
                    })
                }
                .width('100%')
                .margin({ bottom: 12 })

                // 省流模式
                Row() {
                  Text('省流模式')
                    .fontSize(16)
                    .fontColor('#333333')
                    .layoutWeight(1)
                    .onClick(() => {
                      this.dataUsage = 'save';
                      this.saveSettings();
                    })

                  Radio({ group: 'dataUsage', value: 'save' })
                    .checked(this.dataUsage === 'save')
                    .onChange((checked: boolean) => {
                      if (checked) {
                        this.dataUsage = 'save';
                        this.saveSettings();
                      }
                    })
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
          }
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })

          // 应用设置
          Column() {
            Text('应用设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 语言选择
            Row() {
              Text('语言')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Text(this.language === 'zh' ? '简体中文' : 'English')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ right: 8 })

              // 使用文本替代图片
              Text('>')
                .fontSize(16)
                .fontColor('#999999')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .onClick(() => {
              this.showLanguagePicker();
            })
            .margin({ bottom: 12 })

            // 版本信息
            Row() {
              Text('版本')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Text('1.0.0')
                .fontSize(14)
                .fontColor('#666666')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
          }
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })

          // 数据管理
          Column() {
            Text('数据管理')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 清除缓存
            Row() {
              Text('清除缓存')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Text('12.5 MB')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ right: 8 })

              Button('清除')
                .fontSize(14)
                .width(60)
                .height(32)
                .backgroundColor('#F0F0F0')
                .fontColor('#333333')
                .onClick(() => {
                  this.clearCache();
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .margin({ bottom: 12 })

            // 重置设置
            Row() {
              Text('重置所有设置')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Button('重置')
                .fontSize(14)
                .width(60)
                .height(32)
                .backgroundColor('#FF9500')
                .fontColor('#FFFFFF')
                .onClick(() => {
                  this.showResetDialog = true;
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
          }
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })

          // 安全与隐私
          Column() {
            Text('安全与隐私')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
              .margin({ bottom: 16 })

            // 隐私政策
            Row() {
              Text('隐私政策')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              // 使用文本替代图片
              Text('>')
                .fontSize(16)
                .fontColor('#999999')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .onClick(() => {
              this.showPrivacyPolicy();
            })
            .margin({ bottom: 12 })

            // 用户协议
            Row() {
              Text('用户协议')
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              // 使用文本替代图片
              Text('>')
                .fontSize(16)
                .fontColor('#999999')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .onClick(() => {
              this.showUserAgreement();
            })
          }
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16 })

          // 退出登录按钮
          Button('退出登录')
            .width('90%')
            .height(50)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .backgroundColor('#FF3B30')
            .fontColor('#FFFFFF')
            .margin({ top: 32, bottom: 32 })
            .onClick(() => {
              this.dialogType = 'logout';
              this.showConfirmDialog = true;
            })
        }
      }
      .layoutWeight(1)

      // 确认对话框
      if (this.showConfirmDialog) {
        ConfirmDialog({
          showDialog: this.showConfirmDialog,
          type: this.dialogType,
          onConfirm: () => {
            this.handleConfirm();
          },
          onCancel: () => {
            this.showConfirmDialog = false;
          }
        })
      }

      // 重置设置对话框
      if (this.showResetDialog) {
        ConfirmDialog({
          showDialog: this.showResetDialog,
          type: 'reset',
          onConfirm: () => {
            this.resetSettings();
          },
          onCancel: () => {
            this.showResetDialog = false;
          }
        })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F2F2F7')
  }

  // 保存设置
  private async saveSettings(): Promise<void> {
    try {
      console.info('Settings saved');
      // 这里可以保存到Preferences
    } catch (error) {
      console.error('Failed to save settings:', JSON.stringify(error));
    }
  }

  // 清除缓存
  private async clearCache(): Promise<void> {
    try {
      // 模拟清除缓存
      promptAction.showToast({
        message: '缓存已清除',
        duration: 2000
      });
    } catch (error) {
      console.error('Failed to clear cache:', JSON.stringify(error));
    }
  }

  // 重置设置
  private async resetSettings(): Promise<void> {
    try {
      // 重置所有设置
      this.notificationsEnabled = true;
      this.darkMode = false;
      this.autoSync = true;
      this.dataUsage = 'standard';
      this.fontSize = 16;

      this.saveSettings();

      promptAction.showToast({
        message: '设置已重置',
        duration: 2000
      });

      this.showResetDialog = false;
    } catch (error) {
      console.error('Failed to reset settings:', JSON.stringify(error));
    }
  }

  // 显示重启提示
  private showRestartPrompt(): void {
    promptAction.showToast({
      message: '重启应用后生效',
      duration: 2000
    });
  }

  // 显示语言选择
  private showLanguagePicker(): void {
    // 这里可以实现语言选择器
    promptAction.showToast({
      message: '语言选择功能',
      duration: 1500
    });
  }

  // 显示隐私政策
  private showPrivacyPolicy(): void {
    // 这里可以跳转到隐私政策页面
    promptAction.showToast({
      message: '隐私政策',
      duration: 1500
    });
  }

  // 显示用户协议
  private showUserAgreement(): void {
    // 这里可以跳转到用户协议页面
    promptAction.showToast({
      message: '用户协议',
      duration: 1500
    });
  }

  // 处理确认操作
  private async handleConfirm(): Promise<void> {
    if (this.dialogType === 'logout') {
      await this.handleLogout();
    }

    this.showConfirmDialog = false;
  }

  // 处理登出
  private async handleLogout(): Promise<void> {
    try {
      await this.userManager.logout();

      router.replaceUrl({
        url: 'pages/Login',
        params: { message: '已退出登录' }
      });
    } catch (error) {
      console.error('Logout failed:', JSON.stringify(error));
    }
  }
}

// 确认对话框组件
@Component
struct ConfirmDialog {
  @Prop showDialog: boolean = false;
  @Prop type: string = ''; // 'logout', 'clearData', 'reset'
  @Prop onConfirm: () => void;
  @Prop onCancel: () => void;

  build() {
    if (this.showDialog) {
      Stack() {
        // 遮罩层
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#000000')
          .opacity(0.5)
          .onClick(() => {
            this.handleCancel();
          })

        // 对话框内容
        Column() {
          // 图标
          Column() {
            if (this.type === 'logout') {
              // 使用文本替代图标
              Text('🚪')
                .fontSize(48)
                .margin({ bottom: 16 })
            } else if (this.type === 'reset') {
              Text('⚠️')
                .fontSize(48)
                .margin({ bottom: 16 })
            } else {
              Text('❓')
                .fontSize(48)
                .margin({ bottom: 16 })
            }
          }
          .alignItems(HorizontalAlign.Center)

          // 标题
          Text(this.getDialogTitle())
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .margin({ bottom: 8 })

          // 消息
          Text(this.getDialogMessage())
            .fontSize(14)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
            .margin({ bottom: 24 })

          // 按钮
          Row() {
            Button(this.getCancelText())
              .layoutWeight(1)
              .height(48)
              .backgroundColor('#F0F0F0')
              .fontColor('#333333')
              .onClick(() => {
                this.handleCancel();
              })

            Button(this.getConfirmText())
              .layoutWeight(1)
              .height(48)
              .backgroundColor(this.getConfirmColor())
              .fontColor('#FFFFFF')
              .margin({ left: 12 })
              .onClick(() => {
                this.handleConfirm();
              })
          }
          .width('100%')
        }
        .width('80%')
        .backgroundColor('#FFFFFF')
        .borderRadius(24)
        .padding(24)
        .position({ x: '10%', y: '30%' })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
    }
  }

  // 获取对话框标题
  private getDialogTitle(): string {
    switch (this.type) {
      case 'logout': return '退出登录';
      case 'reset': return '重置设置';
      case 'clearData': return '清除数据';
      default: return '确认操作';
    }
  }

  // 获取对话框消息
  private getDialogMessage(): string {
    switch (this.type) {
      case 'logout': return '确定要退出登录吗？退出后需要重新登录。';
      case 'reset': return '确定要重置所有设置吗？此操作不可撤销。';
      case 'clearData': return '确定要清除所有数据吗？此操作不可撤销。';
      default: return '确定要执行此操作吗？';
    }
  }

  // 获取确认按钮文本
  private getConfirmText(): string {
    switch (this.type) {
      case 'logout': return '退出';
      case 'reset': return '重置';
      case 'clearData': return '清除';
      default: return '确定';
    }
  }

  // 获取取消按钮文本
  private getCancelText(): string {
    return '取消';
  }

  // 获取确认按钮颜色
  private getConfirmColor(): string {
    switch (this.type) {
      case 'logout': return '#FF3B30';
      case 'reset': return '#FF9500';
      case 'clearData': return '#FF3B30';
      default: return '#34C759';
    }
  }

  // 处理确认
  private handleConfirm(): void {
    if (this.onConfirm) {
      this.onConfirm();
    }
  }

  // 处理取消
  private handleCancel(): void {
    if (this.onCancel) {
      this.onCancel();
    }
  }
}
