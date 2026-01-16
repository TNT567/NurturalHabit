// GoalAddDialogComponent.ets
import { Goal } from '../common/bean/Goal';

interface AddDialogParams {
  onConfirm?: (goal: Goal) => void;
  onCancel?: () => void;
}

@Component
export struct GoalAddDialogComponent {
  @Prop showDialog: boolean = false;
  @Prop params: AddDialogParams = {};

  @State title: string = '';
  @State description: string = '';
  @State targetDays: string = '30';

  // 初始化函数
  aboutToAppear() {
    // 这里可以进行初始化操作
  }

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
          Text('添加新目标')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 24, bottom: 20 })

          TextInput({ placeholder: '目标标题' })
            .width('100%')
            .height(48)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .padding(12)
            .onChange((value: string) => {
              this.title = value;
            })
            .margin({ bottom: 16 })

          TextInput({ placeholder: '目标描述（可选）' })
            .width('100%')
            .height(48)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .padding(12)
            .onChange((value: string) => {
              this.description = value;
            })
            .margin({ bottom: 16 })

          Row() {
            Text('目标天数：')
            TextInput({ text: this.targetDays })
              .width(80)
              .height(40)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(8)
              .onChange((value: string) => {
                this.targetDays = value;
              })
            Text('天')
          }
          .margin({ bottom: 24 })

          Row() {
            Button('取消')
              .layoutWeight(1)
              .height(48)
              .backgroundColor('#F0F0F0')
              .onClick(() => {
                this.handleCancel();
              })

            Button('确定')
              .layoutWeight(1)
              .height(48)
              .backgroundColor('#34C759')
              .margin({ left: 12 })
              .onClick(() => {
                this.handleConfirm();
              })
          }
          .width('100%')
          .padding({ bottom: 24 })
        }
        .width('90%')
        .backgroundColor('#FFFFFF')
        .borderRadius(24)
        .shadow({ radius: 12, color: '#14000000', offsetX: 0, offsetY: 4 })
        .padding({ left: 24, right: 24 })
        .position({ x: '5%', y: '20%' })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
    }
  }

  // 处理确认
  private handleConfirm(): void {
    if (this.title.trim()) {
      const goal = new Goal(this.title, this.description);
      const days = parseInt(this.targetDays);
      if (!isNaN(days) && days > 0) {
        goal.targetDays = days;
      }
      if (this.params && this.params.onConfirm) {
        this.params.onConfirm(goal);
      }
      this.resetForm();
    }
  }

  // 处理取消
  private handleCancel(): void {
    if (this.params && this.params.onCancel) {
      this.params.onCancel();
    }
    this.resetForm();
  }

  // 重置表单
  private resetForm(): void {
    this.title = '';
    this.description = '';
    this.targetDays = '30';
  }
}
