// common/bean/User.ets
export class User {
  id: number = 0;
  username: string = '';
  email: string = '';
  phone: string = '';
  avatar: string = '👤';
  token: string = '';
  isRemember: boolean = false;
  lastLoginTime: number = 0;
  description: string = '';

  constructor(username?: string, description?: string) {
    if (username) {
      this.username = username;
    }
    if (description) {
      this.description = description;
    }
    this.lastLoginTime = new Date().getTime();
  }

  // 可以添加一些实用方法
  getDisplayName(): string {
    return this.username || '用户';
  }

  isTokenValid(): boolean {
    // 简单检查token是否有效
    return this.token.length > 10;
  }
}