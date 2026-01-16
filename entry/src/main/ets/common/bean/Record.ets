// Record.ets
export class Record {
  id: number = 0; // 主键
  goalId: number = 0; // 目标ID
  date: string = ''; // 打卡日期
  note: string = ''; // 备注
  completed: boolean = true; // 是否完成

  constructor(goalId: number, date?: string) {
    this.goalId = goalId;
    this.date = date || this.getCurrentDate();
  }

  private getCurrentDate(): string {
    const now = new Date();
    return now.toISOString().split('T')[0];
  }
}