export class Goal {
  id: number = 0;
  title: string = '';
  description: string = '';
  icon: string = '🎯';
  color: string = '#34C759';
  targetDays: number = 30;
  currentDays: number = 0;
  createdTime: string = '';
  isActive: boolean = true;

  constructor(title?: string, description?: string) {
    if (title) {
      this.title = title;
    }
    if (description) {
      this.description = description;
    }
    this.createdTime = new Date().toISOString().split('T')[0];
  }

  getProgressPercentage(): number {
    if (this.targetDays === 0) return 0;
    return Math.min(100, (this.currentDays / this.targetDays) * 100);
  }
}
