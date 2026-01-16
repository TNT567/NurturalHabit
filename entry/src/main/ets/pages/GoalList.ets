// pages/GoalList.ets
import router from '@ohos.router';
import { Goal } from '../common/bean/Goal'; // 导入实际的Goal类

@Entry
@Component
struct GoalList {
  // 修复：使用Goal类实例化数组（而非对象字面量），匹配类的字段和类型
  @State goals: Goal[] = [
    // 实例1：每日阅读（严格匹配Goal类的字段和类型）
    new Goal("每日阅读", "每天阅读30分钟"),
    // 实例2：跑步锻炼（严格匹配Goal类的字段和类型）
    new Goal("跑步锻炼", "每周跑步3次")
  ];

  build() {
    Column() {
      Row() {
        Text("我的目标")
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ left: 16, top: 10 })
      }
      .width('100%')
      .height(50)
      .backgroundColor('#F2F2F7')

      // 目标列表
      List({ space: 12 }) {
        // 修复1：移除ForEach多余的类型参数（SDK5不支持）
        // 修复2：数组元素是Goal类实例，类型可推断
        ForEach(
          this.goals,
          (goal: Goal) => {
            ListItem() {
              GoalCard({
                goal: goal,
                onGoalClick: (goalId: string) => {
                  this.navigateToGoalDetail(goalId);
                }
              })
            }
            // 修复3：id是number类型，转为string避免类型不匹配
            .key(`${goal.id}`)
          },
          // 修复4：key函数返回string类型（number转string）
          (goal: Goal) => `${goal.id}`
        )
      }
      .padding(16)
      .layoutWeight(1)
      .backgroundColor('#F2F2F7')
    }
    .width('100%')
    .height('100%')
  }

  // 导航方法（无核心修改，仅适配id类型转换）
  private navigateToGoalDetail(goalId: string): void {
    router.pushUrl({
      url: 'pages/GoalDetail',
      params: { goalId: goalId }
    }).catch((err: Error) => {
      console.error(`导航失败: ${err.message}`);
    });
  }
}

// 目标卡片组件（适配Goal类的实际字段）
@Component
struct GoalCard {
  @Prop goal: Goal; // 匹配实际的Goal类
  @Link onGoalClick: (goalId: string) => void;

  build() {
    Column() {
      // 目标标题和进度
      Row() {
        Text(this.goal.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        // 修复：使用类的getProgressPercentage()方法获取进度，而非progress字段
        Text(`${this.goal.getProgressPercentage()}%`)
          .fontSize(14)
          .fontColor(this.goal.color)
      }
      .margin({ bottom: 8 })

      // 进度条
      Column() {
        Row()
        // 修复：通过方法获取进度，转为字符串格式
          .width(`${this.goal.getProgressPercentage()}%`)
          .height(8)
          .backgroundColor(this.goal.color)
          .borderRadius(4)
      }
      .width('100%')
      .height(8)
      .backgroundColor('#E5E5EA')
      .borderRadius(4)

      // 描述信息
      Text(this.goal.description || '无描述')
        .fontSize(12)
        .fontColor('#666666')
        .margin({ top: 8, bottom: 4 })
    }
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({ radius: 4, color: '#00000010' })
    .onClick(() => {
      // 修复：id是number类型，转为string传递
      this.onGoalClick(`${this.goal.id}`);
    })
  }
}
