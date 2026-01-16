// pages/UserProfile.ets
import { UserManager } from '../common/UserManager';
import { User } from '../common/bean/User';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct UserProfile {
  @State currentUser: User | null = null;
  @State isLoading: boolean = false;
  @State isEditing: boolean = false;

  @State editUsername: string = '';
  @State editEmail: string = '';
  @State editPhone: string = '';
  @State editAvatar: string = '';

  private userManager: UserManager = UserManager.getInstance();
  private context: common.Context = getContext(this) as common.Context;

  aboutToAppear(): void {
    // 初始化UserManager
    this.initUserManager();

    const params = router.getParams() as Record<string, Object>;
    if (params && params['user']) {
      // 使用类型断言访问user属性
      this.currentUser = params['user'] as User;
      this.loadUserData();
    } else {
      // 从UserManager获取当前用户
      this.currentUser = this.userManager.getCurrentUser();
      if (!this.currentUser) {
        router.replaceUrl({ url: 'pages/Login' }); // 未登录跳转登录页
      } else {
        this.loadUserData();
      }
    }
  }

  // 初始化UserManager上下文
  private async initUserManager(): Promise<void> {
    this.userManager.setContext(this.context);
    await this.userManager.init();
  }

  loadUserData(): void {
    if (this.currentUser) {
      this.editUsername = this.currentUser.username;
      this.editEmail = this.currentUser.email;
      this.editPhone = this.currentUser.phone;
      this.editAvatar = this.currentUser.avatar;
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

        Text('个人信息')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        if (!this.isEditing) {
          Button('编辑')
            .fontSize(16)
            .fontColor('#34C759')
            .backgroundColor('transparent')
            .onClick(() => {
              this.isEditing = true;
            })
        } else {
          Button('取消')
            .fontSize(16)
            .fontColor('#666666')
            .backgroundColor('transparent')
            .onClick(() => {
              this.cancelEdit();
            })
        }
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column() {
          // 头像区域
          Column() {
            Text(this.editAvatar)
              .fontSize(60)
              .margin({ bottom: 16 })

            if (this.isEditing) {
              Button('更换头像')
                .fontSize(14)
                .width(100)
                .height(36)
                .backgroundColor('#F0F0F0')
                .onClick(() => {
                  this.changeAvatar();
                })
            }
          }
          .width('100%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 20, left: 16, right: 16 })
          .alignItems(HorizontalAlign.Center)

          // 用户信息表单
          Column() {
            // 用户名
            Column() {
              Text('用户名')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })

              if (this.isEditing) {
                TextInput({ text: this.editUsername })
                  .width('100%')
                  .height(48)
                  .backgroundColor('#F7F8FA')
                  .borderRadius(8)
                  .padding(12)
                  .onChange((value: string) => {
                    this.editUsername = value;
                  })
              } else {
                Text(this.currentUser?.username || '')
                  .fontSize(16)
                  .fontColor('#333333')
                  .padding(12)
              }
            }
            .margin({ bottom: 20 })

            // 邮箱
            Column() {
              Text('邮箱')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })

              if (this.isEditing) {
                TextInput({ text: this.editEmail })
                  .width('100%')
                  .height(48)
                  .backgroundColor('#F7F8FA')
                  .borderRadius(8)
                  .padding(12)
                  .onChange((value: string) => {
                    this.editEmail = value;
                  })
              } else {
                Text(this.currentUser?.email || '')
                  .fontSize(16)
                  .fontColor('#333333')
                  .padding(12)
              }
            }
            .margin({ bottom: 20 })

            // 手机号
            Column() {
              Text('手机号')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })

              if (this.isEditing) {
                TextInput({ text: this.editPhone })
                  .width('100%')
                  .height(48)
                  .backgroundColor('#F7F8FA')
                  .borderRadius(8)
                  .padding(12)
                  .onChange((value: string) => {
                    this.editPhone = value;
                  })
              } else {
                Text(this.currentUser?.phone || '未设置')
                  .fontSize(16)
                  .fontColor(this.currentUser?.phone ? '#333333' : '#999999')
                  .padding(12)
              }
            }
            .margin({ bottom: 20 })

            // 注册时间
            Column() {
              Text('注册时间')
                .fontSize(14)
                .fontColor('#666666')
                .margin({ bottom: 8 })

              Text(this.formatDate(this.currentUser?.lastLoginTime || 0))
                .fontSize(16)
                .fontColor('#333333')
                .padding(12)
            }

        // 保存按钮（编辑模式）
        if (this.isEditing) {
          Button('保存修改')
            .width('100%')
            .height(50)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .backgroundColor('#34C759')
                .margin({ top: 32 })
                .onClick(() => {
                  this.saveChanges();
                })
            }
          }
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 16, left: 16, right: 16, bottom: 32 })
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F2F2F7')
  }

  // 取消编辑
  private cancelEdit(): void {
    this.isEditing = false;
    this.loadUserData();
  }

  // 保存修改
  private async saveChanges(): Promise<void> {
    if (!this.currentUser) return;

    this.isLoading = true;

    try {
      // 更新用户信息
      this.currentUser.username = this.editUsername;
      this.currentUser.email = this.editEmail;
      this.currentUser.phone = this.editPhone;
      this.currentUser.avatar = this.editAvatar;

      const success = await this.userManager.updateUserInfo(this.currentUser);

      if (success) {
        this.isEditing = false;
        promptAction.showToast({
          message: '个人信息已更新',
          duration: 2000
        });
      } else {
        promptAction.showToast({
          message: '更新失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('Save changes failed:', JSON.stringify(error));
      promptAction.showToast({
        message: '保存失败',
        duration: 2000
      });
    } finally {
      this.isLoading = false;
    }
  }

  // 更换头像
  private changeAvatar(): void {
    // 这里可以实现选择头像的逻辑
    // 目前使用随机选择
    const avatars = [
      '👨', '👩', '👨‍💼', '👩‍💼', '👨‍🎓', '👩‍🎓',
      '👨‍🚀', '👩‍🚀', '👨‍⚕️', '👩‍⚕️', '👨‍🍳', '👩‍🍳'
    ];
    const randomIndex = Math.floor(Math.random() * avatars.length);
    this.editAvatar = avatars[randomIndex];

    promptAction.showToast({
      message: '头像已更换',
      duration: 1500
    });
  }

  // 格式化日期
  private formatDate(timestamp: number): string {
    if (!timestamp) return '未知';

    const date = new Date(timestamp);
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');

    return `${year}-${month}-${day}`;
  }
}
