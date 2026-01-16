// common/view/GoalEditDialogComponent.ets
import { Goal } from '../common/bean/Goal'; // 修复：修正导入路径

interface EditDialogParams {
  onConfirm?: (goal: Goal) => void;
  onCancel?: () => void;
}

@Component
export struct GoalEditDialogComponent {
  @Prop showDialog: boolean = false;
  @Prop editGoal: Goal | null = null;
  @Prop params: EditDialogParams = {};

  @State title: string = '';
  @State description: string = '';
  @State targetDays: string = '30';
  @State currentDays: string = '0';

  // 初始化函数
  aboutToAppear() {
    if (this.editGoal) {
      this.title = this.editGoal.title;
      this.description = this.editGoal.description;
      this.targetDays = this.editGoal.targetDays.toString();
      this.currentDays = this.editGoal.currentDays.toString();
    }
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

        // 对话框内容（和新增弹窗保持一致风格）
        Column() {
          Text('编辑目标')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 24, bottom: 20 })

          TextInput({ placeholder: '目标标题', text: this.title })
            .width('100%')
            .height(48)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .padding(12)
            .onChange((value: string) => {
              this.title = value;
            })
            .margin({ bottom: 16 })

          TextInput({ placeholder: '目标描述（可选）', text: this.description })
            .width('100%')
            .height(48)
            .backgroundColor('#F7F8FA')
            .borderRadius(8)
            .padding(12)
            .onChange((value: string) => {
              this.description = value;
            })
            .margin({ bottom: 16 })

          // 目标天数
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
          .margin({ bottom: 16 })

          // 新增：当前进度天数
          Row() {
            Text('当前天数：')
            TextInput({ text: this.currentDays })
              .width(80)
              .height(40)
              .backgroundColor('#F7F8FA')
              .borderRadius(8)
              .padding(8)
              .onChange((value: string) => {
                this.currentDays = value;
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

            Button('保存')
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

  // 处理保存（修复：替换对象展开，手动构建更新后的目标）
  private handleConfirm(): void {
    if (this.title.trim() && this.editGoal) {
      // 修复：5.0.5 不支持对象展开，手动赋值所有属性
      const updatedGoal: Goal = new Goal();
      updatedGoal.id = this.editGoal.id;
      updatedGoal.title = this.title.trim();
      updatedGoal.description = this.description.trim();
      updatedGoal.icon = this.editGoal.icon;
      updatedGoal.color = this.editGoal.color;
      updatedGoal.targetDays = parseInt(this.targetDays) || 30;
      updatedGoal.currentDays = parseInt(this.currentDays) || 0;
      updatedGoal.createdTime = this.editGoal.createdTime;
      updatedGoal.isActive = this.editGoal.isActive;

      // 确保目标天数合法
      if (updatedGoal.targetDays <= 0) {
        updatedGoal.targetDays = 30;
      }
      // 确保当前天数不超过目标天数
      if (updatedGoal.currentDays > updatedGoal.targetDays) {
        updatedGoal.currentDays = updatedGoal.targetDays;
      }

      if (this.params && this.params.onConfirm) {
        this.params.onConfirm(updatedGoal);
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
    this.currentDays = '0';
  }
}
