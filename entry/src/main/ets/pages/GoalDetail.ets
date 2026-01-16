import { Goal } from '../common/bean/Goal';
import { GoalManager } from '../common/utils/GoalManager';
import { EventBus, EventNames, GoalUpdatedEvent } from '../common/utils/EventBus';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import common from '@ohos.app.ability.common';
import util from '@ohos.util'; // 鸿蒙原生工具库

// 显式路由参数接口（消除any）
export interface GoalDetailRouterParams {
  goalId?: number;
}

@Entry
@Component
struct GoalDetail {
  @State goal: Goal = new Goal();
  @State isLoading: boolean = true;
  @State currentDays: number = 0;
  private goalManager: GoalManager = GoalManager.getInstance();
  private eventBus: EventBus = EventBus.getInstance();
  private context: common.Context = getContext(this) as common.Context;
  private goalId: number = 0;

  aboutToAppear() {
    this.initGoalManager();
    this.loadGoalData();
    this.eventBus.on(EventNames.GOAL_UPDATED, (data: GoalUpdatedEvent) => {
      if (data.goalId === this.goalId) {
        this.currentDays = data.currentDays;
        this.goal.currentDays = data.currentDays;
        console.log(`详情页实时更新：目标${this.goalId}，新天数${data.currentDays}`);
      }
    });
  }

  aboutToDisappear() {
    this.eventBus.off(EventNames.GOAL_UPDATED);
  }

  private async initGoalManager(): Promise<void> {
    const initResult = await this.goalManager.initPreferences(this.context);
    console.log('GoalManager初始化结果：', initResult);
  }

  async loadGoalData() {
    try {
      // 强类型路由参数（消除any）
      const params = router.getParams() as GoalDetailRouterParams;
      this.goalId = params.goalId || 0;

      if (this.goalId === 0) {
        throw new Error('目标ID为空');
      }

      const latestGoal = await this.goalManager.getGoalById(this.goalId);
      if (latestGoal) {
        this.goal = latestGoal;
        this.currentDays = latestGoal.currentDays;
        console.log(`加载目标${this.goalId}，当前天数：${this.currentDays}`);
      } else {
        this.loadMockGoalData();
      }
      this.isLoading = false;
    } catch (e) {
      console.error('加载目标失败:', e);
      this.loadMockGoalData();
      this.isLoading = false;
      promptAction.showToast({ message: '加载目标失败，显示示例数据' });
    }
  }

  loadMockGoalData() {
    this.goalId = 1;
    this.goal = new Goal('示例目标', '这是一个示例目标描述');
    this.goal.id = this.goalId;
    this.goal.icon = '🎯';
    this.goal.color = '#34C759';
    this.goal.targetDays = 30;
    this.goal.currentDays = 15;
    this.currentDays = 15;
  }

  async handleCheckIn() {
    try {
      if (this.currentDays >= this.goal.targetDays) {
        promptAction.showToast({ message: '已完成全部目标天数，无需打卡' });
        return;
      }

      this.currentDays += 1;
      this.goal.currentDays = this.currentDays;

      const updateResult = await this.goalManager.updateGoal(this.goal);
      if (updateResult) {
        promptAction.showToast({ message: `打卡成功！当前进度：${this.currentDays}/${this.goal.targetDays}天` });
        console.log(`打卡成功，目标${this.goalId}新天数：${this.currentDays}`);
      } else {
        promptAction.showToast({ message: '打卡失败，请重试' });
      }
    } catch (e) {
      console.error('打卡失败:', e);
      promptAction.showToast({ message: '打卡失败，请重试' });
    }
  }

  async updateDays(change: number) {
    try {
      const newDays = this.currentDays + change;
      if (newDays < 0 || newDays > this.goal.targetDays) {
        promptAction.showToast({ message: `天数需在0到${this.goal.targetDays}之间` });
        return;
      }

      this.currentDays = newDays;
      this.goal.currentDays = newDays;

      const updateResult = await this.goalManager.updateGoal(this.goal);
      if (updateResult) {
        promptAction.showToast({ message: `天数修改成功！当前：${newDays}天` });
        console.log(`修改天数成功，目标${this.goalId}新天数：${newDays}`);
      } else {
        promptAction.showToast({ message: '天数修改失败，请重试' });
      }
    } catch (e) {
      console.error('修改天数失败:', e);
      promptAction.showToast({ message: '天数修改失败，请重试' });
    }
  }

  build() {
    Column() {
      if (this.isLoading) {
        Column() {
          Text('加载中...')
            .fontSize(16)
            .fontColor('#999999')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Row() {
          Button('< 返回')
            .fontSize(16)
            .fontColor('#34C759')
            .backgroundColor('transparent')
            .onClick(() => {
              router.back();
            })

          Text('目标详情')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFFFFF')
        .shadow({ radius: 10, color: '#14000000', offsetX: 0, offsetY: 3 })

        Scroll() {
          Column() {
          Column() {
              Row() {
                Column() {
                  Text(this.goal.icon)
                    .fontSize(32)
                }
                .width(56)
                .height(56)
                .backgroundColor((this.goal.color || '#34C759') + '20')
                .borderRadius(28)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .margin({ right: 16 })

                Column() {
                  Text(this.goal.title)
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#182431')
                    .margin({ bottom: 8 })

                  Text(this.goal.description)
                    .fontSize(16)
                    .fontColor('#666666')
                    .margin({ bottom: 16 })

                  Row() {
                    Text('当前进度：')
                      .fontSize(14)
                      .fontColor('#666666')

                    Text(`${this.currentDays}/${this.goal.targetDays}天`)
                      .fontSize(14)
                      .fontColor('#34C759')
                      .fontWeight(FontWeight.Medium)
                      .margin({ left: 8 })
                  }
                }
              }

              Progress({
                value: Math.min(100, (this.currentDays / this.goal.targetDays) * 100),
                total: 100,
                type: ProgressType.Linear
              })
                .width('100%')
                .height(12)
                .color(this.goal.color)
                .backgroundColor('#E5E5E5')
                .margin({ top: 20 })

              Row() {
                Column() {
                  Text('目标天数')
                    .fontSize(12)
                    .fontColor('#999999')

                  Text(`${this.goal.targetDays}天`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#182431')
                    .margin({ top: 4 })
                }
                .layoutWeight(1)

                Column() {
                  Text('已坚持')
                    .fontSize(12)
                    .fontColor('#999999')

                  Text(`${this.currentDays}天`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#34C759')
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.End)
              }
              .width('100%')
              .margin({ top: 16 })

              Row() {
                Button('减1天')
                  .width(80)
                  .height(40)
                  .fontSize(14)
                  .backgroundColor('#F0F0F0')
                  .fontColor('#333333')
                  .onClick(async () => {
                    await this.updateDays(-1);
                  })

                Button('加1天')
                  .width(80)
                  .height(40)
                  .fontSize(14)
                  .backgroundColor('#34C759')
                  .fontColor('#FFFFFF')
                  .margin({ left: 16 })
                  .onClick(async () => {
                    await this.updateDays(1);
                  })
              }
              .margin({ top: 20 })
            }
            .width('100%')
            .padding(24)
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
            .border({ width: 1, color: (this.goal.color || '#34C759') + '33' })
            .shadow({ radius: 16, color: '#14000000', offsetX: 0, offsetY: 4 })
            .margin({ top: 16, left: 16, right: 16 })

            Button('今日打卡')
              .width('80%')
              .height(56)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .backgroundColor('#34C759')
              .borderRadius(28)
              .shadow({ radius: 18, color: '#14000000', offsetX: 0, offsetY: 6 })
              .margin({ top: 32, bottom: 32 })
              .onClick(async () => {
                await this.handleCheckIn();
              })
          }
        }
        .flexGrow(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F2F2F7')
  }
}
