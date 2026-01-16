// pages/Login.ets
import { UserManager } from '../common/UserManager';
import { User } from '../common/bean/User';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import common from '@ohos.app.ability.common';

// 5.0.5 中无需单独导入这些枚举，直接使用内置属性
// 移除所有 @ohos.input/@ohos.ui 相关导入

@Entry
@Component
struct Login {
  @State username: string = '';
  @State password: string = '';
  @State rememberMe: boolean = false;
  @State isLoading: boolean = false;
  @State errorMessage: string = '';
  @State showRegisterDialog: boolean = false;

  // 注册表单状态
  @State registerUsername: string = '';
  @State registerPassword: string = '';
  @State registerConfirmPassword: string = '';
  @State registerEmail: string = '';
  @State registerPhone: string = '';
  @State registerErrorMessage: string = '';

  private userManager: UserManager = UserManager.getInstance();
  private context: common.Context = getContext(this) as common.Context;

  aboutToAppear() {
    // 初始化UserManager
    this.initUserManager();
    // 加载保存的用户名
    this.loadSavedUsername();
  }

  // 初始化UserManager上下文
  private async initUserManager(): Promise<void> {
    this.userManager.setContext(this.context);
    await this.userManager.init();
  }

  async loadSavedUsername(): Promise<void> {
    const savedUser: User | null = await this.userManager.loadSavedUser();
    if (savedUser) {
      this.username = savedUser.username;
      this.rememberMe = savedUser.isRemember;
    }
  }

  build() {
    Stack() {
      // 主内容区
      Column() {
        // 顶部装饰
        Column() {
          Text('demo')
            .fontSize(32)
            .fontWeight(FontWeight.Bold) // 5.0.5 中 FontWeight 是内置枚举
            .fontColor('#34C759')

          Text('目标管理应用')
            .fontSize(16)
            .fontColor('#666666')
            .margin({ top: 8 })
        }
        .margin({ top: 80, bottom: 60 })
        .alignItems(HorizontalAlign.Center) // 5.0.5 中 HorizontalAlign 是内置枚举

        // 登录表单
        Column() {
          // 用户名输入
          Column() {
            Text('用户名')
              .fontSize(14)
              .fontColor('#333333')
              .margin({ bottom: 8 })

            TextInput({ placeholder: '请输入用户名', text: this.username })
              .width('100%')
              .height(50)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .fontSize(16)
              .onChange((value: string) => {
                this.username = value;
                this.clearError();
              })
          }
          .margin({ bottom: 24 })

          // 密码输入
          Column() {
            Text('密码')
              .fontSize(14)
              .fontColor('#333333')
              .margin({ bottom: 8 })

            TextInput({ placeholder: '请输入密码', text: this.password })
              .width('100%')
              .height(50)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .fontSize(16)
              .type(InputType.Password) // 5.0.5 中 InputType 是内置枚举
              .onChange((value: string) => {
                this.password = value;
                this.clearError();
              })
          }
          .margin({ bottom: 20 })

          // 记住我和忘记密码（修复：Checkbox使用select属性）
          Row() {
            // 记住我
            Row() {
              Checkbox()
                .select(this.rememberMe) // 5.0.5 正确属性
                .selectedColor('#34C759')
                .onChange((selected: boolean) => {
                  this.rememberMe = selected;
                })
              Text('记住我')
                .fontSize(14)
                .margin({ left: 8 })
            }
            .onClick(() => {
              this.rememberMe = !this.rememberMe;
            })

            // 忘记密码
            Text('忘记密码？')
              .fontSize(14)
              .fontColor('#34C759')
              .onClick(() => {
                this.showForgotPassword();
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ bottom: 32 })

          // 错误提示
          if (this.errorMessage) {
            Text(this.errorMessage)
              .fontSize(14)
              .fontColor('#FF3B30')
              .margin({ bottom: 16 })
              .width('100%')
              .textAlign(TextAlign.Center)
          }

          // 登录按钮
          Button('登录', { type: ButtonType.Capsule }) // 5.0.5 中 ButtonType 是内置枚举
            .width('100%')
            .height(50)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .backgroundColor(this.isLoading ? '#CCCCCC' : '#34C759')
            .enabled(!this.isLoading && this.username.trim() !== '' && this.password.trim() !== '')
            .shadow({ radius: 14, color: '#14000000', offsetX: 0, offsetY: 4 })
            .onClick(() => {
              this.handleLogin();
            })
            .margin({ bottom: 20 })

          // 注册按钮
          Button('注册账号', { type: ButtonType.Normal })
            .width('100%')
            .height(50)
            .fontSize(18)
            .fontColor('#34C759')
            .backgroundColor('transparent')
            .borderColor('#34C759')
            .borderWidth(1)
            .enabled(!this.isLoading)
            .onClick(() => {
              this.showRegisterDialog = true;
            })
        }
        .width('80%')
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({ radius: 20, color: '#000000', offsetX: 0, offsetY: 2 })

        // 底部信息
        Column() {
          Text('演示账号: demo / 123456')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ bottom: 8 })

          Text('或任意用户名密码')
            .fontSize(12)
            .fontColor('#999999')
        }
        .margin({ top: 40 })
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F2F2F7')
      .padding(20)
      .justifyContent(FlexAlign.Start)

          // 全局加载指示器（修复：避免覆盖对话框）
          if (this.isLoading && !this.showRegisterDialog) {
        Stack() {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#000000')
            .opacity(0.3)

          Progress({ value: 0, total: 100, type: ProgressType.Ring }) // 5.0.5 内置枚举
            .width(50)
            .height(50)
            .color('#34C759')
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
      }

      // 注册对话框
      if (this.showRegisterDialog) {
        Stack() {
          // 遮罩层（5.0.5 阻止冒泡：去掉stopPropagation，改用遮罩仅点击空白处关闭）
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#000000')
            .opacity(0.5)
            .onClick(() => {
              this.showRegisterDialog = false;
              this.resetRegisterForm();
            })

          // 对话框内容（5.0.5 无需stopPropagation，因为点击内容不会触发遮罩的onClick）
          Column() {
            // 标题
            Text('注册账号')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .margin({ top: 24, bottom: 24 })
              .width('100%')
              .textAlign(TextAlign.Center)

            // 用户名
            TextInput({ placeholder: '用户名（必填）', text: this.registerUsername })
              .width('100%')
              .height(48)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .margin({ bottom: 16 })
              .onChange((value: string) => {
                this.registerUsername = value;
                this.registerErrorMessage = '';
              })

            // 密码
            TextInput({ placeholder: '密码（至少6位）', text: this.registerPassword })
              .width('100%')
              .height(48)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .margin({ bottom: 16 })
              .type(InputType.Password)
              .onChange((value: string) => {
                this.registerPassword = value;
                this.registerErrorMessage = '';
              })

            // 确认密码
            TextInput({ placeholder: '确认密码', text: this.registerConfirmPassword })
              .width('100%')
              .height(48)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .margin({ bottom: 16 })
              .type(InputType.Password)
              .onChange((value: string) => {
                this.registerConfirmPassword = value;
                this.registerErrorMessage = '';
              })

            // 邮箱
            TextInput({ placeholder: '邮箱（必填）', text: this.registerEmail })
              .width('100%')
              .height(48)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .margin({ bottom: 16 })
              .onChange((value: string) => {
                this.registerEmail = value;
                this.registerErrorMessage = '';
              })

            // 手机号
            TextInput({ placeholder: '手机号（可选）', text: this.registerPhone })
              .width('100%')
              .height(48)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(12)
              .margin({ bottom: 24 })
              .onChange((value: string) => {
                this.registerPhone = value;
                this.registerErrorMessage = '';
              })

            // 错误提示
            if (this.registerErrorMessage) {
              Text(this.registerErrorMessage)
                .fontSize(14)
                .fontColor('#FF3B30')
                .margin({ bottom: 16 })
                .width('100%')
                .textAlign(TextAlign.Center)
            }

            // 按钮
            Row() {
              Button('取消')
                .layoutWeight(1)
                .height(48)
                .backgroundColor('#F0F0F0')
                .fontColor('#333333')
                .onClick(() => {
                  this.showRegisterDialog = false;
                  this.resetRegisterForm();
                })

              Button('注册')
                .layoutWeight(1)
                .height(48)
                .backgroundColor('#34C759')
                .margin({ left: 12 })
                .enabled(!this.isLoading)
                .onClick(() => {
                  this.handleRegister();
                })
            }
            .width('100%')
            .padding({ bottom: 24 })
          }
          .width('90%')
          .backgroundColor('#FFFFFF')
          .borderRadius(24)
          .padding({ left: 24, right: 24 })
          .position({ x: '5%', y: '20%' })

            // 注册加载指示器（修复：Stack 不支持justifyContent，嵌套Column实现居中）
            if (this.isLoading && this.showRegisterDialog) {
            Stack() {
              Column() { // 嵌套Column实现居中
                Progress({ value: 0, total: 100, type: ProgressType.Ring })
                  .width(40)
                  .height(40)
                  .color('#34C759')
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
            }
            .width('100%')
            .height('100%')
            .backgroundColor('transparent')
          }
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
      }
    }
    .width('100%')
    .height('100%')
  }

  // 处理登录
  private async handleLogin(): Promise<void> {
    if (!this.username.trim() || !this.password.trim()) {
      this.errorMessage = '请输入用户名和密码';
      return;
    }

    this.isLoading = true;
    this.errorMessage = '';

    try {
      const user: User | null = await this.userManager.login(this.username, this.password, this.rememberMe);

      if (user) {
        console.info('Login successful, navigating to home...');
        promptAction.showToast({ message: '登录成功！', duration: 1500 });

        // 延迟跳转，确保数据保存完成
        setTimeout(() => {
          router.replaceUrl({
            url: 'pages/Index'
          });
        }, 500);
      } else {
        this.errorMessage = '登录失败，请检查用户名和密码';
      }
    } catch (error) {
      const err: Error = error as Error;
      this.errorMessage = '登录失败：' + err.message;
      console.error('Login error:', err.message);
    } finally {
      this.isLoading = false;
    }
  }

  // 处理注册
  private handleRegister(): void {
    // 验证输入
    if (!this.registerUsername.trim()) {
      this.registerErrorMessage = '请输入用户名';
      return;
    }

    if (!this.registerPassword.trim()) {
      this.registerErrorMessage = '请输入密码';
      return;
    }

    if (this.registerPassword.length < 6) {
      this.registerErrorMessage = '密码长度至少6位';
      return;
    }

    if (this.registerPassword !== this.registerConfirmPassword) {
      this.registerErrorMessage = '两次输入的密码不一致';
      return;
    }

    if (!this.registerEmail.trim()) {
      this.registerErrorMessage = '请输入邮箱';
      return;
    }

    // 简单的邮箱格式验证
    const emailReg = /^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    if (!emailReg.test(this.registerEmail)) {
      this.registerErrorMessage = '请输入有效的邮箱地址';
      return;
    }

    // 手机号格式验证（可选）
    if (this.registerPhone.trim() && !/^1[3-9]\d{9}$/.test(this.registerPhone)) {
      this.registerErrorMessage = '请输入有效的手机号';
      return;
    }

    // 执行注册
    this.performRegister();
  }

  // 执行注册请求
  private async performRegister(): Promise<void> {
    this.isLoading = true;

    try {
      const success: boolean = await this.userManager.register(
        this.registerUsername,
        this.registerPassword,
        this.registerEmail,
        this.registerPhone
      );

      if (success) {
        // 注册成功，自动填充登录表单
        this.username = this.registerUsername;
        this.password = this.registerPassword;
        this.errorMessage = '注册成功！请登录';
        this.showRegisterDialog = false;

        promptAction.showToast({
          message: '注册成功！',
          duration: 2000
        });
      } else {
        this.registerErrorMessage = '注册失败，请稍后重试';
      }
    } catch (error) {
      const err: Error = error as Error;
      this.registerErrorMessage = '注册失败：' + err.message;
      console.error('Register error:', err.message);
    } finally {
      this.isLoading = false;
    }
  }

  // 显示忘记密码
  private showForgotPassword(): void {
    promptAction.showToast({
      message: '请联系管理员重置密码',
      duration: 2000
    });
  }

  // 清除登录错误信息
  private clearError(): void {
    if (this.errorMessage) {
      this.errorMessage = '';
    }
  }

  // 重置注册表单
  private resetRegisterForm(): void {
    this.registerUsername = '';
    this.registerPassword = '';
    this.registerConfirmPassword = '';
    this.registerEmail = '';
    this.registerPhone = '';
    this.registerErrorMessage = '';
  }
}
