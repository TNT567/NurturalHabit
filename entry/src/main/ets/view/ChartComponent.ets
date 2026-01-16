// ChartComponent.ets - 修正版本
interface ChartProps {
  goalId: number;
}

// 定义记录接口
interface RecordData {
  date: string;
  completed: boolean;
}

@Component
export struct ChartComponent {
  private goalId: number = 0;
  @State chartData: number[] = [0, 0, 0, 0, 0, 0, 0];
  @State labels: string[] = ['一', '二', '三', '四', '五', '六', '日'];

  aboutToAppear() {
    this.loadChartData();
  }

  async loadChartData() {
    // 获取最近7天的数据
    const endDate = new Date();
    const startDate = new Date();
    startDate.setDate(endDate.getDate() - 6);

    const startStr = startDate.toISOString().split('T')[0];
    const endStr = endDate.toISOString().split('T')[0];

    // 使用模拟数据替代数据库查询
    const records = this.getMockRecords(startStr, endStr);

    // 初始化7天的数据
    const data = [0, 0, 0, 0, 0, 0, 0];

    records.forEach((record: RecordData) => {
      const recordDate = new Date(record.date);
      const dayOfWeek = recordDate.getDay(); // 0=周日, 1=周一, ...
      const index = dayOfWeek === 0 ? 6 : dayOfWeek - 1; // 转换为我们的索引

      if (index >= 0 && index < 7 && record.completed) {
        data[index] = 1; // 标记为已完成
      }
    });

    this.chartData = data;
  }

  // 模拟数据方法
  private getMockRecords(startDate: string, endDate: string): Array<RecordData> {
    // 生成最近7天的模拟数据
    const mockRecords: Array<RecordData> = [];
    const end = new Date(endDate);

    for (let i = 0; i < 7; i++) {
      const date = new Date(end);
      date.setDate(end.getDate() - (6 - i));

      // 随机生成一些打卡记录（模拟大约70%的打卡率）
      const completed = Math.random() > 0.3;

      const record: RecordData = {
        date: date.toISOString().split('T')[0],
        completed: completed
      };

      mockRecords.push(record);
    }

    return mockRecords;
  }

  build() {
    Column() {
      // 图表标题
      Text('最近7天打卡情况')
        .fontSize(14)
        .fontColor('#666666')
        .margin({ bottom: 16 })

      // 柱状图
      Row() {
        ForEach(this.chartData, (value: number, index: number) => {
          Column() {
            // 柱子
            Column() {
              Blank()
            }
            .width(24)
            .height(value * 80)
            .backgroundColor(value === 1 ? '#34C759' : '#E5E5E5')
            .borderRadius(4)

            // 标签
            Text(this.labels[index])
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .height(120)
          .justifyContent(FlexAlign.End)
          .margin({ right: index === 6 ? 0 : 12 })
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 20, right: 20 })

      // 图例
        Row() {
          Row() {
            Column()
              .width(12)
              .height(12)
              .backgroundColor('#34C759')
            .borderRadius(2)
            .margin({ right: 8 })
          Text('已打卡')
            .fontSize(12)
            .fontColor('#666666')
        }
        .margin({ right: 24 })

        Row() {
          Column()
            .width(12)
            .height(12)
            .backgroundColor('#E5E5E5')
            .borderRadius(2)
            .margin({ right: 8 })
          Text('未打卡')
            .fontSize(12)
            .fontColor('#666666')
        }
      }
      .margin({ top: 16 })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
    .shadow({ radius: 8, color: '#14000000', offsetX: 0, offsetY: 3 })
  }
}
