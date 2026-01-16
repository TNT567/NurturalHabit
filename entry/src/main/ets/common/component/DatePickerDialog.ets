// common/component/DatePickerDialog.ets
@Component
export struct DatePickerDialog {
  @Prop showDialog: boolean = false;
  @Prop selectedDate: string = '';
  @Link onDateSelected: (date: string) => void;
  @Link onCancel: () => void;

  @State currentYear: number = new Date().getFullYear();
  @State currentMonth: number = new Date().getMonth();
  @State selectedYear: number = 0;
  @State selectedMonth: number = 0;
  @State selectedDay: number = 0;

  aboutToAppear(): void {
    this.initDate();
  }

  private initDate(): void {
    const now = new Date();
    this.currentYear = now.getFullYear();
    this.currentMonth = now.getMonth();

    if (this.selectedDate) {
      const dateParts = this.selectedDate.split('-');
      this.selectedYear = parseInt(dateParts[0]);
      this.selectedMonth = parseInt(dateParts[1]) - 1;
      this.selectedDay = parseInt(dateParts[2]);
    } else {
      this.selectedYear = this.currentYear;
      this.selectedMonth = this.currentMonth;
      this.selectedDay = now.getDate();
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

        // 对话框内容 - 使用固定高度
        Column() {
          // 标题
          Text('选择日期')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .margin({ bottom: 16 })

          // 年份选择
          Row() {
            Button('<')
              .fontSize(16)
              .width(40)
              .height(40)
              .backgroundColor('#F0F0F0')
              .onClick(() => {
                this.selectedYear--;
              })

            Text(this.selectedYear + '年')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)
              .textAlign(TextAlign.Center)

            Button('>')
              .fontSize(16)
              .width(40)
              .height(40)
              .backgroundColor('#F0F0F0')
              .onClick(() => {
                this.selectedYear++;
              })
          }
          .width('100%')
          .margin({ bottom: 16 })

          // 月份选择
          Grid() {
            ForEach([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], (month: number) => {
              GridItem() {
                Column() {
                  Text(this.getMonthName(month))
                    .fontSize(14)
                    .fontColor(this.selectedMonth === month ? '#FFFFFF' : '#333333')
                }
                .width('100%')
                .height(40)
                .backgroundColor(this.selectedMonth === month ? '#34C759' : '#F7F8FA')
                .borderRadius(8)
                .justifyContent(FlexAlign.Center)
                .onClick(() => {
                  this.selectedMonth = month;
                })
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .columnsGap(8)
          .rowsGap(8)
          .margin({ bottom: 16 })

          // 日期选择
          Column() {
            Text('选择日期')
              .fontSize(14)
              .fontColor('#666666')
              .margin({ bottom: 8 })

            Grid() {
              // 生成当月所有日期
              ForEach(this.getDaysInMonth(), (day: number) => {
                GridItem() {
                  Column() {
                    Text(day.toString())
                      .fontSize(14)
                      .fontColor(this.selectedDay === day ? '#FFFFFF' : '#333333')
                  }
                  .width('100%')
                  .height(40)
                  .backgroundColor(this.selectedDay === day ? '#34C759' : '#F7F8FA')
                  .borderRadius(8)
                  .justifyContent(FlexAlign.Center)
                  .onClick(() => {
                    this.selectedDay = day;
                  })
                }
              })
            }
            .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
            .columnsGap(8)
            .rowsGap(8)
          }
          .margin({ bottom: 24 })

          // 显示选择的日期
          Text(`选择日期: ${this.selectedYear}年${this.selectedMonth + 1}月${this.selectedDay}日`)
            .fontSize(14)
            .fontColor('#666666')
            .margin({ bottom: 24 })

          // 按钮
        Row() {
          Button('取消')
              .layoutWeight(1)
              .height(48)
              .backgroundColor('#F0F0F0')
              .fontColor('#333333')
              .onClick(() => {
                this.handleCancel();
              })

          Button('确定')
            .layoutWeight(1)
            .height(48)
            .backgroundColor('#34C759')
              .fontColor('#FFFFFF')
              .margin({ left: 12 })
              .onClick(() => {
                this.handleConfirm();
              })
          }
          .width('100%')
        }
        .width('90%')
        .height(550) // 使用固定高度代替maxHeight
        .backgroundColor('#FFFFFF')
        .borderRadius(24)
        .padding(24)
        .position({ x: '5%', y: '10%' })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
    }
  }

  private getMonthName(month: number): string {
    const months = ['一月', '二月', '三月', '四月', '五月', '六月',
      '七月', '八月', '九月', '十月', '十一月', '十二月'];
    return months[month];
  }

  private getDaysInMonth(): number[] {
    const days = new Date(this.selectedYear, this.selectedMonth + 1, 0).getDate();
    const daysArray: number[] = [];
    for (let i = 1; i <= days; i++) {
      daysArray.push(i);
    }
    return daysArray;
  }

  private handleConfirm(): void {
    const formattedDate = `${this.selectedYear}-${(this.selectedMonth + 1).toString().padStart(2, '0')}-${this.selectedDay.toString().padStart(2, '0')}`;
    if (this.onDateSelected) {
      this.onDateSelected(formattedDate);
    }
  }

  private handleCancel(): void {
    if (this.onCancel) {
      this.onCancel();
    }
  }
}
