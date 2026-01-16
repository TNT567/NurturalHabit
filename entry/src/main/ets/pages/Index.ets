import { Goal } from '../common/bean/Goal';
import { NotificationManager } from '../common/NotificationManager';
import { GoalAddDialogComponent } from '../view/GoalAddDialogComponent';
import { GoalEditDialogComponent } from '../view/GoalEditDialogComponent';
import { UserManager } from '../common/UserManager';
import { User } from '../common/bean/User';
import { GoalManager } from '../common/utils/GoalManager';
import { EventBus, EventNames, GoalUpdatedEvent } from '../common/utils/EventBus';
import router from '@ohos.router';
import common from '@ohos.app.ability.common';

interface AddDialogParams {
  onConfirm?: (goal: Goal) => void;
  onCancel?: () => void;
}

interface EditDialogParams {
  onConfirm?: (goal: Goal) => void;
  onCancel?: () => void;
}

@Entry
@Component
struct Index {
  @State goals: Array<Goal> = [];
  @State showAddDialog: boolean = false;
  @State showEditDialog: boolean = false;
  @State currentUser: User | null = null;
  @State currentEditGoal: Goal | null = null;
  @State refreshFlag: boolean = false;

  private notificationManager: NotificationManager = NotificationManager.getInstance();
  private userManager: UserManager = UserManager.getInstance();
  private goalManager: GoalManager = GoalManager.getInstance();
  private eventBus: EventBus = EventBus.getInstance();
  private context: common.Context = getContext(this) as common.Context;

  aboutToAppear(): void {
    this.initUserManager();
    this.initGoalManager();
    this.loadGoals();

    this.eventBus.on(EventNames.GOAL_UPDATED, async (data: GoalUpdatedEvent) => {
      console.log(`列表页收到更新事件：目标${data.goalId}，新天数${data.currentDays}`);
      this.refreshFlag = !this.refreshFlag;
      await this.loadGoals(true);
    });
  }

  aboutToDisappear(): void {
    this.eventBus.off(EventNames.GOAL_UPDATED);
  }

  aboutToReappear(): void {
    this.refreshFlag = !this.refreshFlag;
    this.loadGoals(true);
  }

  private async initGoalManager(): Promise<void> {
    const initResult = await this.goalManager.initPreferences(this.context);
    console.log('Index页面GoalManager初始化：', initResult);
  }

  private async initUserManager(): Promise<void> {
    this.userManager.setContext(this.context);
    await this.userManager.init();

    if (!this.userManager.isLoggedIn()) {
      router.replaceUrl({ url: 'pages/Login' });
      return;
    }

    this.currentUser = this.userManager.getCurrentUser();
  }

  async loadGoals(force: boolean = false): Promise<void> {
    try {
      if (force) {
        this.goals = [];
      }
      const savedGoals = await this.goalManager.loadGoals();
      const logStr = savedGoals.map((g: Goal) => `${g.id}:${g.currentDays}天`).join(', ');
      console.log('加载目标列表：', logStr);
      this.goals = savedGoals;
    } catch (e) {
      console.error('加载目标列表失败:', e);
    }
  }

  async addNewGoal(goal: Goal): Promise<void> {
    goal.id = this.goals.length + 1;
    const updatedGoals = [...this.goals, goal];
    this.goals = updatedGoals;
    await this.goalManager.saveGoals(updatedGoals);
  }

  async updateGoal(updatedGoal: Goal): Promise<void> {
    const updatedGoals = this.goals.map((goal: Goal) =>
    goal.id === updatedGoal.id ? updatedGoal : goal
    );
    this.goals = updatedGoals;
    await this.goalManager.saveGoals(updatedGoals);
  }

  private getAddDialogParams(): AddDialogParams {
    return {
      onConfirm: async (goal: Goal) => {
        await this.addNewGoal(goal);
        this.showAddDialog = false;
      },
      onCancel: () => {
        this.showAddDialog = false;
      }
    };
  }

  private getEditDialogParams(): EditDialogParams {
    return {
      onConfirm: async (updatedGoal: Goal) => {
        await this.updateGoal(updatedGoal);
        this.showEditDialog = false;
        this.currentEditGoal = null;
      },
      onCancel: () => {
        this.showEditDialog = false;
        this.currentEditGoal = null;
      }
    };
  }

  build() {
    Stack() {
      Column() {
        this.buildHeader()
        this.buildGoalList()
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F2F2F7')

      if (this.showAddDialog) {
        GoalAddDialogComponent({
          showDialog: this.showAddDialog,
          params: this.getAddDialogParams()
        });
      }

      if (this.showEditDialog && this.currentEditGoal) {
        GoalEditDialogComponent({
          showDialog: this.showEditDialog,
          editGoal: this.currentEditGoal,
          params: this.getEditDialogParams()
        });
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildHeader() {
    Row() {
      Text('目标进度记录工具')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#182431')

      Blank()

      Row() {
        Button(this.currentUser?.avatar || '👤')
          .width(40)
          .height(40)
          .fontSize(16)
          .backgroundColor('#E6F9EF')
          .margin({ right: 8 })
          .borderRadius(20)
          .onClick(() => {
            router.pushUrl({ url: 'pages/Profile' });
          })

        Button('🔔')
          .width(40)
          .height(40)
          .fontSize(16)
          .backgroundColor('#F0F0F0')
          .margin({ right: 8 })
          .borderRadius(20)
          .onClick(() => {
            this.notificationManager.sendTestNotification();
          })

        Button('+')
          .width(40)
          .height(40)
          .fontSize(20)
          .fontColor('#FFFFFF')
          .backgroundColor('#34C759')
          .borderRadius(20)
          .shadow({ radius: 12, color: '#14000000', offsetX: 0, offsetY: 4 })
          .onClick(() => {
            this.showAddDialog = true;
          })
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 10, bottom: 10 })
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 12, color: '#14000000', offsetX: 0, offsetY: 4 })
  }

  @Builder
  buildGoalList() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('我的目标')
              .fontSize(20)
              .fontWeight(FontWeight.Medium)

            Text('保持好习惯')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 4 })
          }

          Blank()

          Column() {
            Text(`共${this.goals.length}个目标`)
              .fontSize(12)
              .fontColor('#999999')
          }
        }
        .width('100%')
        .margin({ bottom: 12, top: 4, left: 4, right: 4 })

        if (this.goals.length === 0) {
          this.buildEmptyView();
        } else {
          ForEach(this.goals, (goal: Goal) => {
            this.buildGoalItem(goal);
          }, (goal: Goal) => `${goal.id}-${goal.currentDays}-${this.refreshFlag}`);
        }
      }
      .width('100%')
      .padding(12)
    }
    .height('100%')
  }

  @Builder
  buildEmptyView() {
    Column() {
      Text('🎯')
        .fontSize(60)
        .margin({ bottom: 20 })

      Text('暂无目标')
        .fontSize(18)
        .fontColor('#999999')
        .margin({ bottom: 8 })

      Text('点击右上角"+"添加第一个目标')
        .fontSize(14)
        .fontColor('#CCCCCC')
    }
    .width('100%')
    .height(400)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildGoalItem(goal: Goal) {
    this.buildGoalItemContent(goal, this.calculateProgress(goal));
  }

  @Builder
  buildGoalItemContent(goal: Goal, progress: number) {
    Column() {
      Row() {
        Text(goal.icon || '⭐')
          .fontSize(24)
          .margin({ right: 12 })

        Column() {
          Row() {
            Text(goal.title)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#182431')
              .margin({ right: 8 })

            Text(`${goal.currentDays}/${goal.targetDays}天`)
              .fontSize(12)
              .fontColor('#999999')

            Blank()

            Text(`${progress}%`)
              .fontSize(14)
              .fontColor('#34C759')
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')

          Progress({ value: progress, total: 100, type: ProgressType.Linear })
            .width('100%')
            .height(6)
            .color(goal.color || '#34C759')
            .backgroundColor('#E5E5E5')
            .margin({ top: 8, bottom: 4 })

          if (goal.description) {
            Text(goal.description)
              .fontSize(12)
              .fontColor('#666666')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
              .margin({ top: 4 })
          }
        }
        .layoutWeight(1)

        Button('✏️')
          .width(36)
          .height(36)
          .fontSize(14)
          .backgroundColor('#FFF0E6')
          .fontColor('#FFAA00')
          .borderRadius(18)
          .margin({ left: 8 })
          .onClick(() => {
            const copyGoal = new Goal();
            copyGoal.id = goal.id;
            copyGoal.title = goal.title;
            copyGoal.currentDays = goal.currentDays;
            copyGoal.targetDays = goal.targetDays;
            copyGoal.icon = goal.icon;
            copyGoal.color = goal.color;
            copyGoal.description = goal.description;
            this.currentEditGoal = copyGoal;
            this.showEditDialog = true;
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .border({ width: 1, color: (goal.color || '#34C759') + '33' })
      .shadow({ radius: 12, color: '#14000000', offsetX: 0, offsetY: 4 })
      .onClick(() => {
        router.pushUrl({
          url: 'pages/GoalDetail',
          params: { goalId: goal.id } as GoalUpdatedEvent // 强类型参数
        });
      })
    }
    .margin({ bottom: 12 })
  }

  calculateProgress(goal: Goal): number {
    if (goal.targetDays <= 0) return 0;
    return Math.min(Math.round((goal.currentDays / goal.targetDays) * 100), 100);
  }
}
